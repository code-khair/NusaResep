import 'package:flutter/material.dart';

import '../data/shopping_store.dart';
import '../theme/app_theme.dart';

/// Halaman baru (UAS): daftar belanja bahan, diisi dari halaman detail resep.
class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = ShoppingStore.instance;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar belanja',
            style: TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: 'Hapus yang sudah dibeli',
            icon: const Icon(Icons.delete_sweep_rounded),
            onPressed: store.clearDone,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          if (store.items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('🛒', style: TextStyle(fontSize: 48)),
                    SizedBox(height: 12),
                    Text('Daftar belanja kosong',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text(
                        'Buka detail resep lalu ketuk "Tambah ke belanja".',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.teksPudar)),
                  ],
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: store.items.length,
            itemBuilder: (context, i) {
              final item = store.items[i];
              return Dismissible(
                key: ValueKey('${item.text}$i'),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: AppColors.cabai,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete_rounded, color: Colors.white),
                ),
                onDismissed: (_) => store.removeAt(i),
                child: CheckboxListTile(
                  value: item.done,
                  onChanged: (_) => store.toggle(i),
                  activeColor: AppColors.daun,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    item.text,
                    style: TextStyle(
                      decoration: item.done ? TextDecoration.lineThrough : null,
                      color: item.done ? AppColors.teksPudar : AppColors.teks,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
