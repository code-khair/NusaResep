import 'package:flutter/material.dart';

import '../data/recipe_repository.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

/// Dialog konfirmasi lalu menghapus resep buatan pengguna.
/// Mengembalikan true bila resep jadi dihapus.
Future<bool> confirmDeleteRecipe(BuildContext context, Recipe recipe) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Hapus resep?'),
      content: Text('"${recipe.name}" akan dihapus permanen dari perangkat.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.cabai),
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
  if (ok != true) return false;

  await RecipeRepository.instance.deleteUserRecipe(recipe.id);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Resep "${recipe.name}" dihapus')),
    );
  }
  return true;
}
