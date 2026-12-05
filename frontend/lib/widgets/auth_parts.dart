import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// Garis pemisah "atau".
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(color: Color(0xFFD5DAE3))),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'atau',
            style: TextStyle(fontSize: 13, color: Color(0xFFA7ADBA)),
          ),
        ),
        Expanded(child: Divider(color: Color(0xFFD5DAE3))),
      ],
    );
  }
}

/// Teks "Belum punya akun? Daftar" / "Sudah punya akun? Login".
class AuthSwitchText extends StatelessWidget {
  final String question;
  final String action;
  final VoidCallback onTap;

  const AuthSwitchText({
    super.key,
    required this.question,
    required this.action,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '$question ',
          style: const TextStyle(fontSize: 14, color: AppColors.navy),
        ),
        GestureDetector(
          onTap: onTap,
          child: Text(
            action,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}
