import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'favorite_screen.dart';
import 'home_screen.dart';
import 'news_screen.dart';
import 'recipe_list_screen.dart';
import 'settings_screen.dart';

/// Kerangka utama dengan BottomNavigationBar (5 tab).
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        onSeeAll: () => setState(() => _index = 1),
        onSeeNews: () => setState(() => _index = 3),
      ),
      const RecipeListScreen(),
      const FavoriteScreen(),
      const NewsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _index,
        onTap: (i) => setState(() => _index = i),
        selectedItemColor: AppColors.daun,
        unselectedItemColor: AppColors.teksPudar,
        backgroundColor: Colors.white,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w700),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.home_rounded), label: 'Beranda'),
          BottomNavigationBarItem(
              icon: Icon(Icons.restaurant_menu_rounded), label: 'Resep'),
          BottomNavigationBarItem(
              icon: Icon(Icons.favorite_rounded), label: 'Favorit'),
          BottomNavigationBarItem(
              icon: Icon(Icons.newspaper_rounded), label: 'Berita'),
          BottomNavigationBarItem(
              icon: Icon(Icons.kitchen_rounded), label: 'Dapur'),
        ],
      ),
    );
  }
}
