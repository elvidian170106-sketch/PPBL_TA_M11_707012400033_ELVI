import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../utils/constants.dart';
import 'report_form_screen.dart';

class ReportListPage extends StatefulWidget {
  const ReportListPage({super.key});

  @override
  State<ReportListPage> createState() => _ReportListPageState();
}

class _ReportListPageState extends State<ReportListPage> {
  final _service = ReportService();
  final _cariC = TextEditingController();

  List<Report> _reports = [];
  bool _loading = true;
  String? _error;

  // State pencarian & filter
  String _query = '';
  String? _kategori; // null = semua kategori

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  @override
  void dispose() {
    _cariC.dispose();
    super.dispose();
  }

  // ===================== READ =====================
  Future<void> _muatData() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await _service.getReports();
      if (!mounted) return;
      setState(() => _reports = data);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal memuat data: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // ============ Pencarian + filter kategori ============
  List<Report> get _hasilFilter {
    final q = _query.trim().toLowerCase();
    return _reports.where((r) {
      final cocokKategori = _kategori == null || r.kategori == _kategori;
      final cocokCari = q.isEmpty ||
          r.judul.toLowerCase().contains(q) ||
          r.lokasi.toLowerCase().contains(q) ||
          r.deskripsi.toLowerCase().contains(q);
      return cocokKategori && cocokCari;
    }).toList();
  }

  void _resetFilter() {
    _cariC.clear();
    setState(() {
      _query = '';
      _kategori = null;
    });
  }

  // =============== CREATE / UPDATE (buka form) ===============
  Future<void> _bukaForm([Report? report]) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => ReportFormScreen(report: report)),
    );
    if (berhasil == true) _muatData();
  }

  // ===================== DELETE =====================
  Future<void> _hapus(Report report) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.delete_outline,
            color: Colors.redAccent, size: 36),
        title: const Text('Hapus Laporan'),
        content: Text(
          'Yakin ingin menghapus laporan "${report.judul}"? '
          'Data yang dihapus tidak dapat dikembalikan.',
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
              backgroundColor: Colors.redAccent,
              padding: const EdgeInsets.symmetric(horizontal: 24),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    try {
      await _service.deleteReport(report.id!);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan berhasil dihapus')),
      );
      _muatData();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // ===================== Widget =====================
  Widget _chipKategori(String label, String? nilai) {
    final dipilih = _kategori == nilai;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: dipilih,
        showCheckmark: false,
        onSelected: (_) => setState(() => _kategori = nilai),
        selectedColor: pinkUtama,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          fontSize: 12,
          color: dipilih ? Colors.white : teksGelap,
          fontWeight: dipilih ? FontWeight.w600 : FontWeight.normal,
        ),
        side: BorderSide(color: dipilih ? pinkUtama : pinkMuda),
        shape: const StadiumBorder(),
      ),
    );
  }

  Widget _buildFilter() {
    final adaFilter = _query.isNotEmpty || _kategori != null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _cariC,
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: 'Cari judul, lokasi, atau deskripsi...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _cariC.clear();
                        setState(() => _query = '');
                      },
                    ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _chipKategori('Semua', null),
                ...kategoriList.map((k) => _chipKategori(k, k)),
              ],
            ),
          ),
          if (adaFilter && !_loading)
            Row(
              children: [
                Text(
                  'Menampilkan ${_hasilFilter.length} dari '
                  '${_reports.length} laporan',
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Spacer(),
                TextButton(
                  onPressed: _resetFilter,
                  child: const Text('Reset'),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _kartuLaporan(Report r) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _bukaForm(r),
        child: Container(
          // garis warna status di sisi kiri kartu
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: warnaStatus(r.status), width: 5),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: pinkPucat,
                child: Icon(ikonKategori(r.kategori), color: pinkUtama),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.judul,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: teksGelap,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on_outlined,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            r.lokasi,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 13, color: Colors.grey),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      r.kategori,
                      style: const TextStyle(fontSize: 12, color: pinkUtama),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        StatusChip(status: r.status),
                        const SizedBox(width: 10),
                        const Icon(Icons.calendar_today,
                            size: 13, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          formatTanggal(r.tanggal),
                          style: const TextStyle(
                              fontSize: 12, color: Colors.grey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (pilihan) {
                  if (pilihan == 'edit') {
                    _bukaForm(r);
                  } else {
                    _hapus(r);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: ListTile(
                      leading: Icon(Icons.edit_outlined, color: pinkUtama),
                      title: Text('Edit'),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'hapus',
                    child: ListTile(
                      leading:
                          Icon(Icons.delete_outline, color: Colors.redAccent),
                      title: Text('Hapus'),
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

  Widget _pesanKosong(IconData ikon, String judul, String sub,
      {Widget? aksi}) {
    return ListView(
      children: [
        const SizedBox(height: 80),
        Icon(ikon, size: 80, color: pinkMuda),
        const SizedBox(height: 12),
        Text(
          judul,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 16, color: teksGelap),
        ),
        Text(
          sub,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.grey),
        ),
        if (aksi != null) Center(child: aksi),
      ],
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _muatData,
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    if (_reports.isEmpty) {
      return _pesanKosong(
        Icons.inbox_outlined,
        'Belum ada laporan',
        'Tekan tombol + Lapor untuk membuat laporan',
      );
    }

    final hasil = _hasilFilter;
    if (hasil.isEmpty) {
      return _pesanKosong(
        Icons.search_off,
        'Laporan tidak ditemukan',
        'Coba kata kunci atau kategori lain',
        aksi: TextButton(
          onPressed: _resetFilter,
          child: const Text('Reset filter'),
        ),
      );
    }

    // Read: menampilkan data dengan ListView.builder
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: hasil.length,
      itemBuilder: (context, index) => _kartuLaporan(hasil[index]),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildFilter(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _muatData,
              child: _buildBody(),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Lapor'),
      ),
    );
  }
}