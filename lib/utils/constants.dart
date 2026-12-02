import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// ================= Palet warna soft pink =================
const pinkUtama = Color(0xFFE8739E);
const pinkMuda = Color(0xFFF8BBD0);
const pinkPucat = Color(0xFFFCE4EC);
const latarPink = Color(0xFFFFF5F8);
const teksGelap = Color(0xFF5A2A3D);

const gradasiPink = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFF7A8C4), pinkUtama],
);

// ================= Data pilihan =================
const List<String> kategoriList = [
  'Jalan Berlubang',
  'Lampu Jalan Mati',
  'Trotoar Rusak',
  'Saluran Air Tersumbat',
  'Lainnya',
];

const List<String> statusList = ['Dilaporkan', 'Diproses', 'Selesai'];

// ================= Helper =================
String formatTanggal(DateTime t) => DateFormat('dd/MM/yyyy').format(t);

Color warnaStatus(String status) {
  switch (status) {
    case 'Diproses':
      return const Color(0xFFF2A65A); // oranye lembut
    case 'Selesai':
      return const Color(0xFF5FB98E); // hijau lembut
    default:
      return const Color(0xFFE8606A); // merah lembut
  }
}

IconData ikonStatus(String status) {
  switch (status) {
    case 'Diproses':
      return Icons.engineering_outlined;
    case 'Selesai':
      return Icons.check_circle_outline;
    default:
      return Icons.campaign_outlined;
  }
}

IconData ikonKategori(String kategori) {
  switch (kategori) {
    case 'Jalan Berlubang':
      return Icons.add_road;
    case 'Lampu Jalan Mati':
      return Icons.lightbulb_outline;
    case 'Trotoar Rusak':
      return Icons.directions_walk;
    case 'Saluran Air Tersumbat':
      return Icons.water_drop_outlined;
    default:
      return Icons.report_problem_outlined;
  }
}

// ================= Widget kecil yang dipakai ulang =================
class StatusChip extends StatelessWidget {
  final String status;
  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final warna = warnaStatus(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: warna,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}