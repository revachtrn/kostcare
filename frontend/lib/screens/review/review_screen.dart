import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../../models/models.dart';

class ReviewScreen extends StatelessWidget {
  final Service service;

  const ReviewScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rating & Review'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Center(
        child: Text(
          'Review ${service.name} segera hadir',
          style: const TextStyle(color: AppColors.navy),
        ),
      ),
    );
  }
}