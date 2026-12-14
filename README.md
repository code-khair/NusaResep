# NusaResep 🍳

Aplikasi resep masakan Nusantara berbasis **Flutter**. Dibuat untuk mata kuliah **Mobile Programming Practicum** (UTS dan UAS), Teknik Informatika UIN Maulana Malik Ibrahim Malang.

- **Nama:** Nor Khairina
- **NIM:** 240605110030
- **Kelas:** Mobile Programming Practicum (F)
- **Dosen:** Khadijah Fahmi Hayati Holle, M. Kom

Repositori: https://github.com/code-khair/NusaResep

Presentasi UTS: https://youtu.be/o2i1r_5fSYQ?si=93iq8JEUoPjGVUAG 

## Tentang Aplikasi

NusaResep menyajikan kumpulan resep masakan tradisional dari berbagai daerah di Indonesia. Pengguna dapat menelusuri resep, memasak dengan bantuan timer dan daftar belanja, menambah resep sendiri, serta membaca berita kuliner terbaru.

## Fitur

### Fitur UTS
- Menelusuri resep berdasarkan 5 kategori (Hidangan Utama, Sup & Soto, Bakar & Sate, Jajanan, Minuman).
- Mencari resep berdasarkan nama, daerah, atau bahan.
- Detail resep: waktu, porsi, tingkat kesulitan, rating, bahan (dapat dicentang), dan langkah memasak.
- Menyimpan resep ke daftar favorit.
- Tampilan responsif untuk ponsel dan layar lebar.

### Tambahan UAS
- **Penyimpanan permanen:** favorit, daftar belanja, pengaturan, dan resep buatan sendiri tidak hilang saat aplikasi ditutup (`shared_preferences`).
- **Tambah dan hapus resep sendiri**, dengan foto dari galeri atau kamera dan dialog konfirmasi hapus.
- **Pengatur porsi:** jumlah bahan dihitung ulang otomatis.
- **Daftar belanja** yang diisi dari bahan pada halaman detail.
- **Timer memasak** dengan notifikasi saat waktu habis (tetap berbunyi walau aplikasi ditutup).
- **Pengingat memasak harian** pada jam pilihan pengguna.
- **Deteksi lokasi (GPS)** yang menampilkan resep khas daerah terdekat.
- **Berita kuliner** dari API Google News RSS, dengan pilihan topik dan cache saat offline.
- **Foto makanan** dari API Wikipedia, dengan emoji sebagai cadangan.

## Daftar Halaman

| Halaman | Berkas | Fungsi |
|---|---|---|
| Beranda | `lib/screens/home_screen.dart` | Kategori, resep populer, resep daerah, berita, dan resep terbaru |
| Daftar Resep | `lib/screens/recipe_list_screen.dart` | Semua resep dengan pencarian dan filter kategori |
| Detail Resep | `lib/screens/recipe_detail_screen.dart` | Bahan, langkah, pengatur porsi, ke belanja, timer, favorit |
| Favorit | `lib/screens/favorite_screen.dart` | Resep yang ditandai hati |
| Berita Kuliner (UAS) | `lib/screens/news_screen.dart` | Berita dari API, ganti topik, buka di browser |
| Dapur Saya (UAS) | `lib/screens/settings_screen.dart` | Lokasi, pengingat harian, alat dapur, resep buatanku |
| Tambah Resep (UAS) | `lib/screens/add_recipe_screen.dart` | Formulir resep baru dengan foto |
| Daftar Belanja (UAS) | `lib/screens/shopping_list_screen.dart` | Bahan yang akan dibeli |
| Timer Memasak (UAS) | `lib/screens/cook_timer_screen.dart` | Hitung mundur dan notifikasi |

Navigasi bawah memiliki 5 tab: Beranda, Resep, Favorit, Berita, dan Dapur.

## API dan Sumber Data

| Sumber | Kegunaan | Format |
|---|---|---|
| Google News RSS (`news.google.com/rss`) | Berita kuliner | XML |
| Wikipedia MediaWiki API (`id.wikipedia.org/w/api.php`) | Foto makanan | JSON |
| `assets/data/recipes.json` | 5 kategori dan 12 resep bawaan | JSON |
| `shared_preferences` | Data pengguna dan cache | Penyimpanan lokal |

Kedua API tidak memerlukan API key. Foto dari Wikipedia umumnya berlisensi terbuka (Creative Commons) dengan sumber Wikimedia Commons.

## Struktur Proyek

```
NusaResep/
├── assets/
│   ├── data/recipes.json
│   └── images/                  # foto bawaan opsional: recipe_<id>.jpg
├── lib/
│   ├── main.dart
│   ├── data/                    # recipe_repository, favorite_store, shopping_store,
│   │                            # news_repository, image_service
│   ├── models/                  # recipe, news_item
│   ├── services/                # notification_service, location_service, settings_store
│   ├── screens/                 # 9 halaman (lihat tabel di atas)
│   ├── utils/                   # ingredient_scaler
│   ├── theme/app_theme.dart
│   └── widgets/                 # recipe_card, popular_card, category_tile, recipe_image,
│                                # favorite_button, news_tile, confirm_delete
├── test/widget_test.dart
└── pubspec.yaml
```

## Teknologi

Flutter dan Dart, Material 3, dan paket: `google_fonts`, `shared_preferences`, `http`, `xml`, `url_launcher`, `geolocator`, `flutter_local_notifications`, `timezone`, `image_picker`, `path_provider`.

## Cara Menjalankan

```bash
git clone https://github.com/code-khair/NusaResep.git
cd NusaResep
flutter pub get
flutter run
```

Membuat APK release:

```bash
flutter build apk --release
```

Hasilnya ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Catatan

- Platform utama adalah Android. Fitur lokasi, notifikasi, dan kamera diuji di Android.
- Berita dan foto makanan membutuhkan koneksi internet. Tanpa internet, berita tersimpan terakhir dan emoji ditampilkan sebagai cadangan.
- Untuk menguji lokasi di emulator, atur lokasi lewat Extended controls, bagian Location.
- Pengujian notifikasi sebaiknya dilakukan di HP asli. Di beberapa merek (misalnya Oppo), izin notifikasi dan aktivitas latar belakang perlu diaktifkan.
