import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/app_colors.dart';
import '../../data/dummy_data.dart';
import '../../providers/app_providers.dart';
import '../../widgets/ui_parts.dart';
import '../assistant/assistant_screen.dart';
import 'article_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>();
    final nav = context.read<NavProvider>();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Halo, ${user.firstName}!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Image.asset('assets/images/logo.png', width: 28),
                      ],
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Kamar bersih, harimu lebih nyaman',
                      style: TextStyle(fontSize: 12, color: AppColors.navy),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AssistantScreen()),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.headset_mic_outlined,
                      color: AppColors.primary, size: 26),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const PromoBanner(
            title: 'Your Room,\nOur Care!',
            subtitle: 'Nikmati layanan kebersihan\ntanpa repot.',
          ),
          const SizedBox(height: 22),
          const Text(
            'Kategori Layanan',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CategoryTile(
                icon: Icons.cleaning_services_rounded,
                label: 'Cleaning Service',
                onTap: () => nav.openServices('cleaning'),
              ),
              _CategoryTile(
                icon: Icons.checkroom,
                label: 'Lipat & Setrika',
                onTap: () => nav.openServices('laundry'),
              ),
              _CategoryTile(
                icon: Icons.bathtub_outlined,
                label: 'Kamar Mandi',
                onTap: () => nav.openServices('cleaning'),
              ),
              _CategoryTile(
                icon: Icons.grid_view_rounded,
                label: 'Lainnya',
                onTap: () => nav.openServices('semua'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tips & Artikel',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
              ),
              InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ArticleListScreen()),
                ),
                child: const Text(
                  'Lihat Semua  >',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: dummyArticles.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => ArticleCard(
                article: dummyArticles[i],
                width: 210,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        ArticleDetailScreen(article: dummyArticles[i]),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _CategoryTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      child: Column(
        children: [
          Material(
            color: AppColors.light,
            borderRadius: BorderRadius.circular(18),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onTap,
              child: SizedBox(
                width: 72,
                height: 72,
                child: Icon(icon, color: AppColors.primary, size: 32),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppColors.navy,
            ),
          ),
        ],
      ),
    );
  }
}