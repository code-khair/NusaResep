import 'dart:io';

import 'package:flutter/material.dart';

import '../data/image_service.dart';
import '../models/recipe.dart';

/// Gambar resep dengan urutan sumber:
/// 1) foto dari galeri (resep buatan pengguna) -> [Recipe.imagePath]
/// 2) foto bawaan di assets/images/recipe_<id>.jpg
/// 3) [Recipe.imageUrl] bila diisi, atau foto hasil pencarian Wikipedia API
///    (untuk resep bawaan)
/// 4) blok berwarna dengan emoji bila semuanya tidak tersedia.
class RecipeImage extends StatelessWidget {
  final Recipe recipe;
  final double? width;
  final double? height;
  final double radius;
  final double emojiSize;

  const RecipeImage({
    super.key,
    required this.recipe,
    this.width,
    this.height,
    this.radius = 14,
    this.emojiSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final emoji = Container(
      width: width,
      height: height,
      color: recipe.color,
      alignment: Alignment.center,
      child: Text(recipe.emoji, style: TextStyle(fontSize: emojiSize)),
    );

    // Dibangun dari lapisan terdalam (emoji) ke terluar (foto galeri).
    Widget net(String url) => Image.network(
          url,
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => emoji,
          loadingBuilder: (context, img, progress) =>
              progress == null ? img : emoji,
        );

    Widget network() {
      final url = recipe.imageUrl;
      if (url != null && url.isNotEmpty) return net(url);
      // Resep buatan pengguna tidak dicari di Wikipedia (bisa salah cocok).
      if (recipe.isUser) return emoji;
      return FutureBuilder<String?>(
        future: ImageService.instance.lookup(recipe),
        builder: (context, snap) {
          final url = snap.data;
          return url == null ? emoji : net(url);
        },
      );
    }

    Widget asset() => Image.asset(
          'assets/images/recipe_${recipe.id}.jpg',
          width: width,
          height: height,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => network(),
        );

    final path = recipe.imagePath;
    final Widget child = (path != null && path.isNotEmpty)
        ? Image.file(
            File(path),
            width: width,
            height: height,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => asset(),
          )
        : (recipe.isUser ? network() : asset());

    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: child);
  }
}
