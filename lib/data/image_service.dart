import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';

/// Mencari foto makanan lewat Wikipedia API (id.wikipedia.org), tanpa API key.
/// URL hasil pencarian disimpan di perangkat sehingga foto yang sudah pernah
/// ditemukan tidak perlu dicari ulang (hemat kuota dan bisa tampil lebih cepat).
class ImageService {
  ImageService._();
  static final ImageService instance = ImageService._();

  static const _prefsKey = 'wiki_image_urls';

  Map<String, String>? _cache; // nama resep -> URL foto
  final Map<int, Future<String?>> _inFlight = {}; // hindari panggilan ganda

  Future<Map<String, String>> _loadCache() async {
    if (_cache != null) return _cache!;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_prefsKey);
    _cache = raw == null
        ? <String, String>{}
        : Map<String, String>.from(jsonDecode(raw) as Map);
    return _cache!;
  }

  /// Mengembalikan URL foto untuk [recipe], atau null bila tidak ditemukan.
  /// Future yang sama dipakai ulang selama aplikasi berjalan.
  Future<String?> lookup(Recipe recipe) {
    return _inFlight.putIfAbsent(recipe.id, () => _fetch(recipe));
  }

  Future<String?> _fetch(Recipe recipe) async {
    final cache = await _loadCache();
    final cached = cache[recipe.name];
    if (cached != null) return cached;

    try {
      final uri = Uri.https('id.wikipedia.org', '/w/api.php', {
        'action': 'query',
        'format': 'json',
        'generator': 'search',
        'gsrsearch': recipe.name,
        'gsrlimit': '5',
        'gsrnamespace': '0',
        'prop': 'pageimages',
        'piprop': 'thumbnail',
        'pithumbsize': '600',
      });
      final res = await http.get(uri, headers: {
        // Kebijakan Wikimedia: sertakan User-Agent yang jelas.
        'User-Agent': 'NusaResep/1.0 (tugas kuliah UIN Malang)',
      }).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return null;

      final json = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      final pages = (json['query']?['pages'] as Map?)?.values.toList() ?? [];
      // Urutkan menurut peringkat pencarian, ambil yang pertama punya foto.
      pages.sort((a, b) =>
          ((a['index'] ?? 99) as num).compareTo((b['index'] ?? 99) as num));
      for (final p in pages) {
        final url = p['thumbnail']?['source'] as String?;
        if (url != null && url.isNotEmpty) {
          cache[recipe.name] = url;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_prefsKey, jsonEncode(cache));
          return url;
        }
      }
    } catch (_) {
      // Offline/timeout: biarkan jatuh ke emoji, coba lagi di sesi berikutnya.
      _inFlight.remove(recipe.id);
    }
    return null;
  }
}
