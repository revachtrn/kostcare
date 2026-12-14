import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // IMPORT FONT INTER
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/format.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/motion.dart';
import '../../widgets/page_header.dart';
import '../../widgets/rating_widgets.dart';
import '../../widgets/status_chip.dart';
import '../../widgets/ui_parts.dart';
import '../review/rating_screen.dart';
import '../services/service_detail_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'semua'; // 'semua', 'selesai', 'dibatalkan'

  @override
  Widget build(BuildContext context) {
    final all = context.watch<OrderProvider>().history;
    final done = all.where((o) => o.status == OrderStatus.selesai).toList();
    final cancelled =
        all.where((o) => o.status == OrderStatus.dibatalkan).toList();
    final spent = done.fold<int>(0, (sum, o) => sum + o.data.total);

    final list = switch (_filter) {
      'selesai' => done,
      'dibatalkan' => cancelled,
      _ => all,
    };

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const PageHeader(
            title: 'Riwayat Pesanan',
            subtitle: 'Semua pesananmu yang sudah selesai',
          ),
          if (all.isNotEmpty) ...[
            const SizedBox(height: 16),
            FadeSlideIn(
              child: _SummaryCard(count: done.length, spent: spent),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                _FilterChip(
                  label: 'Semua',
                  selected: _filter == 'semua',
                  onTap: () => setState(() => _filter = 'semua'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Selesai',
                  selected: _filter == 'selesai',
                  onTap: () => setState(() => _filter = 'selesai'),
                ),
                const SizedBox(width: 8),
                _FilterChip(
                  label: 'Dibatalkan',
                  selected: _filter == 'dibatalkan',
                  onTap: () => setState(() => _filter = 'dibatalkan'),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          if (list.isEmpty)
            _Empty(hasAny: all.isNotEmpty)
          else
            for (var i = 0; i < list.length; i++)
              FadeSlideIn(
                index: i,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _HistoryCard(order: list[i]),
                ),
              ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int count;
  final int spent;

  const _SummaryCard({required this.count, required this.spent});

  @override
  Widget build(BuildContext context) {
    Widget stat(IconData icon, String value, String label) => Expanded(
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      // FONT INTER
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      label,
                      // FONT INTER
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.accent],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          stat(Icons.task_alt, '$count', 'Pesanan selesai'),
          Container(
            width: 1,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            color: Colors.white.withValues(alpha: 0.3),
          ),
          stat(Icons.account_balance_wallet_outlined, rupiah(spent),
              'Total pengeluaran'),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppColors.primary : const Color(0xFFE0E7F3),
          ),
        ),
        child: Text(
          label,
          // FONT INTER
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.accent,
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  final bool hasAny;

  const _Empty({required this.hasAny});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 50),
      child: Column(
        children: [
          Icon(Icons.history,
              size: 72, color: AppColors.accent.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Text(
            hasAny ? 'Tidak ada pesanan di kategori ini' : 'Belum ada riwayat pesanan',
            // FONT INTER
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Pesanan yang sudah selesai akan muncul di sini.',
            textAlign: TextAlign.center,
            // FONT INTER
            style: GoogleFonts.inter(
              fontSize: 12, 
              color: const Color(0xFF7C8594),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Order order;

  const _HistoryCard({required this.order});

  @override
  Widget build(BuildContext context) {
    final d = order.data;
    final done = order.status == OrderStatus.selesai;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6ECF7)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              AssetPhoto(
                path: d.service.image,
                width: 68,
                height: 68,
                radius: BorderRadius.circular(14),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            d.service.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            // FONT INTER
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        StatusChip(status: order.status),
                      ],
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
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined,
                            size: 12, color: Color(0xFF7C8594)),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            // "Rab, 26 Nov 2026" -> "26 Nov 2026"
                            tanggalLengkap(d.date).substring(5),
                            // FONT INTER
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF7C8594),
                            ),
                          ),
                        ),
                        Text(
                          rupiah(d.total),
                          // FONT INTER
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              if (done && order.isReviewed) ...[
                StarRow(rating: order.serviceRating!.toDouble(), size: 16),
                const SizedBox(width: 6),
                Text(
                  'Sudah dinilai',
                  // FONT INTER
                  style: GoogleFonts.inter(
                    fontSize: 11, 
                    color: const Color(0xFF7C8594),
                  ),
                ),
              ] else if (done)
                OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RatingScreen(order: order),
                    ),
                  ),
                  icon: const Icon(Icons.star_outline_rounded,
                      size: 16, color: AppColors.primary),
                  label: Text(
                    'Beri Penilaian',
                    // FONT INTER
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    visualDensity: VisualDensity.compact,
                  ),
                )
              else
                Text(
                  'Pesanan tidak dilanjutkan',
                  // FONT INTER
                  style: GoogleFonts.inter(
                    fontSize: 11, 
                    color: const Color(0xFF7C8594),
                  ),
                ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailScreen(service: d.service),
                  ),
                ),
                icon: const Icon(Icons.replay, size: 16),
                label: Text(
                  'Pesan Lagi',
                  // FONT INTER
                  style: GoogleFonts.inter(
                    fontSize: 12, 
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}