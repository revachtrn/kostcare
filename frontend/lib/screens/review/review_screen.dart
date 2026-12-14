import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // IMPORT FONT INTER
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../core/format.dart';
import '../../data/review_data.dart';
import '../../models/models.dart';
import '../../models/review.dart';
import '../../providers/app_providers.dart';
import '../../widgets/rating_widgets.dart';
import '../../widgets/screen_header.dart';
import '../../widgets/ui_parts.dart';

class ReviewScreen extends StatelessWidget {
  final Service service;

  const ReviewScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final orders = context.watch<OrderProvider>().orders;
    final reviews = reviewsFor(service.id, orders);
    final stats = ReviewStats.from(reviews);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Rating & Review'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  AssetPhoto(
                    path: service.image,
                    width: double.infinity,
                    height: 150,
                    radius: BorderRadius.circular(20),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: Text(
                      service.name,
                      // FONT INTER
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  Center(
                    child: Text(
                      rupiah(service.price),
                      // FONT INTER
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Summary(stats: stats),
                  const SizedBox(height: 18),
                  Text(
                    'Ulasan Pelanggan',
                    // FONT INTER
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final r in reviews) _ReviewCard(review: r),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final ReviewStats stats;

  const _Summary({required this.stats});

  @override
  Widget build(BuildContext context) {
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
        children: [
          Text(
            'Rating Layanan',
            // FONT INTER
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Ulasan dari pelanggan yang sudah menggunakan layanan ini.',
            textAlign: TextAlign.center,
            // FONT INTER
            style: GoogleFonts.inter(
              fontSize: 11, 
              color: const Color(0xFF7C8594),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Column(
                children: [
                  Text(
                    stats.averageText,
                    // FONT INTER
                    style: GoogleFonts.inter(
                      fontSize: 38,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  StarRow(rating: stats.average, size: 16),
                  const SizedBox(height: 2),
                  Text(
                    '(${stats.count} ulasan)',
                    // FONT INTER
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      color: const Color(0xFF7C8594),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  children: [
                    for (var star = 5; star >= 1; star--)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Row(
                          children: [
                            Text(
                              '$star',
                              // FONT INTER
                              style: GoogleFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(width: 3),
                            const Icon(Icons.star_rounded,
                                size: 12, color: AppColors.star),
                            const SizedBox(width: 6),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(4),
                                child: LinearProgressIndicator(
                                  value: stats.percent(star),
                                  minHeight: 6,
                                  backgroundColor: AppColors.light,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            SizedBox(
                              width: 32,
                              child: Text(
                                '${(stats.percent(star) * 100).round()}%',
                                textAlign: TextAlign.right,
                                // FONT INTER
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  color: const Color(0xFF7C8594),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final Review review;

  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.light,
                child: Icon(Icons.person, size: 18, color: AppColors.accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  review.name,
                  // FONT INTER
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
              ),
              Text(
                review.date,
                // FONT INTER
                style: GoogleFonts.inter(
                  fontSize: 11, 
                  color: const Color(0xFF7C8594),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          StarRow(rating: review.rating.toDouble(), size: 14),
          if (review.text.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              review.text,
              // FONT INTER
              style: GoogleFonts.inter(
                fontSize: 12,
                height: 1.4,
                color: AppColors.navy,
              ),
            ),
          ],
        ],
      ),
    );
  }
}