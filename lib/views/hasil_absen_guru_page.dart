import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum StatusAbsen { hadir, menunggu, terlambat, belumAbsen, izin }

class AbsenSiswa {
  final String uid;
  final String nama;
  final String nis;
  final StatusAbsen status;
  final String? jam;
  final String? fotoUrl;
  final String? fotoBase64;

  const AbsenSiswa({
    this.uid = '',
    required this.nama,
    required this.nis,
    required this.status,
    this.jam,
    this.fotoUrl,
    this.fotoBase64,
  });
}

class HasilAbsenGuruPage extends StatefulWidget {
  final VoidCallback? onBack;

  const HasilAbsenGuruPage({super.key, this.onBack});

  @override
  State<HasilAbsenGuruPage> createState() => _HasilAbsenGuruPageState();
}

class _HasilAbsenGuruPageState extends State<HasilAbsenGuruPage> {
  static const Color _biru = Color(0xFF1D5FD8);

  final _searchController = TextEditingController();
  String _kataKunci = '';
  StatusAbsen? _filter; // null = Semua
  DateTime _tanggal = DateTime.now();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static const _bulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];

  String get _teksTanggal => '${_tanggal.day} ${_bulan[_tanggal.month - 1]} ${_tanggal.year}';

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  String get _tanggalIso => '${_tanggal.year}-${_twoDigits(_tanggal.month)}-${_twoDigits(_tanggal.day)}';

  StatusAbsen _parseStatus(String statusStr) {
    final s = statusStr.toLowerCase();
    if (s.contains('terverifikasi') || s.contains('disetujui') || s == 'hadir') {
      return StatusAbsen.hadir;
    } else if (s.contains('terlambat')) {
      return StatusAbsen.terlambat;
    } else if (s.contains('izin') || s.contains('sakit')) {
      return StatusAbsen.izin;
    } else if (s.contains('menunggu')) {
      return StatusAbsen.menunggu;
    }
    return StatusAbsen.belumAbsen;
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (hasil != null) {
      setState(() => _tanggal = hasil);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  child: Row(
                    children: [
                      if (widget.onBack != null) ...[
                        Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: widget.onBack,
                            child: const Padding(
                              padding: EdgeInsets.all(8),
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                size: 18,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      const Expanded(
                        child: Text(
                          'Hasil Absen Realtime',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1D5FD8).withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Presensi Digital',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: _biru,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: _pilihTanggal,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF1E293B)),
                              const SizedBox(width: 6),
                              Text(
                                _teksTanggal,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Kolom pencarian
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _kataKunci = v.trim()),
                    decoration: InputDecoration(
                      hintText: 'Cari nama atau NIS siswa',
                      hintStyle: TextStyle(fontSize: 14, color: Colors.grey.shade400),
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF64748B)),
                      suffixIcon: _kataKunci.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _kataKunci = '');
                              },
                            ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade200),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: _biru, width: 1.5),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // STREAMBUILDER FIRESTORE ABSENSI REALTIME
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('absensi')
                        .where('tanggal', isEqualTo: _tanggalIso)
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator(color: _biru));
                      }

                      List<AbsenSiswa> daftarLive = [];

                      if (snapshot.hasData) {
                        for (var doc in snapshot.data!.docs) {
                          final data = doc.data() as Map<String, dynamic>;
                          final st = _parseStatus((data['status'] ?? '').toString());
                          final waktu = (data['waktu'] ?? '-').toString();
                          final nisStr = (data['nis'] ?? data['uid'] ?? 'Siswa').toString();
                          final namaStr = (data['nama'] ?? 'Siswa SMKN 1 Talaud').toString();

                          daftarLive.add(AbsenSiswa(
                            uid: doc.id,
                            nama: namaStr,
                            nis: nisStr.length > 8 ? nisStr.substring(0, 8) : nisStr,
                            status: st,
                            jam: waktu,
                            fotoUrl: data['foto_url']?.toString(),
                            fotoBase64: data['foto_base64']?.toString(),
                          ));
                        }
                      }

                      // Filter & Search
                      final daftarTampil = daftarLive.where((s) {
                        final cocokFilter = _filter == null || s.status == _filter;
                        final q = _kataKunci.toLowerCase();
                        final cocokCari = q.isEmpty ||
                            s.nama.toLowerCase().contains(q) ||
                            s.nis.toLowerCase().contains(q);
                        return cocokFilter && cocokCari;
                      }).toList();

                      int hitung(StatusAbsen? status) => status == null
                          ? daftarLive.length
                          : daftarLive.where((e) => e.status == status).length;

                      return Column(
                        children: [
                          // Chip filter dengan count realtime
                          SizedBox(
                            height: 38,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              children: [
                                _chipFilter('Semua', null, hitung(null)),
                                _chipFilter('Menunggu', StatusAbsen.menunggu, hitung(StatusAbsen.menunggu)),
                                _chipFilter('Hadir', StatusAbsen.hadir, hitung(StatusAbsen.hadir)),
                                _chipFilter('Terlambat', StatusAbsen.terlambat, hitung(StatusAbsen.terlambat)),
                                _chipFilter('Izin', StatusAbsen.izin, hitung(StatusAbsen.izin)),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Daftar siswa
                          Expanded(
                            child: daftarTampil.isEmpty
                                ? Center(
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(Icons.inbox_outlined, size: 40, color: Colors.grey.shade400),
                                        const SizedBox(height: 8),
                                        Text(
                                          'Belum ada data presensi pada tanggal ini.',
                                          style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  )
                                : ListView.separated(
                                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                    itemCount: daftarTampil.length,
                                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                                    itemBuilder: (context, i) => _kartuSiswa(daftarTampil[i]),
                                  ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _chipFilter(String label, StatusAbsen? status, int count) {
    final aktif = _filter == status;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => setState(() => _filter = status),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: aktif ? _biru : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: aktif ? _biru : Colors.grey.shade300),
          ),
          child: Text(
            '$label ($count)',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: aktif ? Colors.white : const Color(0xFF475569),
            ),
          ),
        ),
      ),
    );
  }

  Widget _kartuSiswa(AbsenSiswa s) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Presensi ${s.nama} (${s.jam} WITA)'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _avatar(s),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.nama,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _subJudul(s),
                      style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _badgeStatus(s.status),
            ],
          ),
        ),
      ),
    );
  }

  String _subJudul(AbsenSiswa s) {
    switch (s.status) {
      case StatusAbsen.belumAbsen:
        return 'ID ${s.nis} · belum presensi';
      case StatusAbsen.izin:
        return 'ID ${s.nis} · surat izin terlampir';
      default:
        return 'ID ${s.nis} · ${s.jam ?? '-'} WITA';
    }
  }

  Widget _avatar(AbsenSiswa s) {
    const double ukuran = 48;

    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(
        color: const Color(0xFF1D5FD8).withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(Icons.camera_alt_outlined, color: _biru, size: 22),
    );
  }

  Widget _badgeStatus(StatusAbsen status) {
    late final String teks;
    late final IconData ikon;
    late final Color warna;
    late final Color latar;

    switch (status) {
      case StatusAbsen.hadir:
        teks = 'Hadir / Disetujui';
        ikon = Icons.check_circle_rounded;
        warna = const Color(0xFF1E7B45);
        latar = const Color(0xFFE6F4EA);
        break;
      case StatusAbsen.menunggu:
        teks = 'Menunggu';
        ikon = Icons.hourglass_bottom_rounded;
        warna = const Color(0xFFB26A00);
        latar = const Color(0xFFFFF1DB);
        break;
      case StatusAbsen.terlambat:
        teks = 'Terlambat';
        ikon = Icons.watch_later_rounded;
        warna = const Color(0xFFB26A00);
        latar = const Color(0xFFFFF1DB);
        break;
      case StatusAbsen.belumAbsen:
        teks = 'Belum presensi';
        ikon = Icons.remove_circle_outline_rounded;
        warna = Colors.black54;
        latar = const Color(0xFFEDEEF0);
        break;
      case StatusAbsen.izin:
        teks = 'Izin';
        ikon = Icons.description_rounded;
        warna = _biru;
        latar = const Color(0xFFEBF3FF);
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon, size: 13, color: warna),
          const SizedBox(width: 4),
          Text(
            teks,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
        ],
      ),
    );
  }
}
