import 'dart:convert';
import 'dart:io' show HttpDate;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:xml/xml.dart';

import '../models/news_item.dart';

/// Mengambil berita kuliner dari Google News RSS (tanpa API key).
/// Hasil terakhir disimpan di perangkat sebagai cadangan saat offline.
class NewsRepository extends ChangeNotifier {
  NewsRepository._();
  static final NewsRepository instance = NewsRepository._();

  static const topics = <String, String>{
    'Kuliner Nusantara': 'kuliner Nusantara',
    'Resep tradisional': 'resep masakan tradisional Indonesia',
    'Makanan khas daerah': 'makanan khas daerah Indonesia',
  };

  List<NewsItem> items = [];
  bool loading = false;
  bool fromCache = false;
  String? error;
  String topic = topics.keys.first;

  static String _cacheKey(String t) => 'news_cache_$t';

  Future<void> load({String? newTopic, bool force = false}) async {
    if (newTopic != null && newTopic != topic) {
      topic = newTopic;
      force = true;
    }
    if (loading || (!force && items.isNotEmpty)) return;

    loading = true;
    error = null;
    fromCache = false;
    notifyListeners();

    try {
      final q = Uri.encodeQueryComponent(topics[topic]!);
      final uri = Uri.parse(
          'https://news.google.com/rss/search?q=$q&hl=id&gl=ID&ceid=ID:id');
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) {
        throw 'Server mengembalikan kode ${res.statusCode}';
      }
      items = _parse(utf8.decode(res.bodyBytes));
      if (items.isEmpty) throw 'Tidak ada berita ditemukan';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _cacheKey(topic), jsonEncode(items.map((e) => e.toJson()).toList()));
    } catch (e) {
      // Gagal (offline/timeout): coba pakai data cadangan terakhir.
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_cacheKey(topic));
      if (saved != null) {
        items = (jsonDecode(saved) as List)
            .map((e) => NewsItem.fromJson(e as Map<String, dynamic>))
            .toList();
        fromCache = true;
        error = 'Tidak ada koneksi. Menampilkan berita tersimpan.';
      } else {
        items = [];
        error = 'Gagal memuat berita. Periksa koneksi internet.';
      }
    }

    loading = false;
    notifyListeners();
  }

  List<NewsItem> _parse(String body) {
    final doc = XmlDocument.parse(body);
    final out = <NewsItem>[];
    for (final item in doc.findAllElements('item')) {
      var title = item.getElement('title')?.innerText.trim() ?? '';
      final link = item.getElement('link')?.innerText.trim() ?? '';
      var source = item.getElement('source')?.innerText.trim() ?? '';
      if (title.isEmpty || link.isEmpty) continue;

      // Judul Google News berformat "Judul berita - Nama Sumber".
      final cut = title.lastIndexOf(' - ');
      if (cut > 0) {
        if (source.isEmpty) source = title.substring(cut + 3);
        title = title.substring(0, cut);
      }

      DateTime? date;
      final raw = item.getElement('pubDate')?.innerText.trim();
      if (raw != null) {
        try {
          date = HttpDate.parse(raw).toLocal();
        } catch (_) {}
      }
      out.add(NewsItem(
          title: title,
          source: source.isEmpty ? 'Berita' : source,
          link: link,
          published: date));
    }
    return out.take(30).toList();
  }
}
