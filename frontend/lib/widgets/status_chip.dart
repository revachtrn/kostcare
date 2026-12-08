import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/models.dart';

class StatusChip extends StatelessWidget {
  final OrderStatus status;

  const StatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (status) {
      OrderStatus.menungguPembayaran => (
          'Menunggu Pembayaran',
          const Color(0xFFFFF3D6),
          const Color(0xFF9A6A00),
        ),
      OrderStatus.diproses || OrderStatus.dalamPerjalanan => (
          'Dalam Proses',
          AppColors.light,
          AppColors.primary,
        ),
      OrderStatus.selesai => (
          'Selesai',
          const Color(0xFFD9F5E4),
          const Color(0xFF1E8449),
        ),
      OrderStatus.dibatalkan => (
          'Dibatalkan',
          const Color(0xFFFBE0E0),
          const Color(0xFFC0392B),
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}