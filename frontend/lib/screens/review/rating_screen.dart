import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // IMPORT FONT INTER
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/rating_widgets.dart';
import '../../widgets/screen_header.dart';

class RatingScreen extends StatefulWidget {
  final Order order;

  const RatingScreen({super.key, required this.order});

  @override
  State<RatingScreen> createState() => _RatingScreenState();
}

class _RatingScreenState extends State<RatingScreen> {
  int _petugas = 5;
  int _layanan = 5;
  final _reviewC = TextEditingController();

  int get _overall => ((_petugas + _layanan) / 2).round();

  String _label(int v) => switch (v) {
        5 => 'Sangat Puas',
        4 => 'Puas',
        3 => 'Cukup',
        2 => 'Kurang',
        _ => 'Buruk',
      };

  @override
  void dispose() {
    _reviewC.dispose();
    super.dispose();
  }

  void _submit() {
    final op = context.read<OrderProvider>();
    final nav = context.read<NavProvider>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    op.submitReview(
      widget.order,
      serviceRating: _layanan,
      petugasRating: _petugas,
      review: _reviewC.text,
    );
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Terima kasih atas penilaianmu!',
          style: GoogleFonts.inter(),
        ),
      ),
    );
    navigator.pop();
    nav.setTab(3);
  }

  Widget _card(Widget child) => Container(
        width: double.infinity,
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
        child: child,
      );

  Widget _ratingBlock({
    required IconData icon,
    required String title,
    required String subtitle,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.light,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 20, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                // FONT INTER
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navy,
                ),
              ),
              Text(
                subtitle,
                // FONT INTER
                style: GoogleFonts.inter(
                  fontSize: 11, 
                  color: const Color(0xFF7C8594),
                ),
              ),
              const SizedBox(height: 6),
              StarInput(value: value, onChanged: onChanged, size: 28),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const ScreenHeader(title: 'Rating Layanan'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                child: Column(
                  children: [
                    _card(
                      Column(
                        children: [
                          const Icon(Icons.check_circle,
                              size: 44, color: AppColors.primary),
                          const SizedBox(height: 6),
                          Text(
                            'Layanan Selesai!',
                            // FONT INTER
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Terima kasih telah menggunakan layanan KostCare.',
                            textAlign: TextAlign.center,
                            // FONT INTER
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF7C8594),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _card(
                      Column(
                        children: [
                          Text(
                            'Bagaimana pengalamanmu?',
                            // FONT INTER
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Beri penilaian untuk layanan ini.',
                            // FONT INTER
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF7C8594),
                            ),
                          ),
                          const SizedBox(height: 10),
                          StarRow(rating: _overall.toDouble(), size: 34),
                          const SizedBox(height: 4),
                          Text(
                            _label(_overall),
                            // FONT INTER
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.accent,
                            ),
                          ),
                          const SizedBox(height: 18),
                          _ratingBlock(
                            icon: Icons.badge_outlined,
                            title: 'Rating Petugas',
                            subtitle: 'Bagaimana kinerja petugas?',
                            value: _petugas,
                            onChanged: (v) => setState(() => _petugas = v),
                          ),
                          const SizedBox(height: 14),
                          _ratingBlock(
                            icon: Icons.cleaning_services_outlined,
                            title: 'Rating Layanan',
                            subtitle: 'Bagaimana kualitas layanan?',
                            value: _layanan,
                            onChanged: (v) => setState(() => _layanan = v),
                          ),
                          const SizedBox(height: 18),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Tulis Ulasan (Opsional)',
                              // FONT INTER
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _reviewC,
                            maxLines: 4,
                            maxLength: 500,
                            // FONT INTER
                            style: GoogleFonts.inter(
                                fontSize: 13, color: AppColors.navy),
                            decoration: InputDecoration(
                              hintText: 'Ceritakan pengalamanmu di sini...',
                              // FONT INTER
                              hintStyle: GoogleFonts.inter(
                                  color: const Color(0xFFA7ADBA), fontSize: 13),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.5),
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.5),
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: const BorderSide(
                                    color: AppColors.primary, width: 1.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(
                label: 'Kirim Penilaian',
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}