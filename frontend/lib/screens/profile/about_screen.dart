import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../widgets/screen_header.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Tentang KostCare'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
                child: Column(
                  children: [
                    Image.asset('assets/images/logo.png', width: 110),
                    const SizedBox(height: 6),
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
                      style:
                          TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    const Text(
                      'Your Room, Your Comfort',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Versi 1.0.0',
                      style: TextStyle(fontSize: 11, color: Color(0xFF7C8594)),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'KostCare adalah aplikasi pemesanan layanan kebersihan dan laundry untuk penghuni kos. Pilih layanan, tentukan jadwal dan petugas, bayar dengan QRIS atau Virtual Account BCA, pantau status pesananmu, lalu beri penilaian setelah layanan selesai.',
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.5,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}