import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShoppingItem {
  final String text;
  bool done;
  ShoppingItem(this.text, {this.done = false});

  Map<String, dynamic> toJson() => {'text': text, 'done': done};
  factory ShoppingItem.fromJson(Map<String, dynamic> j) =>
      ShoppingItem(j['text'] as String, done: j['done'] as bool? ?? false);
}

/// Daftar belanja bahan masakan (disimpan permanen).
class ShoppingStore extends ChangeNotifier {
  ShoppingStore._();
  static final ShoppingStore instance = ShoppingStore._();

  static const _key = 'shopping_list';
  List<ShoppingItem> items = [];

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getString(_key);
    if (raw != null) {
      items = (jsonDecode(raw) as List)
          .map((e) => ShoppingItem.fromJson(e as Map<String, dynamic>))
          .toList();
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  /// Menambah bahan; yang sudah ada (teks sama) dilewati. Mengembalikan jumlah baru.
  Future<int> addAll(List<String> texts) async {
    var added = 0;
    for (final t in texts) {
      if (!items.any((i) => i.text == t)) {
        items.add(ShoppingItem(t));
        added++;
      }
    }
    notifyListeners();
    await _save();
    return added;
  }

  Future<void> toggle(int index) async {
    items[index].done = !items[index].done;
    notifyListeners();
    await _save();
  }

  Future<void> removeAt(int index) async {
    items.removeAt(index);
    notifyListeners();
    await _save();
  }

  Future<void> clearDone() async {
    items.removeWhere((e) => e.done);
    notifyListeners();
    await _save();
  }
}
