import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/format.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_chip.dart';
import '../payment/payment_screen.dart';
import '../review/rating_screen.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<OrderProvider>().active;

    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 14, bottom: 10),
            child: Text(
              'Pesanan Saya',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const _EmptyOrders()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                    children: [
                      for (final o in list)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _OrderCard(order: o),
                        ),
                      if (list.first.status == OrderStatus.diproses ||
                          list.first.status == OrderStatus.dalamPerjalanan)
                        _Illustration(status: list.first.status),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _EmptyOrders extends StatelessWidget {
  const _EmptyOrders();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.assignment_outlined,
                size: 72, color: AppColors.accent.withValues(alpha: 0.5)),
            const SizedBox(height: 12),
            const Text(
              'Belum ada pesanan aktif',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pesan layanan kebersihan untuk kamar kosmu.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF7C8594)),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: 220,
              child: PrimaryButton(
                label: 'Pesan Layanan',
                onPressed: () => context.read<NavProvider>().openServices(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final Order order;

  const _OrderCard({required this.order});

  int get _step => switch (order.status) {
        OrderStatus.dalamPerjalanan => 1,
        OrderStatus.selesai => 2,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    final d = order.data;
    final op = context.read<OrderProvider>();
    final inProgress = order.status == OrderStatus.diproses ||
        order.status == OrderStatus.dalamPerjalanan;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pesanan #${order.code}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${tanggalLengkap(d.date)}, ${d.timeSlot.replaceAll(' ', '')}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF7C8594),
                      ),
                    ),
                  ],
                ),
              ),
              StatusChip(status: order.status),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              const Icon(Icons.cleaning_services_outlined,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  d.service.name,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              if (inProgress)
                Text(
                  'Estimasi Tiba ${order.estimate}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (order.status == OrderStatus.menungguPembayaran)
            PrimaryButton(
              label: 'Lanjutkan Pembayaran',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PaymentScreen(order: order),
                ),
              ),
            )
          else
            _Stepper(active: _step),
          if (inProgress)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () {
                  op.advance(order);
                  if (order.status == OrderStatus.selesai) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => RatingScreen(order: order),
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.fast_forward, size: 16),
                label: const Text(
                  'Simulasi: lanjutkan status',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final int active;

  const _Stepper({required this.active});

  static const _labels = ['Diproses', 'Dalam Perjalanan', 'Selesai'];

  Widget _line(bool filled) => Expanded(
        child: Container(
          height: 2,
          color: filled ? AppColors.primary : const Color(0xFFD5DAE3),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < _labels.length; i++)
          Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    i == 0 ? const Spacer() : _line(i <= active),
                    Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i <= active ? AppColors.primary : Colors.white,
                        border: Border.all(
                          color: i <= active
                              ? AppColors.primary
                              : const Color(0xFFD5DAE3),
                          width: 2,
                        ),
                      ),
                      child: i <= active
                          ? const Icon(Icons.circle,
                              size: 6, color: Colors.white)
                          : null,
                    ),
                    i == _labels.length - 1
                        ? const Spacer()
                        : _line(i < active),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  _labels[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: i == active ? FontWeight.w700 : FontWeight.w500,
                    color: i <= active
                        ? AppColors.primary
                        : const Color(0xFF7C8594),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Illustration extends StatelessWidget {
  final OrderStatus status;

  const _Illustration({required this.status});

  @override
  Widget build(BuildContext context) {
    final message = status == OrderStatus.dalamPerjalanan
        ? 'Petugas sedang dalam perjalanan menuju lokasi kos kamu.'
        : 'Pesananmu sedang diproses. Petugas akan segera berangkat.';
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Column(
        children: [
          Container(
            width: 170,
            height: 170,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.light,
            ),
            child: const Icon(
              Icons.cleaning_services_rounded,
              size: 80,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}