import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../data/article_data.dart';
import '../../providers/app_providers.dart';
import '../../widgets/article_card.dart';
import '../../widgets/home_banner.dart';
import '../../widgets/motion.dart';
import '../assistant/assistant_screen.dart';
import 'article_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final nav = context.read<NavProvider>();

    final categories = [
      _Category(
        Icons.cleaning_services_rounded,
        'Cleaning Service',
        () => nav.openServices('cleaning'),
      ),
      _Category(
        Icons.checkroom_rounded,
        'Lipat & Setrika',
        () => nav.openServices('laundry'),
      ),
      _Category(
        Icons.bathtub_rounded,
        'Kamar Mandi',
        () => nav.openServices('cleaning'),
      ),
      _Category(
        Icons.grid_view_rounded,
        'Lainnya',
        () => nav.openServices('semua'),
      ),
    ];

    return SafeArea(
      child: ListView(
        // Padding dikembalikan ke aslinya (ada jarak kiri-kanan 20)
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
        children: [
          // HEADER
          FadeSlideIn(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'WELCOME TO KOSTCARE',
                        style: GoogleFonts.inter(
                          fontSize: 10,
                          letterSpacing: 1.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Halo, ${user.firstName}!',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 23,
                                fontWeight: FontWeight.w800,
                                color: AppColors.navy,
                                letterSpacing: -0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          Image.asset(
                            'assets/images/logo.png',
                            width: 27,
                            height: 27,
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Kamar bersih, harimu lebih nyaman ✨',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF71839D),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // IKON CS TANPA BACKGROUND
                IconButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AssistantScreen(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.headset_mic_outlined,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // MAIN BANNER 
          // (Saya bungkus pakai SizedBox height: 160 agar agak tinggi.
          // Jika masih kurang, naikkan angka 160 menjadi 180)
          const FadeSlideIn(
            index: 1,
            child: SizedBox(
              height: 160, 
              child: HomeBanner(),
            ),
          ),

          const SizedBox(height: 13),

          // CATEGORY HEADER
          const FadeSlideIn(
            index: 2,
            child: _SectionHeader(
              title: 'Kategori Layanan',
              subtitle: 'Temukan layanan yang kamu butuhkan',
            ),
          ),

          const SizedBox(height: 8),

          // CATEGORIES
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < categories.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(
                  child: FadeSlideIn(
                    index: 3 + i,
                    child: _CategoryTile(
                      category: categories[i],
                    ),
                  ),
                ),
              ],
            ],
          ),

          const SizedBox(height: 12),

          // ARTICLE HEADER
          FadeSlideIn(
            index: 4,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Expanded(
                  child: _SectionHeader(
                    title: 'Tips & Artikel',
                    subtitle: 'Inspirasi kamar nyaman setiap hari',
                  ),
                ),
                InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ArticleListScreen(),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Lihat Semua',
                          style: GoogleFonts.inter(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.accent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 14,
                          color: AppColors.accent,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 7),

          // ARTICLES
          FadeSlideIn(
            index: 5,
            child: SizedBox(
              height: 215,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: sourceArticles.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: 14),
                itemBuilder: (context, i) => SourceArticleCard(
                  article: sourceArticles[i],
                  width: 215,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ArticleDetailScreen(
                        article: sourceArticles[i],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // FOOTER
          Center(
            child: Text(
              'KOSTCARE • YOUR ROOM, OUR CARE',
              style: GoogleFonts.inter(
                fontSize: 9,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFA4B3C8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// SECTION HEADER
class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.navy,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: GoogleFonts.inter(
            fontSize: 11,
            color: const Color(0xFF8796AA),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

// CATEGORY MODEL
class _Category {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _Category(this.icon, this.label, this.onTap);
}

// CATEGORY TILE
class _CategoryTile extends StatelessWidget {
  final _Category category;

  const _CategoryTile({
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 0.94,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF0F7FF),
                  Color(0xFFD8EAFE),
                ],
              ),
              border: Border.all(
                color: const Color(0xFFE2EEFC),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4389D9)
                      .withValues(alpha: 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: category.onTap,
                child: Center(
                  child: Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(
                      category.icon,
                      color: AppColors.primary,
                      size: 25,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 30,
          child: Text(
            category.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 10,
              height: 1.3,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}