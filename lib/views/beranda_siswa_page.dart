import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'riwayat_siswa_page.dart';
import 'profil_siswa_page.dart';
import 'ajukan_izin_page.dart';
import 'bantuan_page.dart';
import '../services/attendance_service.dart';

class BerandaSiswaPage extends StatefulWidget {
  const BerandaSiswaPage({super.key});

  @override
  State<BerandaSiswaPage> createState() => _BerandaSiswaPageState();
}

class _BerandaSiswaPageState extends State<BerandaSiswaPage> {
  int _currentNavIndex = 0;

  late final List<Widget> _pages;

  void _pindahTab(int index) {
    setState(() {
      _currentNavIndex = index;
    });
  }

  @override
  void initState() {
    super.initState();

    _pages = [
      _BerandaContent(
        onBukaRiwayat: () => _pindahTab(1),
      ),
      RiwayatSiswaPage(
        onKembali: () => _pindahTab(0),
      ),
      ProfilSiswaPage(
        onBack: () => _pindahTab(0),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);
    final navBg = isDark ? const Color(0xFF1E293B) : Colors.white;

    return Scaffold(
      backgroundColor: bgColor,
      body: IndexedStack(
        index: _currentNavIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBg,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.3 : 0.06),
              blurRadius: 20,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
            child: BottomNavigationBar(
              currentIndex: _currentNavIndex,
              onTap: _pindahTab,
              selectedItemColor: const Color(0xFF1D5FD8),
              unselectedItemColor: const Color(0xFF94A3B8),
              backgroundColor: navBg,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home_rounded),
                  label: 'Beranda',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.access_time_outlined),
                  activeIcon: Icon(Icons.access_time_filled_rounded),
                  label: 'Riwayat',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person_outline_rounded),
                  activeIcon: Icon(Icons.person_rounded),
                  label: 'Profil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// HALAMAN UTAMA BERANDA SISWA (PROFESSIONAL DESIGN)
// =====================================================

class _BerandaContent extends StatefulWidget {
  final VoidCallback onBukaRiwayat;

  const _BerandaContent({
    required this.onBukaRiwayat,
  });

  @override
  State<_BerandaContent> createState() => _BerandaContentState();
}

class _BerandaContentState extends State<_BerandaContent> {
  late final Stream<DateTime> _clockStream;

  @override
  void initState() {
    super.initState();
    _clockStream = Stream<DateTime>.periodic(
      const Duration(seconds: 1),
      (_) => DateTime.now(),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat pagi,';
    if (hour < 15) return 'Selamat siang,';
    if (hour < 18) return 'Selamat sore,';
    return 'Selamat malam,';
  }

  String _formatHariTanggal(DateTime t) {
    const listHari = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
    const listBulan = [
      'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
      'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
    ];
    final hari = listHari[t.weekday % 7];
    final bulan = listBulan[t.month - 1];
    return '$hari, ${t.day} $bulan ${t.year}';
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');

  String _getInitials(String name) {
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'S';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  int _calculateStreak(List<QueryDocumentSnapshot> docs) {
    final dates = docs
        .where((doc) {
          final data = doc.data() as Map<String, dynamic>;
          final st = (data['status'] ?? '').toString().toLowerCase();
          return st.contains('hadir') || st.contains('disetujui') || st.contains('terverifikasi');
        })
        .map((doc) => (doc.data() as Map<String, dynamic>)['tanggal']?.toString() ?? '')
        .where((t) => t.isNotEmpty)
        .toSet()
        .toList();

    dates.sort((a, b) => b.compareTo(a));

    if (dates.isEmpty) return 0;

    int streak = 0;
    DateTime checkDate = DateTime.now();
    
    String dateToString(DateTime d) => '${d.year}-${_twoDigits(d.month)}-${_twoDigits(d.day)}';

    String todayStr = dateToString(checkDate);
    String yesterdayStr = dateToString(checkDate.subtract(const Duration(days: 1)));

    bool hasToday = dates.contains(todayStr);
    bool hasYesterday = dates.contains(yesterdayStr);

    if (!hasToday && !hasYesterday) return 0;

    DateTime currentCheck = hasToday ? checkDate : checkDate.subtract(const Duration(days: 1));

    for (int i = 0; i < 30; i++) {
      String checkStr = dateToString(currentCheck);
      if (dates.contains(checkStr)) {
        streak++;
        currentCheck = currentCheck.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }

    return streak;
  }

  Future<void> _ambilAbsenSelfie() async {
    try {
      final attendanceService = AttendanceService();
      final XFile? image = await attendanceService.ambilSelfie();

      if (image == null) return;
      if (!mounted) return;

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return Center(
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF1D5FD8)),
                  SizedBox(height: 16),
                  Text(
                    'Mengunggah presensi ke sistem...',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                  ),
                ],
              ),
            ),
          );
        },
      );

      try {
        final User? user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          throw Exception('User belum login, silakan login ulang');
        }

        final String userId = user.uid;
        final DateTime sekarang = DateTime.now();
        final String tanggalHariIni = sekarang.toIso8601String().substring(0, 10);

        final bytes = await image.readAsBytes();
        if (bytes.isEmpty) {
          throw Exception('File foto kosong, coba ambil foto lagi');
        }

        final String fotoBase64 = base64Encode(bytes);

        final String? fotoUrl = await attendanceService.unggahFotoToStorage(image);

        await attendanceService.simpanAbsensi(
          uid: userId,
          tanggal: tanggalHariIni,
          waktu: '${_twoDigits(sekarang.hour)}:${_twoDigits(sekarang.minute)}',
          fotoBase64: fotoBase64,
          fotoUrl: fotoUrl,
          latitude: AttendanceService.sekolahLat,
          longitude: AttendanceService.sekolahLng,
        );

        if (!mounted) return;

        Navigator.of(context).pop();

        _showCustomSnackBar(
          message: 'Presensi selfie berhasil dikirim! Menunggu verifikasi guru.',
          isError: false,
        );
      } catch (e) {
        debugPrint('Gagal upload absensi: $e');
        if (!mounted) return;

        Navigator.of(context).pop();

        _showCustomSnackBar(
          message: 'Gagal mengunggah presensi: $e',
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showCustomSnackBar(
        message: 'Gagal mengambil foto: $e',
        isError: true,
      );
    }
  }

  void _showCustomSnackBar({required String message, bool isError = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red.shade700 : const Color(0xFF1D5FD8),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _bukaAjukanIzin() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const AjukanIzinSakitPage(),
      ),
    );
  }

  void _bukaBantuan() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const BantuanPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final String uid = user?.uid ?? '';
    final String todayString = DateTime.now().toIso8601String().substring(0, 10);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subtitleColor = isDark ? Colors.white70 : const Color(0xFF64748B);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. PROFESSIONAL GRADIENT HEADER BANNER
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF1D5FD8), Color(0xFF1348B2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(32),
                bottomRight: Radius.circular(32),
              ),
            ),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
                child: StreamBuilder<DocumentSnapshot>(
                  stream: uid.isNotEmpty
                      ? FirebaseFirestore.instance.collection('users').doc(uid).snapshots()
                      : null,
                  builder: (context, snapshot) {
                    String namaSiswa = 'Siswa SMKN 1 Talaud';
                    String kelasSiswa = 'Kelas Digital';

                    if (snapshot.hasData && snapshot.data!.exists) {
                      final data = snapshot.data!.data() as Map<String, dynamic>?;
                      if (data != null) {
                        namaSiswa = (data['nama'] ?? data['name'] ?? user?.displayName ?? 'Siswa').toString();
                        kelasSiswa = (data['kelas'] ?? 'Siswa').toString();
                      }
                    } else if (user?.email != null && user!.email!.isNotEmpty) {
                      namaSiswa = user.email!.split('@').first;
                    }

                    final initials = _getInitials(namaSiswa);

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle,
                                  ),
                                  child: CircleAvatar(
                                    radius: 22,
                                    backgroundColor: Colors.white,
                                    child: Text(
                                      initials,
                                      style: const TextStyle(
                                        color: Color(0xFF1D5FD8),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _getGreeting(),
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      namaSiswa,
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                        letterSpacing: -0.2,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: Colors.white.withOpacity(0.3)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.school_rounded, size: 14, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Text(
                                    kelasSiswa,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.verified_rounded, size: 16, color: Color(0xFF34D399)),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'SMK Negeri 1 Talaud · Sistem Presensi Terpadu',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w500,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Container(
                                width: 7,
                                height: 7,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF34D399),
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),

          // 2. BODY CONTENT PADDING
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 📢 PAPAN PENGUMUMAN SEKOLAH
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
                        color: isDark ? const Color(0xFF112240) : const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? const Color(0xFF3B82F6) : const Color(0xFF93C5FD)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.2 : 0.02),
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
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? const Color(0xFF93C5FD) : const Color(0xFF1E3A8A),
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  isi,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark ? Colors.white70 : const Color(0xFF1E40AF),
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

                // 🔥 STREAK KEHADIRAN
                StreamBuilder<QuerySnapshot>(
                  stream: uid.isNotEmpty
                      ? FirebaseFirestore.instance
                          .collection('absensi')
                          .where('uid', isEqualTo: uid)
                          .snapshots()
                      : null,
                  builder: (context, snapshot) {
                    int streak = 0;
                    if (snapshot.hasData) {
                      streak = _calculateStreak(snapshot.data!.docs);
                    }

                    if (streak == 0) return const SizedBox.shrink();

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: isDark
                              ? [const Color(0xFF78350F), const Color(0xFF92400E)]
                              : [const Color(0xFFFEF3C7), const Color(0xFFFDE68A)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF59E0B).withOpacity(0.4)),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.2 : 0.03),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF59E0B),
                              shape: BoxShape.circle,
                            ),
                            child: const Text('🔥', style: TextStyle(fontSize: 16)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Streak Kehadiran: $streak Hari Beruntun!',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.bold,
                                    color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Pertahankan kedisiplinan dan ketepatan waktumu setiap hari.',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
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

                // KARTU PRESENSI HERO CARD
                StreamBuilder<QuerySnapshot>(
                  stream: uid.isNotEmpty
                      ? FirebaseFirestore.instance
                          .collection('absensi')
                          .where('uid', isEqualTo: uid)
                          .where('tanggal', isEqualTo: todayString)
                          .snapshots()
                      : null,
                  builder: (context, snapshot) {
                    bool sudahAbsen = false;
                    String statusAbsen = 'Belum presensi';

                    if (snapshot.hasData && snapshot.data!.docs.isNotEmpty) {
                      sudahAbsen = true;
                      final docData = snapshot.data!.docs.first.data() as Map<String, dynamic>;
                      statusAbsen = docData['status'] ?? 'Menunggu Verifikasi';
                    }

                    return Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: const Color(0xFF1D5FD8).withOpacity(0.12),
                          width: 1.5,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(isDark ? 0.3 : 0.04),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header tanggal & badge status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.calendar_today_rounded, size: 15, color: subtitleColor),
                                  const SizedBox(width: 6),
                                  Text(
                                    _formatHariTanggal(DateTime.now()),
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: subtitleColor,
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: sudahAbsen
                                      ? (isDark ? const Color(0xFF064E3B) : const Color(0xFFE6F4EA))
                                      : (isDark ? const Color(0xFF1E3A8A) : const Color(0xFFEBF3FF)),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      sudahAbsen ? Icons.check_circle_rounded : Icons.access_time_rounded,
                                      size: 14,
                                      color: sudahAbsen ? const Color(0xFF34D399) : const Color(0xFF60A5FA),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      sudahAbsen ? statusAbsen : 'Belum Presensi',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: sudahAbsen ? const Color(0xFF34D399) : const Color(0xFF60A5FA),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Jam Realtime Digital Widget
                          StreamBuilder<DateTime>(
                            stream: _clockStream,
                            builder: (context, clockSnap) {
                              final now = clockSnap.data ?? DateTime.now();
                              final timeStr = '${_twoDigits(now.hour)}.${_twoDigits(now.minute)}';
                              final secStr = _twoDigits(now.second);

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    timeStr,
                                    style: TextStyle(
                                      fontSize: 44,
                                      fontWeight: FontWeight.w800,
                                      color: textColor,
                                      letterSpacing: -1,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    ':$secStr',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: subtitleColor,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'WITA',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: subtitleColor,
                                    ),
                                  ),
                                  const Spacer(),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'Jendela Presensi',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                          color: subtitleColor,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '06.30 - 07.15',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              );
                            },
                          ),

                          const SizedBox(height: 14),

                          // Information Notice
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                            decoration: BoxDecoration(
                              color: sudahAbsen
                                  ? (isDark ? const Color(0xFF064E3B) : Colors.green.shade50)
                                  : (isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7)),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  sudahAbsen ? Icons.verified_rounded : Icons.timer_outlined,
                                  size: 16,
                                  color: sudahAbsen ? const Color(0xFF34D399) : const Color(0xFFF59E0B),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    sudahAbsen
                                        ? 'Presensi hari ini telah berhasil terkirim dan tercatat.'
                                        : 'Lakukan presensi selfie sebelum jendela absen ditutup.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: sudahAbsen
                                          ? (isDark ? const Color(0xFFA7F3D0) : Colors.green.shade900)
                                          : (isDark ? const Color(0xFFFDE68A) : const Color(0xFFB45309)),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 20),

                          // TOMBOL ABSEN
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton.icon(
                              onPressed: sudahAbsen ? null : _ambilAbsenSelfie,
                              icon: Icon(
                                sudahAbsen ? Icons.check_circle_outline : Icons.camera_alt_rounded,
                                color: Colors.white,
                                size: 20,
                              ),
                              label: Text(
                                sudahAbsen ? 'Sudah Presensi Hari Ini' : 'Presensi Sekarang (Selfie)',
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.3,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1D5FD8),
                                disabledBackgroundColor: Colors.grey.shade400,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: sudahAbsen ? 0 : 3,
                                shadowColor: const Color(0xFF1D5FD8).withOpacity(0.4),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),

                const SizedBox(height: 22),

                // 3. MENU PINTAS
                Row(
                  children: [
                    _buildQuickMenuCard(
                      context,
                      cardColor,
                      textColor,
                      Icons.access_time_filled_rounded,
                      'Riwayat',
                      widget.onBukaRiwayat,
                    ),
                    const SizedBox(width: 12),
                    _buildQuickMenuCard(
                      context,
                      cardColor,
                      textColor,
                      Icons.article_rounded,
                      'Izin / Sakit',
                      _bukaAjukanIzin,
                    ),
                    const SizedBox(width: 12),
                    _buildQuickMenuCard(
                      context,
                      cardColor,
                      textColor,
                      Icons.help_rounded,
                      'Bantuan',
                      _bukaBantuan,
                    ),
                  ],
                ),

                const SizedBox(height: 26),

                // 4. RINGKASAN KEHADIRAN
                Text(
                  'Ringkasan Kehadiran',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                    letterSpacing: -0.3,
                  ),
                ),

                const SizedBox(height: 12),

                StreamBuilder<QuerySnapshot>(
                  stream: uid.isNotEmpty
                      ? FirebaseFirestore.instance
                          .collection('absensi')
                          .where('uid', isEqualTo: uid)
                          .snapshots()
                      : null,
                  builder: (context, snapshot) {
                    int countHadir = 0;
                    int countTerlambat = 0;
                    int countIzin = 0;

                    if (snapshot.hasData) {
                      for (var doc in snapshot.data!.docs) {
                        final data = doc.data() as Map<String, dynamic>;
                        final st = (data['status'] ?? '').toString().toLowerCase();
                        if (st.contains('hadir') || st.contains('disetujui') || st.contains('terverifikasi')) {
                          countHadir++;
                        } else if (st.contains('terlambat')) {
                          countTerlambat++;
                        } else if (st.contains('izin') || st.contains('sakit')) {
                          countIzin++;
                        }
                      }
                    }

                    return Row(
                      children: [
                        _buildSummaryItem(
                          cardColor,
                          textColor,
                          subtitleColor,
                          '$countHadir',
                          'Hadir',
                          Colors.green.shade700,
                          Icons.check_circle_rounded,
                        ),
                        const SizedBox(width: 10),
                        _buildSummaryItem(
                          cardColor,
                          textColor,
                          subtitleColor,
                          '$countTerlambat',
                          'Terlambat',
                          Colors.amber.shade800,
                          Icons.watch_later_rounded,
                        ),
                        const SizedBox(width: 10),
                        _buildSummaryItem(
                          cardColor,
                          textColor,
                          subtitleColor,
                          '$countIzin',
                          'Izin / Sakit',
                          const Color(0xFF1D5FD8),
                          Icons.description_rounded,
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 26),

                // 5. AKTIVITAS TERAKHIR
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Aktivitas Terakhir',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                        letterSpacing: -0.3,
                      ),
                    ),
                    TextButton(
                      onPressed: widget.onBukaRiwayat,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Lihat semua',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1D5FD8),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                StreamBuilder<QuerySnapshot>(
                  stream: uid.isNotEmpty
                      ? FirebaseFirestore.instance
                          .collection('absensi')
                          .where('uid', isEqualTo: uid)
                          .limit(5)
                          .snapshots()
                      : null,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 20),
                        child: Center(
                          child: CircularProgressIndicator(color: Color(0xFF1D5FD8)),
                        ),
                      );
                    }

                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                      return Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: isDark ? Colors.white12 : Colors.grey.shade200),
                        ),
                        child: Column(
                          children: [
                            Icon(Icons.history_toggle_off_rounded, size: 38, color: subtitleColor),
                            const SizedBox(height: 8),
                            Text(
                              'Belum ada riwayat presensi',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: subtitleColor),
                            ),
                          ],
                        ),
                      );
                    }

                    final docs = snapshot.data!.docs;

                    return Column(
                      children: docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final tgl = data['tanggal'] ?? '-';
                        final wkt = data['waktu'] ?? '-';
                        final st = data['status'] ?? 'Menunggu Verifikasi';

                        Color bg = const Color(0xFFEBF3FF);
                        Color fg = const Color(0xFF1D5FD8);
                        IconData iconData = Icons.access_time_rounded;

                        final stLower = st.toString().toLowerCase();
                        if (stLower.contains('hadir') || stLower.contains('disetujui') || stLower.contains('terverifikasi')) {
                          bg = isDark ? const Color(0xFF064E3B) : const Color(0xFFE6F4EA);
                          fg = isDark ? const Color(0xFFA7F3D0) : Colors.green.shade800;
                          iconData = Icons.check_circle_rounded;
                        } else if (stLower.contains('terlambat')) {
                          bg = isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
                          fg = isDark ? const Color(0xFFFDE68A) : Colors.amber.shade900;
                          iconData = Icons.watch_later_rounded;
                        } else if (stLower.contains('tolak')) {
                          bg = isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFCE8E6);
                          fg = isDark ? const Color(0xFFFCA5A5) : Colors.red.shade800;
                          iconData = Icons.cancel_rounded;
                        }

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _buildActivityItem(
                            cardColor: cardColor,
                            textColor: textColor,
                            subtitleColor: subtitleColor,
                            dateText: tgl,
                            timeText: wkt,
                            statusLabel: st,
                            statusBgColor: bg,
                            statusTextColor: fg,
                            icon: iconData,
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // WIDGET MENU PINTAS
  // =====================================================

  Widget _buildQuickMenuCard(
    BuildContext context,
    Color cardColor,
    Color textColor,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1D5FD8).withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: const Color(0xFF1D5FD8),
                      size: 22,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =====================================================
  // WIDGET RINGKASAN
  // =====================================================

  Widget _buildSummaryItem(
    Color cardColor,
    Color textColor,
    Color subtitleColor,
    String count,
    String label,
    Color color,
    IconData icon,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  icon,
                  size: 14,
                  color: color,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: subtitleColor,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // WIDGET AKTIVITAS TERAKHIR
  // =====================================================

  Widget _buildActivityItem({
    required Color cardColor,
    required Color textColor,
    required Color subtitleColor,
    required String dateText,
    required String timeText,
    required String statusLabel,
    required Color statusBgColor,
    required Color statusTextColor,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFF1D5FD8).withOpacity(0.08),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.camera_alt_outlined,
              color: Color(0xFF1D5FD8),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                dateText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '$timeText WITA',
                style: TextStyle(
                  fontSize: 12,
                  color: subtitleColor,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 10,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: statusBgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 13,
                  color: statusTextColor,
                ),
                const SizedBox(width: 5),
                Text(
                  statusLabel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: statusTextColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
