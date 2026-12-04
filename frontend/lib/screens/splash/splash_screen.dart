import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/images/logo.png',
            errorBuilder: (context, error, stackTrace) => const Icon(
              Icons.home,
              size: 64,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'KostCare',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF185098),
              fontSize: 36,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your Room, Your Comfort',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}