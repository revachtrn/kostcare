import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../data/dummy_data.dart';
import '../../data/review_data.dart';
import '../../models/review.dart';
import '../../providers/app_providers.dart';
import '../../widgets/motion.dart';
import '../../widgets/page_header.dart';
import '../../widgets/service_banner.dart';
import '../../widgets/service_tile.dart';
import 'service_detail_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavProvider>();
    final orders = context.watch<OrderProvider>().orders;

    final list = dummyServices.where((s) {
      final okCategory =
          nav.serviceFilter == 'semua' || s.category == nav.serviceFilter;
      final okQuery = s.name.toLowerCase().contains(_query.toLowerCase());
      return okCategory && okQuery;
    }).toList();

    final total = dummyServices.length;
    final cleaning =
        dummyServices.where((s) => s.category == 'cleaning').length;
    final laundry = dummyServices.where((s) => s.category == 'laundry').length;

    return Scaffold(
      backgroundColor: AppColors.background, // Pastikan background tetap konsisten
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(), // Efek scroll lebih halus
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 10), // Padding diperlebar
                child: Column(
                  children: [
                    const PageHeader(
                      title: 'Layanan',
                      subtitle: 'Pilih layanan kebersihan untuk kamarmu',
                    ),
                    const SizedBox(height: 20),
                    
                    // --- SEARCH BAR YANG LEBIH ELEGAN ---
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16), // Sudut lebih modern
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.04), // Shadow lebih halus
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: TextField(
                        onChanged: (v) => setState(() => _query = v),
                        style: GoogleFonts.inter(
                            fontSize: 14, 
                            fontWeight: FontWeight.w500,
                            color: AppColors.navy),
                        decoration: InputDecoration(
                          hintText: 'Cari layanan...',
                          hintStyle: GoogleFonts.inter(
                              color: Colors.grey.shade400, 
                              fontSize: 14,
                              fontWeight: FontWeight.w400),
                          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.primary),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const FadeSlideIn(child: ServiceBanner()),
                  ],
                ),
              ),
            ),
            
            // --- FILTER CHIPS HEADER ---
            SliverPersistentHeader(
              pinned: true,
              delegate: _ChipsHeader(
                selected: nav.serviceFilter,
                all: total,
                cleaning: cleaning,
                laundry: laundry,
                onSelect: nav.setFilter,
              ),
            ),
            
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                child: Text(
                  '${list.length} layanan tersedia',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ),
            
            // --- DAFTAR LAYANAN ---
            if (list.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.light.withValues(alpha: 0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.search_off_rounded,
                            size: 48,
                            color: AppColors.primary.withValues(alpha: 0.7)),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Layanan tidak ditemukan',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Coba gunakan kata kunci lain.',
                        style: GoogleFonts.inter(
                          fontSize: 13, 
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, i) => FadeSlideIn(
                      index: i,
                      child: ServiceTile(
                        service: list[i],
                        stats: ReviewStats.from(reviewsFor(list[i].id, orders)),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ServiceDetailScreen(service: list[i]),
                          ),
                        ),
                      ),
                    ),
                    childCount: list.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChipsHeader extends SliverPersistentHeaderDelegate {
  final String selected;
  final int all;
  final int cleaning;
  final int laundry;
  final ValueChanged<String> onSelect;

  _ChipsHeader({
    required this.selected,
    required this.all,
    required this.cleaning,
    required this.laundry,
    required this.onSelect,
  });

  @override
  double get minExtent => 60; // Sedikit lebih tinggi agar tidak sesak

  @override
  double get maxExtent => 60;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    Widget chip(String label, int count, String value) => _FilterChip(
          label: '$label · $count',
          selected: selected == value,
          onTap: () => onSelect(value),
        );

    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: AppColors.background,
        // Shadow hanya muncul saat di-scroll (menempel di bawah banner)
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 5),
                ),
              ]
            : null,
      ),
      child: Row(
        children: [
          chip('Semua', all, 'semua'),
          const SizedBox(width: 10),
          chip('Cleaning', cleaning, 'cleaning'),
          const SizedBox(width: 10),
          chip('Laundry', laundry, 'laundry'),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _ChipsHeader old) =>
      old.selected != selected ||
      old.all != all ||
      old.cleaning != cleaning ||
      old.laundry != laundry;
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
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10), // Padding lebih lega
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.circular(30), // Lebih membulat
          // Menghilangkan border kaku, diganti shadow tipis untuk yang tidak terpilih
          border: selected ? null : Border.all(color: Colors.transparent),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  )
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  )
                ],
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: selected ? Colors.white : Colors.grey.shade600, // Warna teks disesuaikan agar elegan
          ),
        ),
      ),
    );
  }
}