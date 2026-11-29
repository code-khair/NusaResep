/// Satu berita hasil parsing RSS.
class NewsItem {
  final String title;
  final String source;
  final String link;
  final DateTime? published;

  const NewsItem({
    required this.title,
    required this.source,
    required this.link,
    this.published,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'source': source,
        'link': link,
        'published': published?.toIso8601String(),
      };

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        title: j['title'] as String,
        source: j['source'] as String,
        link: j['link'] as String,
        published: j['published'] == null
            ? null
            : DateTime.tryParse(j['published'] as String),
      );

  /// "5 menit lalu", "3 jam lalu", "2 hari lalu".
  String get timeAgo {
    final p = published;
    if (p == null) return '';
    final d = DateTime.now().difference(p);
    if (d.inMinutes < 1) return 'baru saja';
    if (d.inMinutes < 60) return '${d.inMinutes} menit lalu';
    if (d.inHours < 24) return '${d.inHours} jam lalu';
    return '${d.inDays} hari lalu';
  }
}
