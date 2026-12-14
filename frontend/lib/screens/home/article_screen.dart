import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/app_colors.dart';
import '../../data/article_data.dart';
import '../../models/source_article.dart';
import '../../widgets/article_card.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/ui_parts.dart';

class ArticleListScreen extends StatelessWidget {
  const ArticleListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tips & Artikel'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: sourceArticles.length,
        separatorBuilder: (_, _) => const SizedBox(height: 14),
        itemBuilder: (context, i) => SourceArticleCard(
          article: sourceArticles[i],
          imageHeight: 150,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ArticleDetailScreen(article: sourceArticles[i]),
            ),
          ),
        ),
      ),
    );
  }
}

class ArticleDetailScreen extends StatelessWidget {
  final SourceArticle article;

  const ArticleDetailScreen({super.key, required this.article});

  Future<void> _openSource(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        Uri.parse(article.url),
        mode: LaunchMode.externalApplication,
      );
      if (!ok) {
        messenger.showSnackBar(
          const SnackBar(content: Text('Tautan tidak dapat dibuka')),
        );
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Tautan tidak dapat dibuka')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Artikel'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        foregroundColor: AppColors.navy,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: [
                AssetPhoto(
                  path: article.image,
                  width: double.infinity,
                  height: 200,
                  radius: BorderRadius.circular(20),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.light,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.newspaper,
                          size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        article.source,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  article.title,
                  style: const TextStyle(
                    fontSize: 21,
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  article.summary,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.55,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'Ringkasan singkat oleh KostCare. Artikel lengkap dimiliki oleh ${article.source}.',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF7C8594),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: PrimaryButton(
                label: 'Baca selengkapnya di ${article.source}',
                onPressed: () => _openSource(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}