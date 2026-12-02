import 'package:flutter/material.dart';
import '../utils/constants.dart';

/// Header bergradasi pink untuk halaman Login & Registrasi
class AuthHeader extends StatelessWidget {
  final String judul;
  final String subjudul;
  final bool tombolKembali;

  const AuthHeader({
    super.key,
    required this.judul,
    required this.subjudul,
    this.tombolKembali = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          24, MediaQuery.of(context).padding.top + 12, 24, 36),
      decoration: const BoxDecoration(
        gradient: gradasiPink,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(36),
          bottomRight: Radius.circular(36),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (tombolKembali)
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
            )
          else
            const SizedBox(height: 24),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.location_city_rounded,
                size: 40, color: pinkUtama),
          ),
          const SizedBox(height: 16),
          Text(
            judul,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subjudul,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }
}