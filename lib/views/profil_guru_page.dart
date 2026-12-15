import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';
import 'login_page.dart';
import 'data_diri_guru_page.dart';
import 'ubah_kata_sandi_guru_page.dart';
import 'riwayat_akses_foto_guru_page.dart';

class ProfilGuruPage extends StatefulWidget {
  final VoidCallback onBack;

  const ProfilGuruPage({super.key, required this.onBack});

  @override
  State<ProfilGuruPage> createState() => _ProfilGuruPageState();
}

class _ProfilGuruPageState extends State<ProfilGuruPage> {
  static const Color _biru = Color(0xFF1E5FD9);
  static const Color _biruMuda = Color(0xFFE8F0FE);
  static const Color _latar = Color(0xFFF7F9FC);

  bool _notifFoto = true;
  bool _notifIzin = true;

  Future<void> _logout() async {
    final bool? konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Keluar'),
        content: const Text('Apakah Anda yakin ingin keluar dan kembali ke halaman login?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Keluar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
      );
    }
  }

  void _tampilkanTentangAplikasi(BuildContext context, Color cardColor, Color textColor, Color subtitleColor) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: 88,
                      height: 88,
                      decoration: const BoxDecoration(
                        color: _biruMuda,
                        shape: BoxShape.circle,
                      ),
                      child: ClipOval(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Image.asset(
                            'asset/img/logo.png',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.school_rounded, size: 40, color: _biru),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'SiAP',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Sistem Informasi Absensi Pelajar',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: subtitleColor),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: _biruMuda,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Versi 1.0',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _biru,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'SiAP adalah aplikasi absensi digital yang membantu guru '
                          'dan sekolah mencatat kehadiran siswa dengan validasi foto '
                          'selfie, mengelola pengajuan izin/sakit, serta memantau '
                          'rekap kehadiran secara cepat dan transparan.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.5,
                        color: subtitleColor,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: cardColor == Colors.white ? _latar : const Color(0xFF0F172A),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          _barisInfo('Sekolah', 'SMK Negeri 1 Talaud', textColor, subtitleColor),
                          _garis(cardColor != Colors.white),
                          _barisInfo('Pengembang', 'Kelompok 4', textColor, subtitleColor),
                          _garis(cardColor != Colors.white),
                          _barisInfo('Tahun', '${DateTime.now().year}', textColor, subtitleColor),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _biru,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Tutup',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '© ${DateTime.now().year} SMK Negeri 1 Talaud. Kelompok 4.',
                      style: TextStyle(fontSize: 11, color: subtitleColor),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _barisInfo(String label, String nilai, Color textColor, Color subtitleColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: subtitleColor),
          ),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _inisial(String nama) {
    final bagian = nama
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (bagian.isEmpty) return 'NG';
    if (bagian.length == 1) {
      final kata = bagian[0];
      return kata.substring(0, kata.length >= 2 ? 2 : 1).toUpperCase();
    }
    return (bagian[0][0] + bagian[1][0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'tidak_ada';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColor = isDark ? const Color(0xFF0F172A) : _latar;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final subtitleColor = isDark ? Colors.white70 : Colors.grey.shade600;

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .snapshots(),
                builder: (context, snapshot) {
                  final data = snapshot.data?.data() ?? <String, dynamic>{};

                  final String nama = (data['nama'] ?? 'Bapak/Ibu Guru').toString();
                  final String nip = (data['nip'] ?? '-').toString();
                  final String mapel = (data['mapel'] ?? '-').toString();
                  final String sekolah =
                  (data['sekolah'] ?? 'SMK Negeri 1 Talaud').toString();

                  final List<String> kelas = data['kelas'] is List
                      ? List<String>.from(
                      (data['kelas'] as List).map((e) => e.toString()))
                      : ['X-1'];
                  final String waliKelas =
                  (data['wali_kelas'] ?? (kelas.isNotEmpty ? kelas.first : ''))
                      .toString();

                  return SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                IconButton(
                                  onPressed: widget.onBack,
                                  icon: const Icon(Icons.arrow_back_ios_new_rounded),
                                  color: textColor,
                                  tooltip: 'Kembali ke Beranda',
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  'Profil Guru',
                                  style: TextStyle(
                                    fontSize: 26,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),

                            // Kartu identitas
                            _kartu(
                              cardColor: cardColor,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 64,
                                      height: 64,
                                      decoration: const BoxDecoration(
                                        color: _biru,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Center(
                                        child: Text(
                                          _inisial(nama),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 22,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            nama,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: textColor,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            'NIP $nip · Guru $mapel',
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: subtitleColor,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            sekolah.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: subtitleColor,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),

                            // Kelas yang diampu
                            _kartu(
                              cardColor: cardColor,
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Kelas yang Diampu',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),
                                        Text(
                                          '${kelas.length} kelas',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: subtitleColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: kelas.map((k) {
                                        final bool wali = k == waliKelas;
                                        return Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 14, vertical: 8),
                                          decoration: BoxDecoration(
                                            color: wali ? _biru : _biruMuda,
                                            borderRadius: BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            wali ? '$k · Wali Kelas' : k,
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: wali ? Colors.white : _biru,
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Akun & keamanan
                            _label('AKUN & KEAMANAN', subtitleColor),
                            _kartu(
                              cardColor: cardColor,
                              child: Column(
                                children: [
                                  _menuTile(
                                    icon: Icons.person_outline,
                                    judul: 'Data Diri',
                                    textColor: textColor,
                                    subtitleColor: subtitleColor,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const DataDiriGuruPage()),
                                    ),
                                  ),
                                  _garis(isDark),
                                  _menuTile(
                                    icon: Icons.lock_outline,
                                    judul: 'Ubah Kata Sandi',
                                    textColor: textColor,
                                    subtitleColor: subtitleColor,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const UbahKataSandiGuruPage()),
                                    ),
                                  ),
                                  _garis(isDark),
                                  _menuTile(
                                    icon: Icons.visibility_outlined,
                                    judul: 'Riwayat Akses Foto',
                                    subjudul: 'Catatan siapa yang melihat foto absen',
                                    textColor: textColor,
                                    subtitleColor: subtitleColor,
                                    onTap: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => const RiwayatAksesFotoGuruPage()),
                                    ),
                                  ),
                                  _garis(isDark),
                                  _menuTile(
                                    icon: Icons.info_outline,
                                    judul: 'Tentang Aplikasi',
                                    subjudul: 'Informasi versi dan pengembang',
                                    textColor: textColor,
                                    subtitleColor: subtitleColor,
                                    onTap: () => _tampilkanTentangAplikasi(context, cardColor, textColor, subtitleColor),
                                  ),
                                  _garis(isDark),
                                  // Mode Gelap (Dark Mode) Toggle
                                  ValueListenableBuilder<ThemeMode>(
                                    valueListenable: themeNotifier,
                                    builder: (context, mode, _) {
                                      final isDarkTheme = mode == ThemeMode.dark;
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                        child: Row(
                                          children: [
                                            _ikonBulat(isDarkTheme ? Icons.dark_mode_rounded : Icons.light_mode_rounded),
                                            const SizedBox(width: 14),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Mode Gelap (Dark Mode)',
                                                    style: TextStyle(
                                                        fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    isDarkTheme ? 'Aktif · Nyaman di mata' : 'Nonaktif · Tampilan terang',
                                                    style: TextStyle(fontSize: 11, color: subtitleColor),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Switch(
                                              value: isDarkTheme,
                                              onChanged: (val) {
                                                themeNotifier.value = val ? ThemeMode.dark : ThemeMode.light;
                                              },
                                              activeColor: Colors.white,
                                              activeTrackColor: _biru,
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Notifikasi
                            _label('NOTIFIKASI', subtitleColor),
                            _kartu(
                              cardColor: cardColor,
                              child: Column(
                                children: [
                                  _switchTile(
                                    icon: Icons.hourglass_empty_rounded,
                                    judul: 'Foto menunggu verifikasi',
                                    nilai: _notifFoto,
                                    textColor: textColor,
                                    onChanged: (v) => setState(() => _notifFoto = v),
                                  ),
                                  _garis(isDark),
                                  _switchTile(
                                    icon: Icons.description_outlined,
                                    judul: 'Pengajuan izin / sakit',
                                    nilai: _notifIzin,
                                    textColor: textColor,
                                    onChanged: (v) => setState(() => _notifIzin = v),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Tombol keluar
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: OutlinedButton.icon(
                                onPressed: _logout,
                                icon: const Icon(Icons.logout_rounded, size: 20),
                                label: const Text(
                                  'Keluar',
                                  style: TextStyle(
                                      fontSize: 15, fontWeight: FontWeight.bold),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red.shade700,
                                  backgroundColor: cardColor,
                                  side: BorderSide(color: Colors.red.shade300),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Center(
                              child: Text(
                                'SiAP · Kelompok 4 · Versi 1.0',
                                style: TextStyle(
                                    fontSize: 12, color: subtitleColor),
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _kartu({required Widget child, required Color cardColor}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: child,
      ),
    );
  }

  Widget _label(String teks, Color subtitleColor) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        teks,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: subtitleColor,
        ),
      ),
    );
  }

  Widget _garis(bool isDark) => Divider(height: 1, color: isDark ? Colors.white12 : Colors.grey.shade200);

  Widget _ikonBulat(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        color: _biruMuda,
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 18, color: _biru),
    );
  }

  Widget _menuTile({
    required IconData icon,
    required String judul,
    String? subjudul,
    required Color textColor,
    required Color subtitleColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            _ikonBulat(icon),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
                  ),
                  if (subjudul != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subjudul,
                      style: TextStyle(fontSize: 11, color: subtitleColor),
                    ),
                  ],
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey.shade500),
          ],
        ),
      ),
    );
  }

  Widget _switchTile({
    required IconData icon,
    required String judul,
    required bool nilai,
    required Color textColor,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Row(
        children: [
          _ikonBulat(icon),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              judul,
              style: TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: textColor),
            ),
          ),
          Switch(
            value: nilai,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: _biru,
          ),
        ],
      ),
    );
  }
}
