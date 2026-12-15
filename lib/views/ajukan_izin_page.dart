import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

// Lampiran yang sudah dibaca ke memori (siap disimpan sebagai base64)
class _Lampiran {
  final String nama;
  final String tipe; // 'image/jpeg' atau 'application/pdf'
  final Uint8List bytes;

  const _Lampiran({
    required this.nama,
    required this.tipe,
    required this.bytes,
  });

  bool get isPdf => tipe == 'application/pdf';
}

class AjukanIzinSakitPage extends StatefulWidget {
  const AjukanIzinSakitPage({super.key});

  @override
  State<AjukanIzinSakitPage> createState() => _AjukanIzinSakitPageState();
}

class _AjukanIzinSakitPageState extends State<AjukanIzinSakitPage> {
  static const List<String> _namaBulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
  ];

  static const int _maksFile = 3; // maksimal jumlah lampiran
  static const int _maksTotalKB = 680; // batas total semua lampiran (Firestore maks. 1 MB per dokumen)

  String _jenisPengajuan = 'Sakit';
  DateTime _mulai = DateTime.now();
  DateTime _selesai = DateTime.now();
  bool _mengirim = false;

  final List<_Lampiran> _lampiran = [];

  final TextEditingController _alasanController = TextEditingController();

  @override
  void dispose() {
    _alasanController.dispose();
    super.dispose();
  }

  String _formatTanggal(DateTime d) =>
      '${d.day} ${_namaBulan[d.month - 1]} ${d.year}';

  String _formatUkuran(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  int get _totalBytes => _lampiran.fold(0, (jumlah, l) => jumlah + l.bytes.length);

  void _pesan(String teks) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _pilihTanggal({required bool isMulai}) async {
    final hariIni = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: isMulai ? _mulai : _selesai,
      firstDate: DateTime(hariIni.year, hariIni.month, hariIni.day)
          .subtract(const Duration(days: 30)),
      lastDate: DateTime(hariIni.year + 1, hariIni.month, hariIni.day),
    );
    if (hasil == null) return;
    setState(() {
      if (isMulai) {
        _mulai = hasil;
        if (_selesai.isBefore(_mulai)) _selesai = _mulai;
      } else {
        _selesai = hasil;
        if (_selesai.isBefore(_mulai)) _mulai = _selesai;
      }
    });
  }

  // ---------- Lampiran ----------
  Future<void> _tambahLampiran() async {
    if (_lampiran.length >= _maksFile) {
      _pesan('Maksimal $_maksFile lampiran');
      return;
    }

    final pilihan = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Foto dari kamera'),
              onTap: () => Navigator.pop(ctx, 'kamera'),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Foto dari galeri'),
              onTap: () => Navigator.pop(ctx, 'galeri'),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined),
              title: const Text('Dokumen PDF'),
              onTap: () => Navigator.pop(ctx, 'pdf'),
            ),
          ],
        ),
      ),
    );

    if (pilihan == null) return;

    try {
      _Lampiran? baru;

      if (pilihan == 'pdf') {
        final daftarFile = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf'],
        );
        if (daftarFile.isEmpty) return; // pengguna membatalkan
        final file = daftarFile.first;
        final bytes = await file.readAsBytes();
        baru = _Lampiran(
          nama: file.name,
          tipe: 'application/pdf',
          bytes: bytes,
        );
      } else {
        // Foto otomatis dikecilkan supaya muat di Firestore
        final XFile? foto = await ImagePicker().pickImage(
          source:
          pilihan == 'kamera' ? ImageSource.camera : ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 60,
        );
        if (foto == null) return; // pengguna membatalkan
        final bytes = await foto.readAsBytes();
        baru = _Lampiran(
          nama: foto.name,
          tipe: 'image/jpeg',
          bytes: bytes,
        );
      }

      if (baru.bytes.isEmpty) {
        _pesan('File kosong, coba pilih file lain');
        return;
      }

      if (_totalBytes + baru.bytes.length > _maksTotalKB * 1024) {
        _pesan(
          'Ukuran total lampiran melebihi $_maksTotalKB KB. '
              'Pilih file yang lebih kecil.',
        );
        return;
      }

      setState(() => _lampiran.add(baru!));
    } catch (e) {
      _pesan('Gagal memilih file: $e');
    }
  }

  void _hapusLampiran(int index) {
    setState(() => _lampiran.removeAt(index));
  }

  // ---------- Kirim ke Firestore ----------
  Future<void> _kirim() async {
    if (_mengirim) return;

    if (_alasanController.text.trim().isEmpty) {
      _pesan('Alasan wajib diisi');
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _pesan('User belum login, silakan login ulang');
      return;
    }

    setState(() => _mengirim = true);

    try {
      // Ambil nama siswa dari koleksi users (jika ada)
      String nama = '';
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        nama = doc.data()?['nama']?.toString() ?? '';
      } catch (_) {
        // abaikan, nama boleh kosong
      }

      final daftarLampiran = _lampiran
          .map((l) => {
        'nama': l.nama,
        'tipe': l.tipe,
        'base64': base64Encode(l.bytes),
      })
          .toList();

      await FirebaseFirestore.instance.collection('izin').add({
        'uid': user.uid,
        'nama': nama,
        'jenis': _jenisPengajuan,
        'tanggal_mulai': Timestamp.fromDate(
          DateTime(_mulai.year, _mulai.month, _mulai.day),
        ),
        'tanggal_selesai': Timestamp.fromDate(
          DateTime(_selesai.year, _selesai.month, _selesai.day),
        ),
        'alasan': _alasanController.text.trim(),
        'lampiran': daftarLampiran,
        'status': 'Menunggu',
        'waktu_pengajuan': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;
      _pesan('Pengajuan $_jenisPengajuan berhasil dikirim');
      Navigator.pop(context);
    } catch (e) {
      _pesan('Gagal mengirim pengajuan: $e');
    } finally {
      if (mounted) setState(() => _mengirim = false);
    }
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF4F6F9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Colors.black, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Ajukan Izin / Sakit',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Jenis pengajuan
              _label('Jenis pengajuan'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    _toggleItem('Izin'),
                    _toggleItem('Sakit'),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 2. Tanggal
              Row(
                children: [
                  Expanded(
                    child: _kolomTanggal(
                      'Mulai',
                      _mulai,
                          () => _pilihTanggal(isMulai: true),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _kolomTanggal(
                      'Selesai',
                      _selesai,
                          () => _pilihTanggal(isMulai: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 3. Alasan
              _label('Alasan'),
              const SizedBox(height: 8),
              TextField(
                controller: _alasanController,
                maxLines: 4,
                maxLength: 200,
                decoration: InputDecoration(
                  hintText: 'Tulis alasan pengajuan...',
                  hintStyle: const TextStyle(color: Colors.black38),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.all(16),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide:
                    const BorderSide(color: Color(0xFF1E6FFF), width: 1.5),
                  ),
                ),
                style: const TextStyle(fontSize: 14, color: Colors.black87),
              ),
              const SizedBox(height: 10),

              // 4. Lampiran
              _label('Lampiran (opsional)'),
              const SizedBox(height: 4),
              Text(
                'Foto atau PDF. Maks. $_maksFile file, total $_maksTotalKB KB. '
                    'Foto otomatis dikecilkan.',
                style: const TextStyle(fontSize: 11, color: Colors.black45),
              ),
              const SizedBox(height: 8),
              for (int i = 0; i < _lampiran.length; i++) ...[
                _itemLampiran(i),
                const SizedBox(height: 8),
              ],
              if (_lampiran.length < _maksFile)
                TextButton.icon(
                  onPressed: _mengirim ? null : _tambahLampiran,
                  icon: const Icon(Icons.add,
                      color: Color(0xFF1E6FFF), size: 18),
                  label: const Text(
                    'Tambah lampiran',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E6FFF),
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                ),
              const SizedBox(height: 16),

              // 5. Info
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF3FF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline,
                        color: Color(0xFF1E6FFF), size: 18),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Pengajuan akan ditinjau guru. Kamu akan mendapat notifikasi saat ada keputusan.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF1E6FFF),
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),

              // 6. Kirim
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _mengirim ? null : _kirim,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E6FFF),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _mengirim
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                      : const Text(
                    'Kirim Pengajuan',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _itemLampiran(int i) {
    final file = _lampiran[i];

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        children: [
          Icon(
            file.isPdf ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
            color: const Color(0xFF1E6FFF),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.nama,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  _formatUkuran(file.bytes.length),
                  style: const TextStyle(fontSize: 11, color: Colors.black45),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Hapus lampiran',
            icon: const Icon(Icons.close, color: Colors.black54, size: 18),
            onPressed: _mengirim ? null : () => _hapusLampiran(i),
            constraints: const BoxConstraints(),
            padding: const EdgeInsets.all(4),
          ),
        ],
      ),
    );
  }

  Widget _label(String teks) {
    return Text(
      teks,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: Colors.black54,
      ),
    );
  }

  Widget _toggleItem(String nilai) {
    final aktif = _jenisPengajuan == nilai;
    final warnaAktif =
    nilai == 'Sakit' ? const Color(0xFF1E6FFF) : Colors.white;
    final teksAktif = nilai == 'Sakit' ? Colors.white : Colors.black87;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _jenisPengajuan = nilai),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: aktif ? warnaAktif : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: aktif
                ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ]
                : [],
          ),
          alignment: Alignment.center,
          child: Text(
            nilai,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: aktif ? teksAktif : Colors.black54,
            ),
          ),
        ),
      ),
    );
  }

  Widget _kolomTanggal(String label, DateTime tanggal, VoidCallback onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label(label),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 18, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _formatTanggal(tanggal),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}