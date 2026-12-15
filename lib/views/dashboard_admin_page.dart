import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../main.dart';
import 'data_master_page.dart';
import 'admin_tools.dart';
import 'ekspor_template.dart';
import 'rekap_page.dart';

const _bg = Color(0xFFF8FAFC);
const _line = Color(0xFFE2E8F0);
const _text = Color(0xFF1E293B);
const _muted = Color(0xFF64748B);
const _blue = Color(0xFF1D5FD8);
const _blueSoft = Color(0xFFEBF3FF);
const _warnBg = Color(0xFFFFFBEB);
const _warnText = Color(0xFFB45309);
const _danger = Color(0xFFDC2626);

String formatHariTanggal(DateTime t) {
  const listHari = ['Minggu', 'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu'];
  const listBulan = [
    'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
    'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'
  ];
  final hari = listHari[t.weekday % 7];
  final bulan = listBulan[t.month - 1];
  return '$hari, ${t.day} $bulan ${t.year}';
}

String formatTanggalSingkat(DateTime t) {
  const listBulan = [
    'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
    'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
  ];
  return '${t.day} ${listBulan[t.month - 1]} ${t.year}';
}

void _keEksporTemplate(BuildContext context) => Navigator.push(
  context,
  MaterialPageRoute(builder: (_) => const EksporTemplatePage()),
);

// ---------------------------------------------------------------- Keluar
Future<void> _konfirmasiKeluar(BuildContext context) async {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
  final textColor = isDark ? Colors.white : _text;
  final subtitleColor = isDark ? Colors.white70 : _muted;

  final yakin = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Keluar Akun', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
      content: Text('Apakah kamu yakin ingin keluar dari akun admin ini?',
          style: TextStyle(fontSize: 13, color: subtitleColor)),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text('Batal', style: TextStyle(fontWeight: FontWeight.w600, color: textColor)),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: _danger,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Keluar', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );

  if (yakin != true) return;
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
}

class DashboardAdminPage extends StatelessWidget {
  const DashboardAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? const Color(0xFF0F172A) : _bg;
    final textColor = isDark ? Colors.white : _text;

    return Scaffold(
      backgroundColor: bgColor,
      body: Row(
        children: [
          const _Sidebar(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: LayoutBuilder(
                builder: (context, c) {
                  final w = c.maxWidth;
                  final wide = w >= 900;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _TopBar(),
                      const SizedBox(height: 20),
                      ValueListenableBuilder<int>(
                        valueListenable: DataStore.version,
                        builder: (context, version, child) {
                          final totalSiswa = DataStore.of('siswa').length;
                          final totalGuru = DataStore.of('guru').length;
                          final totalKelas = DataStore.of('kelas').length;
                          final totalBelumAktif = akunBelumAktif().length;

                          return _grid(w, w >= 700 ? 4 : 2, 16, [
                            _StatCard('Total Siswa Aktif', Icons.person_outline_rounded, count: totalSiswa),
                            _StatCard('Guru & Staf', Icons.school_outlined, count: totalGuru),
                            _StatCard('Kelas', Icons.apartment_outlined, count: totalKelas),
                            _StatCard('Akun Belum Aktif', Icons.shield_outlined, count: totalBelumAktif),
                          ]);
                        },
                      ),
                      const SizedBox(height: 20),
                      wide
                          ? Row(children: [
                        const Expanded(child: _TodayCard()),
                        const SizedBox(width: 16),
                        _actionButtons(context),
                      ])
                          : Column(children: [
                        const _TodayCard(),
                        const SizedBox(height: 16),
                        _actionButtons(context),
                      ]),
                      const SizedBox(height: 24),
                      Text('Data Master Sistem',
                          style: TextStyle(
                              fontSize: 15, fontWeight: FontWeight.bold, color: textColor)),
                      const SizedBox(height: 12),
                      _grid(w, w >= 1000 ? 3 : (w >= 650 ? 2 : 1), 16, const [
                        _MasterCard(kSiswa),
                        _MasterCard(kGuru),
                        _MasterCard(kKelas),
                        _MasterCard(kTahunAjaran),
                        _MasterCard(kJamAbsen),
                        _MasterCard(kHariLibur),
                      ]),
                      const SizedBox(height: 16),
                      const _AkunCard(),
                      const SizedBox(height: 24),
                      wide
                          ? const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: _PerluDirapikan()),
                          SizedBox(width: 16),
                          Expanded(child: _AktivitasTerakhir()),
                        ],
                      )
                          : const Column(children: [
                        _PerluDirapikan(),
                        SizedBox(height: 16),
                        _AktivitasTerakhir(),
                      ]),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _grid(double width, int cols, double gap, List<Widget> items) {
    final itemW = ((width - gap * (cols - 1)) / cols).floorToDouble() - 2.0;
    return Wrap(
      spacing: gap,
      runSpacing: gap,
      children: items.map((e) => SizedBox(width: itemW > 0 ? itemW : width, child: e)).toList(),
    );
  }

  static Widget _actionButtons(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _Btn('Buat Pengumuman',
            icon: Icons.campaign_rounded,
            style: _BtnStyle.primary,
            onTap: () => _bukaDialogPengumuman(context)),
        _Btn('Kelola Pengumuman',
            icon: Icons.list_alt_rounded,
            style: _BtnStyle.outline,
            onTap: () => _bukaDialogKelolaPengumuman(context)),
        _Btn('Tambah Data',
            icon: Icons.add_rounded,
            style: _BtnStyle.outline,
            onTap: () => aksiTambahData(context)),
        _Btn('Impor Excel/CSV',
            icon: Icons.upload_rounded,
            style: _BtnStyle.outline,
            onTap: () => aksiImpor(context)),
      ],
    );
  }

  static void _bukaDialogPengumuman(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : _text;
    final subtitleColor = isDark ? Colors.white70 : _muted;

    final judulController = TextEditingController();
    final isiController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.campaign_rounded, color: Color(0xFF1D5FD8)),
            const SizedBox(width: 10),
            Text('Buat Pengumuman Sekolah', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Judul Pengumuman', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 6),
              TextField(
                controller: judulController,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Contoh: Upacara Hari Senin',
                  hintStyle: TextStyle(color: subtitleColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
              const SizedBox(height: 14),
              Text('Isi Pengumuman', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 6),
              TextField(
                controller: isiController,
                maxLines: 4,
                style: TextStyle(color: textColor),
                decoration: InputDecoration(
                  hintText: 'Tulis isi pengumuman di sini...',
                  hintStyle: TextStyle(color: subtitleColor),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: TextStyle(color: subtitleColor)),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1D5FD8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () async {
              final judul = judulController.text.trim();
              final isi = isiController.text.trim();

              if (judul.isEmpty || isi.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Judul dan isi pengumuman tidak boleh kosong')),
                );
                return;
              }

              try {
                await FirebaseFirestore.instance.collection('pengumuman').add({
                  'judul': judul,
                  'isi': isi,
                  'timestamp': FieldValue.serverTimestamp(),
                });

                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Pengumuman berhasil dipublikasikan ke siswa & guru!'),
                    backgroundColor: Colors.green,
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Gagal mempublikasikan pengumuman: $e')),
                );
              }
            },
            child: const Text('Publikasikan'),
          ),
        ],
      ),
    );
  }

  static void _bukaDialogKelolaPengumuman(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
    final textColor = isDark ? Colors.white : _text;
    final subtitleColor = isDark ? Colors.white70 : _muted;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            const Icon(Icons.list_alt_rounded, color: Color(0xFF1D5FD8)),
            const SizedBox(width: 10),
            Text('Kelola Pengumuman Aktif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor)),
          ],
        ),
        content: SizedBox(
          width: 480,
          height: 360,
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('pengumuman')
                .orderBy('timestamp', descending: true)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.campaign_outlined, size: 48, color: subtitleColor),
                      const SizedBox(height: 12),
                      Text('Belum ada pengumuman aktif.', style: TextStyle(color: subtitleColor, fontSize: 13)),
                    ],
                  ),
                );
              }

              final docs = snapshot.data!.docs;

              return ListView.separated(
                itemCount: docs.length,
                separatorBuilder: (_, __) => Divider(height: 1, color: isDark ? Colors.white12 : _line),
                itemBuilder: (context, index) {
                  final doc = docs[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final judul = data['judul'] ?? 'Tanpa Judul';
                  final isi = data['isi'] ?? '';

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    title: Text(judul, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: textColor)),
                    subtitle: Text(
                      isi,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: subtitleColor),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                      tooltip: 'Hapus Pengumuman',
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: cardColor,
                            title: Text('Hapus Pengumuman', style: TextStyle(color: textColor)),
                            content: Text('Apakah Anda yakin ingin menghapus pengumuman ini?', style: TextStyle(color: subtitleColor)),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text('Batal', style: TextStyle(color: subtitleColor))),
                              FilledButton(
                                style: FilledButton.styleFrom(backgroundColor: Colors.red),
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Hapus'),
                              ),
                            ],
                          ),
                        );

                        if (confirm == true) {
                          await FirebaseFirestore.instance.collection('pengumuman').doc(doc.id).delete();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Pengumuman berhasil dihapus'), backgroundColor: Colors.green),
                            );
                          }
                        }
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Tutup', style: TextStyle(color: subtitleColor)),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Sidebar
class _Sidebar extends StatelessWidget {
  const _Sidebar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      decoration: BoxDecoration(
        color: const Color(0xFF1D5FD8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'SiAP',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5),
              ),
              const SizedBox(height: 2),
              Text(
                'SMK Negeri 1 Talaud',
                style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.8)),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const _NavItem('Dashboard', Icons.dashboard_rounded, active: true),
                  _NavItem('Data Master', Icons.storage_rounded,
                      onTap: () => _keEksporTemplate(context)),
                  _NavItem('Hasil Absen', Icons.photo_camera_rounded,
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const HasilAbsenPage()))),
                  _NavItem('Rekap', Icons.bar_chart_rounded,
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const RekapPage()))),
                ],
              ),
            ),
          ),
          const Divider(color: Colors.white24, height: 20),
          _NavItem('Keluar', Icons.logout_rounded,
              danger: true, onTap: () => _konfirmasiKeluar(context)),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final bool danger;
  final VoidCallback? onTap;
  const _NavItem(this.label, this.icon,
      {this.active = false, this.danger = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = danger
        ? const Color(0xFFFCA5A5)
        : (active ? const Color(0xFF1D5FD8) : Colors.white);

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: active ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          boxShadow: active
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Text(label,
              style: TextStyle(
                  fontSize: 12.5,
                  color: color,
                  fontWeight: active ? FontWeight.bold : FontWeight.w500)),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------- Top bar
class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : _text;
    final subtitleColor = isDark ? Colors.white70 : _muted;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Dashboard Administrator',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: textColor)),
              const SizedBox(height: 2),
              Text(
                formatHariTanggal(DateTime.now()),
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: subtitleColor),
              ),
            ],
          ),
        ),
        const NotifButton(),
        const SizedBox(width: 12),
        ValueListenableBuilder<ThemeMode>(
          valueListenable: themeNotifier,
          builder: (context, themeMode, child) {
            final isDarkMode = themeMode == ThemeMode.dark;
            return PopupMenuButton<String>(
              tooltip: 'Menu akun',
              offset: const Offset(0, 48),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (value) {
                if (value == 'keluar') _konfirmasiKeluar(context);
                if (value == 'dark_mode') {
                  themeNotifier.value = isDarkMode ? ThemeMode.light : ThemeMode.dark;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'dark_mode',
                  child: Row(
                    children: [
                      Icon(
                        isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        size: 16,
                        color: _blue,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isDarkMode ? 'Mode Terang' : 'Mode Gelap',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: textColor),
                      ),
                    ],
                  ),
                ),
                const PopupMenuItem<String>(
                  value: 'keluar',
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded, size: 16, color: _danger),
                      SizedBox(width: 8),
                      Text('Keluar',
                          style: TextStyle(fontSize: 12, color: _danger, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ],
              child: _box(
                context,
                Row(mainAxisSize: MainAxisSize.min, children: [
                  const CircleAvatar(
                    radius: 13,
                    backgroundColor: _blueSoft,
                    child: Text('A',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: _blue)),
                  ),
                  const SizedBox(width: 8),
                  Text('Admin SiAP', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: textColor)),
                  const SizedBox(width: 6),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 16, color: subtitleColor),
                ]),
                pad: 10,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _box(BuildContext context, Widget child, {double? w, double pad = 0}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: w,
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: pad),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        border: Border.all(color: isDark ? Colors.white12 : _line),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(isDark ? 0.3 : 0.02), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: child,
    );
  }
}

// ---------------------------------------------------------------- Shared
class _Card extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const _Card({required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.3 : 0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _IconCircle extends StatelessWidget {
  final IconData icon;
  final double size;
  const _IconCircle(this.icon, {this.size = 36});

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(color: _blueSoft, shape: BoxShape.circle),
    child: Icon(icon, size: 18, color: _blue),
  );
}

enum _BtnStyle { normal, primary, outline, soft }

class _Btn extends StatelessWidget {
  final String label;
  final IconData? icon;
  final _BtnStyle style;
  final VoidCallback onTap;
  final bool expand;
  const _Btn(this.label,
      {this.icon, this.style = _BtnStyle.normal, required this.onTap, this.expand = false});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color bg = isDark ? const Color(0xFF1E293B) : Colors.white;
    Color fg = isDark ? Colors.white : _text;
    Color border = isDark ? Colors.white24 : _line;
    FontWeight fw = FontWeight.w600;

    switch (style) {
      case _BtnStyle.primary:
        bg = _blue;
        fg = Colors.white;
        border = _blue;
        break;
      case _BtnStyle.outline:
        bg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF0F6FF);
        fg = _blue;
        border = _blue;
        break;
      case _BtnStyle.soft:
        bg = isDark ? const Color(0xFF334155) : _blueSoft;
        fg = _blue;
        border = isDark ? const Color(0xFF334155) : _blueSoft;
        break;
      case _BtnStyle.normal:
        break;
    }
    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: border),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
              Text(label, style: TextStyle(fontSize: 11, color: fg, fontWeight: fw)),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Stat & today
class _StatCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final int count;
  const _StatCard(this.label, this.icon, {required this.count});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : _text;
    final subtitleColor = isDark ? Colors.white70 : _muted;

    return _Card(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$count',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: textColor)),
              const SizedBox(height: 2),
              Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: subtitleColor)),
            ],
          ),
          _IconCircle(icon, size: 40),
        ],
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : _text;
    final subtitleColor = isDark ? Colors.white70 : _muted;

    return ValueListenableBuilder<int>(
      valueListenable: DataStore.version,
      builder: (context, version, child) {
        final r = ringkasAbsenHariIni();
        return _Card(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Ringkasan Absensi Hari Ini',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: subtitleColor)),
                    const SizedBox(height: 4),
                    Text(
                      'Hadir ${r['Hadir']} · Tidak hadir ${r['Tidak hadir']} · '
                          'Perlu verifikasi ${r['Perlu verifikasi']}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: textColor),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const HasilAbsenPage())),
                child: const Text('Lihat Hasil Absen',
                    style: TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold, color: _blue)),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------- Data master
class _MasterCard extends StatelessWidget {
  final DataEntity entity;
  const _MasterCard(this.entity);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : _text;
    final subtitleColor = isDark ? Colors.white70 : _muted;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _IconCircle(entity.icon, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entity.title,
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 2),
                    ValueListenableBuilder<int>(
                      valueListenable: DataStore.version,
                      builder: (context, version, child) {
                        final count = DataStore.of(entity.key).length;
                        final tgl = formatTanggalSingkat(DateTime.now());
                        return Text('$count data · Diperbarui $tgl',
                            style: TextStyle(fontSize: 10, color: subtitleColor));
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _Btn('Kelola',
                  style: _BtnStyle.soft,
                  expand: true,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => DataKelolaPage(entity: entity)))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Btn('+ Tambah',
                  expand: true, onTap: () => openDataForm(context, entity)),
            ),
          ]),
        ],
      ),
    );
  }
}

class _AkunCard extends StatelessWidget {
  const _AkunCard();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : _text;
    final subtitleColor = isDark ? Colors.white70 : _muted;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(color: _blueSoft, shape: BoxShape.circle),
                child: const Icon(Icons.shield_outlined, size: 18, color: _blue),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Manajemen Akun & Hak Akses',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.bold, color: textColor)),
                    const SizedBox(height: 2),
                    ValueListenableBuilder<int>(
                      valueListenable: DataStore.version,
                      builder: (context, version, child) {
                        final count = DataStore.of(kAkun.key).length;
                        final tgl = formatTanggalSingkat(DateTime.now());
                        return Text('$count data · Diperbarui $tgl',
                            style: TextStyle(fontSize: 10, color: subtitleColor));
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: _Btn('Kelola',
                  style: _BtnStyle.soft,
                  expand: true,
                  onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const DataKelolaPage(entity: kAkun)))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Btn('Kelola Hak Akses',
                  style: _BtnStyle.primary,
                  expand: true,
                  onTap: () => openDataForm(context, kAkun)),
            ),
          ]),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Bottom
class _Masalah {
  final String label;
  final List<Map<String, String>> Function() cari;
  final DataEntity? entity;
  const _Masalah(this.label, this.cari, this.entity);
}

class _PerluDirapikan extends StatelessWidget {
  const _PerluDirapikan();

  @override
  Widget build(BuildContext context) {
    const masalah = [
      _Masalah('Siswa tanpa kelas', siswaTanpaKelas, kSiswa),
      _Masalah('NIS ganda', nisGanda, kSiswa),
      _Masalah('Akun belum aktif', akunBelumAktif, kAkun),
      _Masalah('Impor terakhir gagal', imporGagal, null),
    ];
    return ValueListenableBuilder<int>(
      valueListenable: DataStore.version,
      builder: (context, version, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardColor = isDark ? const Color(0xFF1E293B) : Colors.white;
        final textColor = isDark ? Colors.white : _text;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF78350F) : _warnBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isDark ? const Color(0xFFD97706) : const Color(0xFFFDE68A)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Icon(Icons.warning_amber_rounded, size: 18, color: isDark ? const Color(0xFFFDE68A) : _warnText),
                const SizedBox(width: 8),
                Text('Perlu Dirapikan (Data Anomali)',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.bold, color: isDark ? const Color(0xFFFDE68A) : _warnText)),
              ]),
              const SizedBox(height: 12),
              for (final m in masalah) _baris(context, m, cardColor, textColor, isDark),
            ],
          ),
        );
      },
    );
  }

  Widget _baris(BuildContext context, _Masalah m, Color cardColor, Color textColor, bool isDark) {
    final n = m.cari().length;
    final bisa = n > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isDark ? Colors.white12 : Colors.amber.shade100),
      ),
      child: Row(children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
              color: isDark ? const Color(0xFF92400E) : const Color(0xFFFEF3C7),
              borderRadius: BorderRadius.circular(8)),
          child: Text('$n', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isDark ? const Color(0xFFFDE68A) : _warnText)),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(m.label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: textColor))),
        InkWell(
          onTap: bisa
              ? () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => m.entity == null
                  ? const ImporCsvPage()
                  : DataKelolaPage(
                  entity: m.entity!, source: m.cari, filterTitle: m.label),
            ),
          )
              : null,
          child: Text('Perbaiki',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.bold, color: bisa ? _blue : _muted)),
        ),
      ]),
    );
  }
}

class _AktivitasTerakhir extends StatelessWidget {
  const _AktivitasTerakhir();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtitleColor = isDark ? Colors.white70 : _muted;
    final textColor = isDark ? Colors.white : _text;

    return ValueListenableBuilder<int>(
      valueListenable: DataStore.version,
      builder: (context, version, child) {
        final logs = DataStore.log.take(5).toList();
        return _Card(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Aktivitas Terakhir',
                      style: TextStyle(
                          fontSize: 14, fontWeight: FontWeight.bold, color: textColor)),
                  InkWell(
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const AktivitasPage())),
                    child: const Text('Lihat semua',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold, color: _blue)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (logs.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text('Belum ada aktivitas.',
                      style: TextStyle(fontSize: 12, color: subtitleColor))),
                ),
              for (final a in logs)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(a.teks, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, color: textColor)),
                            const SizedBox(height: 2),
                            Text('oleh ${a.oleh}',
                                style: TextStyle(fontSize: 10, color: subtitleColor)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(formatWaktu(a.waktu),
                          style: TextStyle(fontSize: 10, color: subtitleColor)),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
