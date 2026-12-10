import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import 'sparkle.dart';

/// Banner utama di Homepage: gradasi biru, teks, dan ilustrasi.
class HomeBanner extends StatelessWidget {
  const HomeBanner({super.key});

  // Ubah angka-angka ini kalau posisi atau ukuran gambar perlu digeser.
  static const double _height = 168;
  static const double _bottleHeight = 200;
  static const double _bottleRight = 8;
  static const double _bottleBottom = -10;
  static const double _vaseHeight = 70;
  static const double _vaseRight = 90;
  static const double _vaseBottom = 15;

  @override
  Widget build(BuildContext context) {
    final white = Colors.white.withValues(alpha: 0.9);

    return Container(
      height: _height,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF3F80E0), Color(0xFF6B9EEA), Color(0xFFD2E8FF)],
          stops: [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          // Bintang-bintang kecil
          Positioned(right: 113, top: 50, child: Sparkle(size: 14, color: white)),
          Positioned(right: 95, top: 70, child: Sparkle(size: 12, color: white)),
          Positioned(
            right: 24,
            top: 34,
            child: const Sparkle(size: 16, color: AppColors.accent),
          ),
          // Vas (di belakang botol)
          Positioned(
            right: _vaseRight,
            bottom: _vaseBottom,
            child: Image.asset(
              'assets/images/vas.png',
              height: _vaseHeight,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          // Botol semprot (di depan)
          Positioned(
            right: _bottleRight,
            bottom: _bottleBottom,
            child: Image.asset(
              'assets/images/spraybottle.png',
              height: _bottleHeight,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          // Teks
          Padding(
            padding: const EdgeInsets.only(left: 22),
            child: Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 210,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Room, Our Care!',
                      style: TextStyle(
                        fontSize: 24,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Nikmati layanan kebersihan\ntanpa repot.',
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}