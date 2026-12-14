import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // TAMBAHAN UNTUK FONT INTER
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/format.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/motion.dart';
import '../../widgets/page_header.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/ui_parts.dart';
import '../payment/payment_screen.dart';

bool _inProgress(Order o) =>
    o.status == OrderStatus.diproses || o.status == OrderStatus.dalamPerjalanan;

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final list = context.watch<OrderProvider>().active;
    final head = list.isEmpty ? null : list.first;
    final mascotStatus = (head != null && _inProgress(head)) ? head.status : null;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: PageHeader(
              title: 'Pesanan Saya',
              subtitle: list.isEmpty
                  ? 'Pantau status pesananmu di sini'
                  : '${list.length} pesanan aktif',
            ),
          ),
          Expanded(
            child: list.isEmpty
                ? const _EmptyOrders()
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    children: [
                      for (var i = 0; i < list.length; i++)
                        FadeSlideIn(
                          index: i,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _OrderCard(order: list[i]),
                          ),
                        ),
                      if (mascotStatus != null) _Mascot(status: mascotStatus),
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
            Container(
              width: 160,
              height: 160,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.light.withValues(alpha: 0.7),
              ),
              child: Image.asset(
                'assets/images/petugas.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.assignment_outlined,
                  size: 64,
                  color: AppColors.accent,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Belum ada pesanan aktif',
              // FONT INTER
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pesan layanan kebersihan untuk kamar kosmu.',
              textAlign: TextAlign.center,
              // FONT INTER
              style: GoogleFonts.inter(
                fontSize: 12, 
                color: const Color(0xFF7C8594),
              ),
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

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE6ECF7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssetPhoto(
                path: d.service.image,
                width: 56,
                height: 56,
                radius: BorderRadius.circular(14),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      d.service.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // FONT INTER
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '#${order.code}',
                      // FONT INTER
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: const Color(0xFF7C8594),
                      ),
                    ),
                    const SizedBox(height: 6),
                    StatusChip(status: order.status),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _InfoLine(
                  icon: Icons.calendar_today_outlined,
                  text:
                      '${tanggalLengkap(d.date)}, ${d.timeSlot.replaceAll(' ', '')}',
                ),
                const SizedBox(height: 8),
                _InfoLine(
                  icon: Icons.badge_outlined,
                  text: 'Petugas: ${d.petugasPref}',
                ),
                if (_inProgress(order)) ...[
                  const SizedBox(height: 8),
                  _InfoLine(
                    icon: Icons.schedule,
                    text: 'Estimasi tiba ${order.estimate}',
                    highlight: true,
                  ),
                ],
              ],
            ),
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
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Total',
                // FONT INTER
                style: GoogleFonts.inter(
                  fontSize: 12, 
                  color: const Color(0xFF7C8594),
                ),
              ),
              const Spacer(),
              Text(
                rupiah(d.total),
                // FONT INTER
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool highlight;

  const _InfoLine({
    required this.icon,
    required this.text,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon,
            size: 15, color: highlight ? AppColors.accent : AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            // FONT INTER
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w500,
              color: highlight ? AppColors.accent : AppColors.navy,
            ),
          ),
        ),
      ],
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

  Widget _dot(int i) {
    if (i < active) {
      return Container(
        width: 18,
        height: 18,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.primary,
        ),
        child: const Icon(Icons.check, size: 12, color: Colors.white),
      );
    }
    if (i == active) {
      return const PulseDot(color: AppColors.primary, size: 18);
    }
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: const Color(0xFFD5DAE3), width: 2),
      ),
    );
  }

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
                    _dot(i),
                    i == _labels.length - 1
                        ? const Spacer()
                        : _line(i < active),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _labels[i],
                  textAlign: TextAlign.center,
                  // FONT INTER
                  style: GoogleFonts.inter(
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

class _Mascot extends StatelessWidget {
  final OrderStatus status;

  const _Mascot({required this.status});

  @override
  Widget build(BuildContext context) {
    final message = status == OrderStatus.dalamPerjalanan
        ? 'Petugas sedang dalam perjalanan menuju lokasi kos kamu.'
        : 'Pesananmu sedang diproses. Petugas akan segera berangkat.';

    return FadeSlideIn(
      index: 2,
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Column(
          children: [
            Container(
              width: 220,
              height: 220,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppColors.light,
                    AppColors.light.withValues(alpha: 0.55),
                  ],
                ),
              ),
              child: Image.asset(
                'assets/images/petugas.png',
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.cleaning_services_rounded,
                  size: 90,
                  color: AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                // FONT INTER
                style: GoogleFonts.inter(
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                  color: AppColors.accent,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}