import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'sparkle.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final star = AppColors.accent.withValues(alpha: 0.55);
    return SizedBox(
      height: 170,
      width: double.infinity,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(left: 50, top: 16, child: Sparkle(size: 30, color: star)),
          Positioned(left: 77, top: 0, child: Sparkle(size: 16, color: star)),
          Positioned(
            right: 40,
            top: 109,
            child: Sparkle(size: 20, color: star),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/logo.png', width: 92),
                const SizedBox(height: 2),
                const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: 'Kost',
                        style: TextStyle(color: AppColors.navy),
                      ),
                      TextSpan(
                        text: 'Care',
                        style: TextStyle(color: AppColors.brand),
                      ),
                    ],
                  ),
                  style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
