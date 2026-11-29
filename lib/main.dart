import 'package:flutter/material.dart';

import 'data/favorite_store.dart';
import 'data/recipe_repository.dart';
import 'data/shopping_store.dart';
import 'services/notification_service.dart';
import 'services/settings_store.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Muat data dummy dari assets/data/recipes.json sebelum aplikasi tampil.
  await RecipeRepository.instance.load();
  // Data permanen & notifikasi (UAS).
  await FavoriteStore.instance.load();
  await ShoppingStore.instance.load();
  await NotificationService.instance.init();
  await SettingsStore.instance.load();
  runApp(const NusaResepApp());
}

class NusaResepApp extends StatelessWidget {
  const NusaResepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NusaResep',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const MainShell(),
    );
  }
}
