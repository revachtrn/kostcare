import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/models.dart';

class BookingScreen extends StatelessWidget {
  final Service service;
  final List<Addon> addons;

  const BookingScreen({super.key, required this.service, required this.addons});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Layanan'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Center(
        child: Text(
          'Booking ${service.name} segera hadir',
          style: const TextStyle(color: AppColors.navy),
        ),
      ),
    );
  }
}