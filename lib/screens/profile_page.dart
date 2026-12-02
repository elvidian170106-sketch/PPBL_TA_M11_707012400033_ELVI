import 'package:flutter/material.dart';
import '../main.dart';
import '../services/report_service.dart';
import '../utils/constants.dart';
import 'login_screen.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int? _totalLaporan;

  @override
  void initState() {
    super.initState();
    _muatTotal();
  }

  Future<void> _muatTotal() async {
    try {
      final data = await ReportService().getReports();
      if (mounted) setState(() => _totalLaporan = data.length);
    } catch (_) {
      if (mounted) setState(() => _totalLaporan = 0);
    }
  }

  // ===================== LOGOUT =====================
  Future<void> _logout() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.logout, color: pinkUtama, size: 36),
        title: const Text('Logout'),
        content: const Text(
          'Yakin ingin keluar dari akun?',
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    await supabase.auth.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil logout')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final String nama = user?.userMetadata?['full_name'] ?? 'Pengguna';
    final email = user?.email ?? '-';
    final terdaftar =
        user != null ? formatTanggal(DateTime.parse(user.createdAt)) : '-';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        // Kartu profil bergradasi
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: gradasiPink,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [
              BoxShadow(
                color: pinkUtama.withValues(alpha: 0.35),
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: Colors.white,
                child: Text(
                  nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                  style: const TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    color: pinkUtama,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                nama,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Card(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.assignment_outlined,
                    color: pinkUtama),
                title: const Text('Total laporan saya'),
                trailing: _totalLaporan == null
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        '$_totalLaporan',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: teksGelap,
                        ),
                      ),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.email_outlined, color: pinkUtama),
                title: const Text('Email'),
                subtitle: Text(email),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              ListTile(
                leading: const Icon(Icons.event_outlined, color: pinkUtama),
                title: const Text('Terdaftar sejak'),
                subtitle: Text(terdaftar),
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              const ListTile(
                leading: Icon(Icons.info_outline, color: pinkUtama),
                title: Text('Tentang aplikasi'),
                subtitle:
                    Text('SmartReport v1.0 — Pelaporan Fasilitas Publik'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: _logout,
          icon: const Icon(Icons.logout, color: Colors.redAccent),
          label: const Text(
            'Logout',
            style: TextStyle(color: Colors.redAccent),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.redAccent),
          ),
        ),
      ],
    );
  }
}