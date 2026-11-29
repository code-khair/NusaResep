import 'package:flutter/material.dart';

import '../data/recipe_repository.dart';
import '../services/location_service.dart';
import '../services/settings_store.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_delete.dart';
import '../widgets/recipe_card.dart';
import 'add_recipe_screen.dart';
import 'shopping_list_screen.dart';

/// Halaman baru (UAS): "Dapur Saya" berisi lokasi, pengingat, belanja,
/// dan daftar resep buatan sendiri.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickTime(BuildContext context, SettingsStore s) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: s.reminderHour, minute: s.reminderMinute),
    );
    if (t != null) await s.setTime(t.hour, t.minute);
  }

  @override
  Widget build(BuildContext context) {
    final s = SettingsStore.instance;
    final loc = LocationService.instance;
    final repo = RecipeRepository.instance;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dapur saya',
            style: TextStyle(fontWeight: FontWeight.w800)),
        automaticallyImplyLeading: false,
      ),
      body: ListenableBuilder(
        listenable: Listenable.merge([s, loc, repo]),
        builder: (context, _) {
          final mine = repo.userRecipes;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _Section(
                title: 'Lokasi',
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.location_on_rounded,
                      color: AppColors.daun),
                  title: Text(loc.placeLabel ?? 'Lokasi belum terdeteksi'),
                  subtitle: Text(loc.error ??
                      (loc.hasLocation
                          ? 'Resep daerahmu tampil di Beranda.'
                          : 'Deteksi lokasi untuk rekomendasi resep daerah.')),
                  trailing: loc.loading
                      ? const Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: SizedBox(
                              width: 22,
                              height: 22,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2.5)),
                        )
                      : TextButton(
                          onPressed: loc.detect, child: const Text('Deteksi')),
                ),
              ),
              _Section(
                title: 'Pengingat memasak harian',
                child: Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      activeColor: AppColors.daun,
                      title: const Text('Aktifkan pengingat'),
                      value: s.reminderEnabled,
                      onChanged: s.setReminder,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      enabled: s.reminderEnabled,
                      leading: const Icon(Icons.alarm_rounded),
                      title: const Text('Jam pengingat'),
                      trailing: Text(
                        '${s.reminderHour.toString().padLeft(2, '0')}:${s.reminderMinute.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                            fontWeight: FontWeight.w800, fontSize: 16),
                      ),
                      onTap: s.reminderEnabled ? () => _pickTime(context, s) : null,
                    ),
                  ],
                ),
              ),
              _Section(
                title: 'Alat dapur',
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.shopping_cart_rounded,
                          color: AppColors.daun),
                      title: const Text('Daftar belanja'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const ShoppingListScreen()),
                      ),
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.add_circle_rounded,
                          color: AppColors.daun),
                      title: const Text('Tambah resep sendiri'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const AddRecipeScreen()),
                      ),
                    ),
                  ],
                ),
              ),
              _Section(
                title: 'Resep buatanku (${mine.length})',
                child: mine.isEmpty
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text('Belum ada resep buatan sendiri.',
                            style: TextStyle(color: AppColors.teksPudar)),
                      )
                    : Column(
                        children: [
                          for (final r in mine)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                children: [
                                  Expanded(child: RecipeCard(recipe: r)),
                                  IconButton(
                                    tooltip: 'Hapus',
                                    icon: const Icon(Icons.delete_rounded,
                                        color: AppColors.cabai),
                                    onPressed: () => confirmDeleteRecipe(context, r),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}
