import 'package:flutter/material.dart';
import '../models/report.dart';
import '../services/report_service.dart';
import '../utils/constants.dart';

class ReportFormScreen extends StatefulWidget {
  final Report? report; // null = tambah data, ada isi = edit data
  const ReportFormScreen({super.key, this.report});

  @override
  State<ReportFormScreen> createState() => _ReportFormScreenState();
}

class _ReportFormScreenState extends State<ReportFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ReportService();

  late final TextEditingController _judulC;
  late final TextEditingController _lokasiC;
  late final TextEditingController _deskripsiC;
  late final TextEditingController _tanggalC;

  String? _kategori;
  String _status = 'Dilaporkan';
  DateTime _tanggal = DateTime.now();
  bool _loading = false;

  bool get _isEdit => widget.report != null;

  @override
  void initState() {
    super.initState();
    final r = widget.report;
    _judulC = TextEditingController(text: r?.judul ?? '');
    _lokasiC = TextEditingController(text: r?.lokasi ?? '');
    _deskripsiC = TextEditingController(text: r?.deskripsi ?? '');
    if (r != null) {
      _kategori = r.kategori;
      _status = r.status;
      _tanggal = r.tanggal;
    }
    _tanggalC = TextEditingController(text: formatTanggal(_tanggal));
  }

  @override
  void dispose() {
    _judulC.dispose();
    _lokasiC.dispose();
    _deskripsiC.dispose();
    _tanggalC.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
        _tanggalC.text = formatTanggal(hasil);
      });
    }
  }

  // ============== CREATE & UPDATE ==============
  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final data = Report(
      id: widget.report?.id,
      judul: _judulC.text.trim(),
      kategori: _kategori!,
      lokasi: _lokasiC.text.trim(),
      deskripsi: _deskripsiC.text.trim(),
      tanggal: _tanggal,
      status: _status,
    );

    try {
      if (_isEdit) {
        await _service.updateReport(data);
      } else {
        await _service.addReport(data);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isEdit
              ? 'Laporan berhasil diperbarui'
              : 'Laporan berhasil ditambahkan'),
          backgroundColor: warnaStatus('Selesai'),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  // Kartu pengelompok field form
  Widget _bagian(String judul, IconData ikon, List<Widget> isi) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(ikon, color: pinkUtama, size: 20),
                const SizedBox(width: 8),
                Text(
                  judul,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: teksGelap,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...isi,
          ],
        ),
      ),
    );
  }

  Widget _chipStatus(String s) {
    final dipilih = _status == s;
    final warna = warnaStatus(s);
    return ChoiceChip(
      avatar: Icon(ikonStatus(s),
          size: 18, color: dipilih ? Colors.white : warna),
      label: Text(s),
      selected: dipilih,
      showCheckmark: false,
      onSelected: (_) => setState(() => _status = s),
      selectedColor: warna,
      backgroundColor: Colors.white,
      labelStyle: TextStyle(
        fontSize: 12,
        color: dipilih ? Colors.white : warna,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide(color: warna),
      shape: const StadiumBorder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Laporan' : 'Tambah Laporan'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _bagian('Informasi Laporan', Icons.edit_note, [
                // 1. Judul
                TextFormField(
                  controller: _judulC,
                  decoration: const InputDecoration(
                    labelText: 'Judul Laporan',
                    hintText: 'cth. Jalan berlubang depan pasar',
                    prefixIcon: Icon(Icons.title),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Judul wajib diisi';
                    }
                    if (v.trim().length < 5) {
                      return 'Judul minimal 5 karakter';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // 2. Kategori
                DropdownButtonFormField<String>(
                  initialValue: _kategori,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: kategoriList
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (v) => setState(() => _kategori = v),
                  validator: (v) => v == null ? 'Pilih kategori' : null,
                ),
                const SizedBox(height: 16),
                // 3. Deskripsi
                TextFormField(
                  controller: _deskripsiC,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi',
                    hintText: 'Jelaskan kondisi kerusakan',
                    alignLabelWithHint: true,
                    prefixIcon: Icon(Icons.description_outlined),
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Deskripsi wajib diisi';
                    }
                    if (v.trim().length < 10) {
                      return 'Deskripsi minimal 10 karakter';
                    }
                    return null;
                  },
                ),
              ]),
              _bagian('Lokasi & Waktu', Icons.place_outlined, [
                // 4. Lokasi
                TextFormField(
                  controller: _lokasiC,
                  decoration: const InputDecoration(
                    labelText: 'Lokasi',
                    hintText: 'cth. Jl. Telekomunikasi No. 1, Bojongsoang',
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Lokasi wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                // 5. Tanggal (DatePicker)
                TextFormField(
                  controller: _tanggalC,
                  readOnly: true,
                  onTap: _pilihTanggal,
                  decoration: const InputDecoration(
                    labelText: 'Tanggal Kejadian',
                    prefixIcon: Icon(Icons.calendar_today),
                    suffixIcon: Icon(Icons.arrow_drop_down),
                  ),
                ),
              ]),
              _bagian('Status Laporan', Icons.flag_outlined, [
                // 6. Status
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: statusList.map(_chipStatus).toList(),
                ),
              ]),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: _loading ? null : _simpan,
                icon: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(_isEdit ? 'Simpan Perubahan' : 'Kirim Laporan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}