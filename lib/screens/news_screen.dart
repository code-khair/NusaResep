import 'package:flutter/material.dart';

import '../data/news_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/news_tile.dart';

/// Halaman baru (UAS): berita kuliner dari API (Google News RSS).
class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  final repo = NewsRepository.instance;

  @override
  void initState() {
    super.initState();
    // Tunda sampai frame selesai agar tidak memicu rebuild saat build berjalan.
    WidgetsBinding.instance.addPostFrameCallback((_) => repo.load());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Berita kuliner',
            style: TextStyle(fontWeight: FontWeight.w800)),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => repo.load(force: true),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: repo,
        builder: (context, _) {
          return Column(
            children: [
              SizedBox(
                height: 54,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  children: [
                    for (final t in NewsRepository.topics.keys)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(t),
                          selected: repo.topic == t,
                          showCheckmark: true,
                          backgroundColor: Colors.white,
                          selectedColor: AppColors.daun,
                          side: BorderSide(
                            color: repo.topic == t
                                ? AppColors.daun
                                : AppColors.teksPudar.withValues(alpha: 0.35),
                          ),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: repo.topic == t ? Colors.white : AppColors.teks,
                          ),
                          onSelected: (_) => repo.load(newTopic: t),
                        ),
                      ),
                  ],
                ),
              ),
              if (repo.error != null && repo.items.isNotEmpty)
                Container(
                  width: double.infinity,
                  color: AppColors.kunyit.withValues(alpha: 0.25),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(repo.error!, style: const TextStyle(fontSize: 12)),
                ),
              Expanded(child: _content()),
            ],
          );
        },
      ),
    );
  }

  Widget _content() {
    if (repo.loading && repo.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (repo.items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded,
                  size: 48, color: AppColors.teksPudar),
              const SizedBox(height: 12),
              Text(repo.error ?? 'Belum ada berita',
                  textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.daun),
                onPressed: () => repo.load(force: true),
                child: const Text('Coba lagi'),
              ),
            ],
          ),
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => repo.load(force: true),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: repo.items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (_, i) => NewsTile(news: repo.items[i]),
      ),
    );
  }
}
