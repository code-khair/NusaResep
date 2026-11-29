import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/news_item.dart';
import '../theme/app_theme.dart';

/// Membuka tautan berita di browser.
Future<void> openNews(BuildContext context, NewsItem n) async {
  final ok = await launchUrl(Uri.parse(n.link),
      mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Tidak bisa membuka berita')));
  }
}

class NewsTile extends StatelessWidget {
  final NewsItem news;
  const NewsTile({super.key, required this.news});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.kartu,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => openNews(context, news),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.kunyit.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Text('📰', style: TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(news.title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(
                      [news.source, news.timeAgo]
                          .where((e) => e.isNotEmpty)
                          .join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 11, color: AppColors.teksPudar),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.open_in_new_rounded,
                  size: 18, color: AppColors.teksPudar),
            ],
          ),
        ),
      ),
    );
  }
}
