import 'package:flutter/material.dart';
import 'sparkle.dart';

/// Banner di halaman Layanan, dengan maskot petugas.
class ServiceBanner extends StatelessWidget {
  const ServiceBanner({super.key});

  // Ubah angka ini kalau posisi atau ukuran maskot perlu digeser.
  static const double _height = 124;
  static const double _mascotHeight = 118;

  @override
  Widget build(BuildContext context) {
    final white = Colors.white.withValues(alpha: 0.9);

    return Container(
      height: _height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF3F80E0), Color(0xFF6B9EEA), Color(0xFFBFDDFF)],
          stops: [0.0, 0.55, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(right: 100, top: 16, child: Sparkle(size: 14, color: white)),
          Positioned(right: 14, top: 12, child: Sparkle(size: 12, color: white)),
          Positioned(
            right: 8,
            bottom: 0,
            child: Image.asset(
              'assets/images/petugas.png',
              height: _mascotHeight,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(left: 20),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 190,
                child: Text(
                  'Bersih, Nyaman,\ndan Hemat Waktu',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}