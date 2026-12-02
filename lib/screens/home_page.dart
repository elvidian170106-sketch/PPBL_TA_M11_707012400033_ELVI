import 'package:flutter/material.dart';
import '../main.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../utils/constants.dart';
import '../widgets/statistik_laporan.dart';
import 'report_form_screen.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _service = ReportService();
  List<Report> _reports = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _loading = true);
    try {
      final data = await _service.getReports();
      if (!mounted) return;
      setState(() => _reports = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat data: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _buatLaporan() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const ReportFormScreen()),
    );
    if (berhasil == true) _muatData();
  }

  int _hitung(String status) =>
      _reports.where((r) => r.status == status).length;

  Widget _judulBagian(String teks) => Text(
        teks,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold, color: teksGelap),
      );

  Widget _header(String nama) {
    return Container(
      padding: const EdgeInsets.all(20),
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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, $nama 👋',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Laporkan kerusakan fasilitas publik di sekitarmu '
                  'agar kota lebih nyaman.',
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          const Icon(Icons.location_city_rounded,
              size: 56, color: Colors.white70),
        ],
      ),
    );
  }

  Widget _kartuRingkasan(
      String label, int jumlah, IconData ikon, Color warna) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: warna.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(ikon, color: warna, size: 22),
            ),
            Text(
              '$jumlah',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: teksGelap,
              ),
            ),
            Text(label,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _kartuTerbaru(Report r) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: pinkPucat,
          child: Icon(ikonKategori(r.kategori), color: pinkUtama),
        ),
        title: Text(r.judul,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${r.lokasi} • ${formatTanggal(r.tanggal)}',
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: StatusChip(status: r.status),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    final String nama = user?.userMetadata?['full_name'] ?? 'Warga';

    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _header(nama),
          const SizedBox(height: 22),
          _judulBagian('Ringkasan Laporan'),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.35,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            children: [
              _kartuRingkasan('Total Laporan', _reports.length,
                  Icons.assignment_outlined, pinkUtama),
              _kartuRingkasan('Dilaporkan', _hitung('Dilaporkan'),
                  ikonStatus('Dilaporkan'), warnaStatus('Dilaporkan')),
              _kartuRingkasan('Diproses', _hitung('Diproses'),
                  ikonStatus('Diproses'), warnaStatus('Diproses')),
              _kartuRingkasan('Selesai', _hitung('Selesai'),
                  ikonStatus('Selesai'), warnaStatus('Selesai')),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _buatLaporan,
            icon: const Icon(Icons.add_circle_outline),
            label: const Text('Buat Laporan Baru'),
          ),
          const SizedBox(height: 24),
          StatistikLaporan(reports: _reports),
          const SizedBox(height: 24),
          _judulBagian('Laporan Terbaru'),
          const SizedBox(height: 10),
          if (_reports.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'Belum ada laporan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ..._reports.take(3).map(_kartuTerbaru),
        ],
      ),
    );
  }
}