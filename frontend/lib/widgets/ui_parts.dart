
import 'package:flutter/material.dart';
import '../core/app_colors.dart';
import '../models/models.dart';

/// Gambar dari assets dengan pengaman kalau file tidak ditemukan.
class AssetPhoto extends StatelessWidget {
  final String path;
  final double? width;
  final double? height;
  final BorderRadius radius;

  const AssetPhoto({
    super.key,
    required this.path,
    this.width,
    this.height,
    this.radius = BorderRadius.zero,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: radius,
      child: Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: width,
          height: height,
          color: AppColors.light,
          alignment: Alignment.center,
          child: const Icon(Icons.image_outlined, color: AppColors.accent),
        ),
      ),
    );
  }
}

/// Banner biru di Home dan Layanan.
class PromoBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final double height;
  final double titleSize;

  const PromoBanner({
    super.key,
    required this.title,
    required this.subtitle,
    this.height = 150,
    this.titleSize = 22,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.accent, Color(0xFF7DB2F2)],
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: const TextStyle(fontSize: 12, color: Colors.white),
                  ),
                ],
              ],
            ),
          ),
          Container(
            width: height * 0.6,
            height: height * 0.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.25),
            ),
            child: Icon(
              Icons.cleaning_services_rounded,
              color: Colors.white,
              size: height * 0.32,
            ),
          ),
        ],
      ),
    );
  }
}

/// Kartu layanan pada daftar Layanan.
class ServiceCard extends StatelessWidget {
  final Service service;
  final VoidCallback onTap;

  const ServiceCard({super.key, required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.white,
        elevation: 1.5,
        shadowColor: Colors.black12,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                AssetPhoto(
                  path: service.image,
                  width: 58,
                  height: 58,
                  radius: BorderRadius.circular(10),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        service.shortDesc,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF7C8594),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFFA7ADBA)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kartu artikel (dipakai di Home dan daftar artikel).
class ArticleCard extends StatelessWidget {
  final Article article;
  final double? width;
  final double imageHeight;
  final VoidCallback onTap;

  const ArticleCard({
    super.key,
    required this.article,
    required this.onTap,
    this.width,
    this.imageHeight = 105,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Material(
        color: Colors.white,
        elevation: 1.5,
        shadowColor: Colors.black12,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AssetPhoto(
                path: article.image,
                width: double.infinity,
                height: imageHeight,
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      article.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${article.readMinutes} menit baca',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF7C8594),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
