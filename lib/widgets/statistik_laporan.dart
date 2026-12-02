import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/report.dart';
import '../utils/constants.dart';

/// Grafik statistik: pie chart per status & bar chart per kategori
class StatistikLaporan extends StatelessWidget {
  final List<Report> reports;
  const StatistikLaporan({super.key, required this.reports});

  static const _labelPendek = {
    'Jalan Berlubang': 'Jalan',
    'Lampu Jalan Mati': 'Lampu',
    'Trotoar Rusak': 'Trotoar',
    'Saluran Air Tersumbat': 'Saluran',
    'Lainnya': 'Lainnya',
  };

  int _jumlahStatus(String s) => reports.where((r) => r.status == s).length;

  Widget _judul(BuildContext context, String teks) => Text(
        teks,
        style: Theme.of(context)
            .textTheme
            .titleMedium
            ?.copyWith(fontWeight: FontWeight.bold, color: teksGelap),
      );

  // ---------- Pie chart status ----------
  Widget _pieStatus() {
    final sections = statusList.where((s) => _jumlahStatus(s) > 0).map((s) {
      final n = _jumlahStatus(s);
      final persen = n / reports.length * 100;
      return PieChartSectionData(
        value: n.toDouble(),
        color: warnaStatus(s),
        title: '${persen.round()}%',
        radius: 48,
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Row(
      children: [
        SizedBox(
          width: 140,
          height: 140,
          child: PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: 22,
            ),
          ),
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: statusList.map((s) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: warnaStatus(s),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(s)),
                    Text(
                      '${_jumlahStatus(s)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  // ---------- Bar chart per kategori ----------
  Widget _barKategori() {
    final jumlah = kategoriList
        .map((k) => reports.where((r) => r.kategori == k).length)
        .toList();
    final maks = jumlah.reduce(max);
    final batasY = (maks + 1).toDouble();
    final interval = maks > 8 ? (maks / 4).ceilToDouble() : 1.0;

    return SizedBox(
      height: 200,
      child: BarChart(
        BarChartData(
          maxY: batasY,
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(enabled: true),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: interval,
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: interval,
                getTitlesWidget: (value, meta) => Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= kategoriList.length) {
                    return const SizedBox();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      _labelPendek[kategoriList[i]]!,
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: [
            for (var i = 0; i < jumlah.length; i++)
              BarChartGroupData(
                x: i,
                barRods: [
                  BarChartRodData(
                    toY: jumlah[i].toDouble(),
                    color: pinkUtama,
                    width: 20,
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(6)),
                    backDrawRodData: BackgroundBarChartRodData(
                      show: true,
                      toY: batasY,
                      color: pinkPucat,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (reports.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'Statistik akan muncul setelah kamu membuat laporan.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _judul(context, 'Statistik Status Laporan'),
        const SizedBox(height: 10),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: _pieStatus(),
          ),
        ),
        const SizedBox(height: 22),
        _judul(context, 'Laporan per Kategori'),
        const SizedBox(height: 10),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 20, 16, 12),
            child: _barKategori(),
          ),
        ),
      ],
    );
  }
}