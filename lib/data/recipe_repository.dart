import 'dart:convert';

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/recipe.dart';
import 'favorite_store.dart';

/// Sumber data tunggal untuk seluruh halaman.
///
/// Tahap sekarang : membaca file JSON lokal (assets/data/recipes.json).
/// Tahap lanjutan : ganti isi [load] dengan permintaan HTTP ke API, misalnya
///   final res = await http.get(Uri.parse('https://api.example.com/recipes'));
///   final json = jsonDecode(res.body) as Map<String, dynamic>;
/// Karena bentuk JSON-nya sama, halaman UI tidak perlu diubah.
class RecipeRepository extends ChangeNotifier {
  RecipeRepository._();
  static final RecipeRepository instance = RecipeRepository._();

  List<RecipeCategory> categories = [];
  List<Recipe> recipes = [];

  static const _userKey = 'user_recipes';

  Future<void> load() async {
    final raw = await rootBundle.loadString('assets/data/recipes.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    categories = (json['categories'] as List)
        .map((e) => RecipeCategory.fromJson(e as Map<String, dynamic>))
        .toList();
    recipes = (json['recipes'] as List)
        .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
        .toList();

    // Gabungkan dengan resep buatan pengguna yang tersimpan di perangkat.
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_userKey);
    if (saved != null) {
      final list = (jsonDecode(saved) as List)
          .map((e) => Recipe.fromJson(e as Map<String, dynamic>))
          .toList();
      recipes = [...recipes, ...list];
    }
  }

  List<Recipe> get userRecipes => recipes.where((r) => r.isUser).toList();

  int get nextId =>
      recipes.isEmpty ? 1 : recipes.map((r) => r.id).reduce((a, b) => a > b ? a : b) + 1;

  Future<void> _saveUser() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _userKey, jsonEncode(userRecipes.map((r) => r.toJson()).toList()));
  }

  Future<void> addUserRecipe(Recipe r) async {
    recipes = [...recipes, r];
    notifyListeners();
    await _saveUser();
  }

  Future<void> deleteUserRecipe(int id) async {
    final target = recipes.where((r) => r.isUser && r.id == id);
    for (final r in target) {
      final path = r.imagePath;
      if (path != null && path.isNotEmpty) {
        try {
          await File(path).delete();
        } catch (_) {}
      }
    }
    if (FavoriteStore.instance.isFavorite(id)) {
      await FavoriteStore.instance.toggle(id);
    }
    recipes = recipes.where((r) => !(r.isUser && r.id == id)).toList();
    notifyListeners();
    await _saveUser();
  }

  /// Resep yang daerahnya cocok dengan salah satu kata kunci lokasi pengguna.
  List<Recipe> byRegionKeywords(List<String> keywords) {
    final k = keywords.map((e) => e.toLowerCase()).toList();
    return recipes.where((r) => k.contains(r.region.toLowerCase())).toList();
  }

  String categoryName(String id) {
    for (final c in categories) {
      if (c.id == id) return c.name;
    }
    return id;
  }

  /// Resep dengan rating tinggi, diurutkan dari yang tertinggi.
  List<Recipe> get popular {
    final list = recipes.where((r) => r.rating >= 4.7).toList()
      ..sort((a, b) => b.rating.compareTo(a.rating));
    return list;
  }

  /// Lima resep terakhir yang ditambahkan (id terbesar).
  List<Recipe> get latest {
    final list = recipes.toList()..sort((a, b) => b.id.compareTo(a.id));
    return list.take(5).toList();
  }

  List<Recipe> search({String query = '', String? categoryId}) {
    final q = query.trim().toLowerCase();
    return recipes.where((r) {
      final matchCategory = categoryId == null || r.categoryId == categoryId;
      final matchQuery = q.isEmpty ||
          r.name.toLowerCase().contains(q) ||
          r.region.toLowerCase().contains(q) ||
          r.ingredients.any((i) => i.toLowerCase().contains(q));
      return matchCategory && matchQuery;
    }).toList();
  }
}
