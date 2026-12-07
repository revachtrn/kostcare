import 'package:flutter/material.dart';
import '../../core/app_colors.dart';

class AssistantScreen extends StatelessWidget {
  const AssistantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('KostCare Assistant'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: const Center(
        child: Text(
          'KostCare Assistant segera hadir',
          style: TextStyle(color: AppColors.navy),
        ),
      ),
    );
  }
}