import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_page.dart';
import 'hasil_absen_guru_page.dart';
import 'rekap_guru_page.dart';
import 'profil_guru_page.dart';
import 'verifikasi_foto_page.dart';
import 'pengajuan_guru_page.dart';
import 'daftar_siswa_page.dart';
import 'notifikasi_guru_page.dart';

class BerandaGuruPage extends StatefulWidget {
  const BerandaGuruPage({super.key});

  @override
  State<BerandaGuruPage> createState() => _BerandaGuruPageState();
}

class _BerandaGuruPageState extends State<BerandaGuruPage> {
  int _currentIndex = 0;

  Future<void> _logout() async {
    bool? confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Konfirmasi Keluar', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text('Apakah Anda yakin ingin keluar dan kembali ke halaman login?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade700,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isDesktop = screenWidth > 768;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Column(
          children: [
            // Header hanya tampil di tab Beranda
            if (_currentIndex == 0) _buildHeader(isDesktop),

            // Isi halaman sesuai tab yang dipilih
            Expanded(child: _buildBody(isDesktop)),

            // Bottom Navigation Bar Modern
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 16,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(Icons.home_rounded, 'Beranda', 0),
                  _buildNavItem(Icons.assignment_rounded, 'Hasil Absen', 1),
                  _buildNavItem(Icons.bar_chart_rounded, 'Rekap', 2),
                  _buildNavItem(Icons.person_rounded, 'Profil', 3),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Pemilih isi halaman per tab ----------
  Widget _buildBody(bool isDesktop) {
    switch (_currentIndex) {
      case 1:
        return HasilAbsenGuruPage(
          onBack: () => setState(() => _currentIndex = 0),
        );
      case 2:
        return RekapGuruPage(
          onBack: () => setState(() => _currentIndex = 0),
          onLihatDaftarSiswa: (tanggal) => setState(() => _currentIndex = 1),
        );
      case 3:
        return ProfilGuruPage(
          onBack: () => setState(() => _currentIndex = 0),
        );
      default:
        return _buildBeranda(isDesktop);
    }
  }

  // ---------- Nama guru dari Firestore (users/{uid}, field 'nama') ----------
  Widget _buildNamaGuru() {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? 'tidak_ada';
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').doc(uid).snapshots(),
      builder: (context, snapshot) {
        final nama = snapshot.data?.data()?['nama']?.toString();
        return ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 220),
          child: Text(
            (nama == null || nama.isEmpty) ? 'Bapak/Ibu Guru' : nama,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: -0.3,
            ),
          ),
        );
      },
    );
  }

  // ---------- Header atas profesional (khusus Beranda) ----------
  Widget _buildHeader(bool isDesktop) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1D5FD8), Color(0xFF1348B2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48.0 : 20.0,
        vertical: 20.0,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Image.asset(
                  'asset/img/logo.png',
                  height: 28,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => const Text(
                    'SiAP',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF1D5FD8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Selamat pagi,',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.white.withOpacity(0.8)),
                  ),
                  const SizedBox(height: 2),
                  _buildNamaGuru(),
                ],
              ),
            ],
          ),

          // Aksi Kanan: Dropdown Kelas, Notifikasi & Tombol Logout
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: Row(
                  children: const [
                    Icon(Icons.people_outline_rounded, size: 16, color: Colors.white),
                    SizedBox(width: 6),
                    Text('Kelas X-1', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
                    SizedBox(width: 4),
                    Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: Colors.white70),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Lonceng notifikasi
              Container(
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Theme(
                  data: ThemeData(
                    iconTheme: const IconThemeData(color: Colors.white),
                  ),
                  child: const NotifikasiLonceng(),
                ),
              ),
              const SizedBox(width: 8),

              // Tombol Logout Utama
              InkWell(
                onTap: _logout,
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade700.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.red.shade300.withOpacity(0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.logout_rounded, color: Colors.white, size: 16),
                      if (isDesktop) ...[
                        const SizedBox(width: 6),
                        const Text(
                          'Keluar',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Isi tab Beranda (Professional UI) ----------
  Widget _buildBeranda(bool isDesktop) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 48.0 : 20.0,
        vertical: 24.0,
      ),
      child: Center(
        child: Container(
          constraints: BoxConstraints(maxWidth: isDesktop ? 1000 : 500),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 📢 PAPAN PENGUMUMAN SEKOLAH (Prioritas 3 - Gratis)
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('pengumuman')
                    .orderBy('timestamp', descending: true)
                    .limit(1)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  final docData = snapshot.data!.docs.first.data() as Map<String, dynamic>;
                  final judul = docData['judul'] ?? 'Pengumuman Sekolah';
                  final isi = docData['isi'] ?? '';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF93C5FD)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.02),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1D5FD8).withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.campaign_rounded, color: Color(0xFF1D5FD8), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                judul,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1E3A8A),
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                isi,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF1E40AF),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),

              // Kartu Ringkasan Absensi Berlangsung (StreamBuilder Firestore)
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('absensi').snapshots(),
                builder: (context, snapshot) {
                  int totalAbsen = 0;
                  if (snapshot.hasData) {
                    totalAbsen = snapshot.data!.docs.length;
                  }
                  double progress = totalAbsen / 30;
                  if (progress > 1.0) progress = 1.0;

                  return Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFF1D5FD8).withOpacity(0.12), width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF10B981),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Hari Ini • Live Data',
                                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.grey.shade600),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1D5FD8).withOpacity(0.08),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'Absen Berlangsung',
                                style: TextStyle(fontSize: 11.5, color: Color(0xFF1D5FD8), fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              '$totalAbsen',
                              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF1E293B)),
                            ),
                            Text(
                              '/30 siswa sudah absen',
                              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Colors.grey.shade600),
                            ),
                            const Spacer(),
                            const Text(
                              'Live Sync',
                              style: TextStyle(fontSize: 12, color: Color(0xFF10B981), fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey.shade100,
                            valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF10B981)),
                            minHeight: 10,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStatusItem('$totalAbsen', 'Hadir', const Color(0xFF10B981)),
                            _buildStatusItem('0', 'Terlambat', const Color(0xFFD97706)),
                            _buildStatusItem('0', 'Izin', const Color(0xFF1D5FD8)),
                            _buildStatusItem('${30 - totalAbsen > 0 ? 30 - totalAbsen : 0}', 'Belum', Colors.grey.shade500),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Layout Grid/Row untuk Desktop
              isDesktop
                  ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildActionSection()),
                  const SizedBox(width: 24),
                  Expanded(child: _buildRecentSection()),
                ],
              )
                  : Column(
                children: [
                  _buildActionSection(),
                  const SizedBox(height: 24),
                  _buildRecentSection(),
                ],
              ),
              const SizedBox(height: 24),

              // Menu Pintasan (Shortcut Buttons)
              Row(
                children: [
                  Expanded(
                    child: _buildShortcutButton(
                      Icons.people_alt_rounded,
                      'Daftar Siswa',
                      const Color(0xFF1D5FD8),
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const DaftarSiswaPage()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildShortcutButton(
                      Icons.verified_rounded,
                      'Verifikasi Foto',
                      const Color(0xFF1D5FD8),
                          () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const VerifikasiFotoPage()),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------- Perlu Tindakan ----------
  Widget _buildActionSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              'Perlu Tindakan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            Text('Item Baru', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B))),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              _buildActionTileLive(
                icon: Icons.hourglass_bottom_rounded,
                title: 'Foto verifikasi absensi',
                koleksi: 'absensi',
                statusMenunggu: 'Menunggu Verifikasi',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const VerifikasiFotoPage()),
                ),
              ),
              Divider(height: 1, color: Colors.grey.shade100, indent: 16, endIndent: 16),
              _buildActionTileLive(
                icon: Icons.assignment_rounded,
                title: 'Pengajuan izin / sakit',
                koleksi: 'izin',
                statusMenunggu: 'Menunggu',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IzinSakitGuruPage()),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------- Menampilkan foto selfie (base64 atau URL lama) ----------
  Widget _buildFotoSelfie(Map<String, dynamic> data) {
    final String? fotoBase64 = data['foto_base64']?.toString();
    final String? fotoUrl = data['foto_url']?.toString();

    if (fotoBase64 != null && fotoBase64.isNotEmpty) {
      try {
        return Image.memory(
          base64Decode(fotoBase64),
          fit: BoxFit.contain,
        );
      } catch (_) {
        return const Text('Foto rusak, tidak bisa ditampilkan.');
      }
    }

    if (fotoUrl != null && fotoUrl.isNotEmpty) {
      return Image.network(
        fotoUrl,
        errorBuilder: (context, error, stackTrace) =>
        const Text('Foto tidak dapat dimuat.'),
      );
    }

    return const Text('Foto tidak tersedia.');
  }

  bool _punyaFoto(Map<String, dynamic> data) {
    final b64 = data['foto_base64']?.toString() ?? '';
    final url = data['foto_url']?.toString() ?? '';
    return b64.isNotEmpty || url.isNotEmpty;
  }

  Widget _buildRecentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Absen Terbaru (Live)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
            TextButton(
              onPressed: () => setState(() => _currentIndex = 1),
              child: const Text('Lihat semua', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF1D5FD8))),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('absensi').orderBy('waktu', descending: true).limit(5).snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: CircularProgressIndicator(color: Color(0xFF1D5FD8))),
                );
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(child: Text('Belum ada siswa yang absen hari ini.', style: TextStyle(color: Colors.grey, fontSize: 13))),
                );
              }

              final docs = snapshot.data!.docs;

              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: docs.length,
                separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100, indent: 16, endIndent: 16),
                itemBuilder: (context, index) {
                  final data = docs[index].data() as Map<String, dynamic>;
                  final waktu = data['waktu'] ?? '-';
                  final status = data['status'] ?? 'Menunggu Verifikasi';
                  final adaFoto = _punyaFoto(data);

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: const Color(0xFF1D5FD8).withOpacity(0.08),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.person_rounded, color: Color(0xFF1D5FD8), size: 22),
                    ),
                    title: const Text('Siswa SMKN 1 Talaud', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                    subtitle: Text('Pukul: $waktu WITA', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                    trailing: InkWell(
                      onTap: adaFoto
                          ? () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            title: const Text('Verifikasi Foto Selfie', style: TextStyle(fontWeight: FontWeight.bold)),
                            content: SingleChildScrollView(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: _buildFotoSelfie(data),
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Tutup', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1D5FD8))),
                              ),
                            ],
                          ),
                        );
                      }
                          : null,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEBF3FF),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFF1D5FD8).withOpacity(0.3)),
                        ),
                        child: Text(
                          status,
                          style: const TextStyle(color: Color(0xFF1D5FD8), fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatusItem(String count, String label, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(count, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey.shade600)),
      ],
    );
  }

  // Item dengan angka lencana real-time dari Firestore
  Widget _buildActionTileLive({
    required IconData icon,
    required String title,
    required String koleksi,
    required String statusMenunggu,
    required VoidCallback onTap,
  }) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection(koleksi)
          .where('status', isEqualTo: statusMenunggu)
          .snapshots(),
      builder: (context, snapshot) {
        final jumlah = snapshot.hasData ? snapshot.data!.docs.length : 0;
        return _buildActionTile(icon, title, '$jumlah', onTap);
      },
    );
  }

  Widget _buildActionTile(IconData icon, String title, String badgeCount, VoidCallback onTap) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.amber.shade50,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.amber.shade800, size: 20),
      ),
      title: Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF1E293B))),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            decoration: BoxDecoration(color: Colors.amber.shade700, borderRadius: BorderRadius.circular(12)),
            child: Text(badgeCount, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 6),
          const Icon(Icons.chevron_right_rounded, size: 18, color: Colors.grey),
        ],
      ),
      onTap: onTap,
    );
  }

  // Tombol pintasan yang bisa diklik
  Widget _buildShortcutButton(IconData icon, String label, Color color, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 22),
                ),
                const SizedBox(height: 8),
                Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;
    final color = isActive ? const Color(0xFF1D5FD8) : const Color(0xFF94A3B8);
    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 10.5, color: color, fontWeight: isActive ? FontWeight.bold : FontWeight.w500)),
        ],
      ),
    );
  }
}
