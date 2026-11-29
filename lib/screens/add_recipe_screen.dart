import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../data/recipe_repository.dart';
import '../models/recipe.dart';
import '../theme/app_theme.dart';

/// Halaman baru (UAS): form untuk menambah resep buatan sendiri.
/// Resep disimpan permanen di perangkat dan langsung muncul di semua halaman.
class AddRecipeScreen extends StatefulWidget {
  const AddRecipeScreen({super.key});

  @override
  State<AddRecipeScreen> createState() => _AddRecipeScreenState();
}

class _AddRecipeScreenState extends State<AddRecipeScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _region = TextEditingController();
  final _emoji = TextEditingController(text: '🍽️');
  final _duration = TextEditingController(text: '30');
  final _servings = TextEditingController(text: '2');
  final _desc = TextEditingController();
  final _ingredients = TextEditingController();
  final _steps = TextEditingController();

  String? _categoryId;
  File? _photo; // foto terpilih (sementara, belum disalin)
  String _difficulty = 'Mudah';

  static const _colors = ['#F6D58E', '#E8B4A0', '#BFE3B4', '#C9D6F2', '#E6C9F0'];

  @override
  void dispose() {
    for (final c in [_name, _region, _emoji, _duration, _servings, _desc, _ingredients, _steps]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _lines(String s) =>
      s.split('\n').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

  String? _required(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null;

  String? _number(String? v) {
    final n = int.tryParse(v ?? '');
    return (n == null || n <= 0) ? 'Isi angka > 0' : null;
  }

  Future<void> _pickPhoto(ImageSource source) async {
    final picked = await ImagePicker()
        .pickImage(source: source, maxWidth: 1200, imageQuality: 85);
    if (picked != null) setState(() => _photo = File(picked.path));
  }

  void _photoSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: const Text('Pilih dari galeri'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_rounded),
              title: const Text('Ambil foto'),
              onTap: () {
                Navigator.pop(ctx);
                _pickPhoto(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Menyalin foto ke penyimpanan aplikasi agar tidak hilang bersama cache.
  Future<String?> _persistPhoto(int id) async {
    final photo = _photo;
    if (photo == null) return null;
    final dir = await getApplicationDocumentsDirectory();
    final dest =
        '${dir.path}/recipe_${id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    await photo.copy(dest);
    return dest;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final repo = RecipeRepository.instance;
    final id = repo.nextId;
    final photoPath = await _persistPhoto(id);

    final recipe = Recipe(
      id: id,
      name: _name.text.trim(),
      categoryId: _categoryId!,
      region: _region.text.trim(),
      emoji: _emoji.text.trim().isEmpty ? '🍽️' : _emoji.text.trim(),
      colorHex: _colors[id % _colors.length],
      imageUrl: '',
      imagePath: photoPath,
      duration: int.parse(_duration.text),
      servings: int.parse(_servings.text),
      difficulty: _difficulty,
      rating: 4.0,
      description: _desc.text.trim(),
      ingredients: _lines(_ingredients.text),
      steps: _lines(_steps.text),
      isUser: true,
    );

    await repo.addUserRecipe(recipe);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Resep "${recipe.name}" tersimpan')),
    );
    Navigator.pop(context);
  }

  InputDecoration _dec(String label, {String? hint}) => InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cats = RecipeRepository.instance.categories;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tambah resep',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            GestureDetector(
              onTap: _photoSheet,
              child: Container(
                height: 160,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                clipBehavior: Clip.antiAlias,
                child: _photo == null
                    ? const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_rounded,
                              size: 36, color: AppColors.daun),
                          SizedBox(height: 8),
                          Text('Tambah foto makanan (opsional)'),
                        ],
                      )
                    : Image.file(_photo!,
                        width: double.infinity, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
                controller: _name,
                decoration: _dec('Nama resep'),
                validator: _required),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _categoryId,
              decoration: _dec('Kategori'),
              items: [
                for (final c in cats)
                  DropdownMenuItem(value: c.id, child: Text('${c.emoji} ${c.name}')),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
              validator: (v) => v == null ? 'Pilih kategori' : null,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextFormField(
                      controller: _region,
                      decoration: _dec('Daerah', hint: 'mis. Jawa Timur'),
                      validator: _required),
                ),
                const SizedBox(width: 10),
                Expanded(
                    child: TextFormField(
                        controller: _emoji, decoration: _dec('Emoji'))),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                      controller: _duration,
                      keyboardType: TextInputType.number,
                      decoration: _dec('Durasi (mnt)'),
                      validator: _number),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextFormField(
                      controller: _servings,
                      keyboardType: TextInputType.number,
                      decoration: _dec('Porsi'),
                      validator: _number),
                ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _difficulty,
              decoration: _dec('Tingkat kesulitan'),
              items: const [
                DropdownMenuItem(value: 'Mudah', child: Text('Mudah')),
                DropdownMenuItem(value: 'Sedang', child: Text('Sedang')),
                DropdownMenuItem(value: 'Sulit', child: Text('Sulit')),
              ],
              onChanged: (v) => setState(() => _difficulty = v ?? 'Mudah'),
            ),
            const SizedBox(height: 12),
            TextFormField(
                controller: _desc,
                maxLines: 3,
                decoration: _dec('Deskripsi singkat'),
                validator: _required),
            const SizedBox(height: 12),
            TextFormField(
              controller: _ingredients,
              maxLines: 6,
              decoration: _dec('Bahan (satu per baris)',
                  hint: '2 siung bawang putih\n1/2 sdt garam'),
              validator: (v) =>
                  _lines(v ?? '').isEmpty ? 'Isi minimal satu bahan' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _steps,
              maxLines: 6,
              decoration: _dec('Langkah (satu per baris)'),
              validator: (v) =>
                  _lines(v ?? '').isEmpty ? 'Isi minimal satu langkah' : null,
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.daun,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Simpan resep'),
            ),
          ],
        ),
      ),
    );
  }
}
