import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

class _Place {
  final String city;
  final String province;
  final double lat;
  final double lng;
  final List<String> regions; // nilai `region` pada recipes.json
  const _Place(this.city, this.province, this.lat, this.lng, this.regions);
}

/// Mendeteksi lokasi pengguna (GPS) lalu mencocokkannya dengan kota terdekat
/// untuk menentukan daerah resep (Jawa, Jawa Timur, Madura, Betawi, dst).
/// Tanpa plugin geocoding: pencocokan dilakukan di Dart dengan jarak koordinat.
class LocationService extends ChangeNotifier {
  LocationService._();
  static final LocationService instance = LocationService._();

  static const _places = <_Place>[
    _Place('Malang', 'Jawa Timur', -7.98, 112.63, ['Jawa Timur', 'Madura', 'Jawa']),
    _Place('Surabaya', 'Jawa Timur', -7.25, 112.75, ['Jawa Timur', 'Madura', 'Jawa']),
    _Place('Banyuwangi', 'Jawa Timur', -8.22, 114.37, ['Jawa Timur', 'Madura', 'Jawa']),
    _Place('Pamekasan', 'Jawa Timur', -7.16, 113.48, ['Madura', 'Jawa Timur', 'Jawa']),
    _Place('Semarang', 'Jawa Tengah', -6.97, 110.42, ['Jawa']),
    _Place('Yogyakarta', 'DI Yogyakarta', -7.80, 110.36, ['Jawa']),
    _Place('Jakarta', 'DKI Jakarta', -6.21, 106.85, ['Jakarta', 'Betawi']),
    _Place('Bandung', 'Jawa Barat', -6.91, 107.61, ['Sunda']),
    _Place('Serang', 'Banten', -6.12, 106.15, ['Sunda']),
    _Place('Padang', 'Sumatera Barat', -0.95, 100.35, ['Minangkabau']),
    _Place('Mataram', 'Nusa Tenggara Barat', -8.58, 116.12, ['Lombok']),
  ];

  /// Batas jarak (km) agar lokasi dianggap berada di sekitar suatu kota.
  static const _maxKm = 150.0;

  bool loading = false;
  String? placeLabel; // mis. "Malang, Jawa Timur"
  List<String> regionKeywords = [];
  String? error;

  bool get hasLocation => placeLabel != null;

  Future<void> detect() async {
    loading = true;
    error = null;
    notifyListeners();

    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw 'GPS belum aktif. Nyalakan layanan lokasi lalu coba lagi.';
      }
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        throw 'Izin lokasi ditolak. Aktifkan lewat pengaturan aplikasi.';
      }

      // Pakai lokasi terakhir yang diketahui bila ada (instan), kalau tidak
      // minta lokasi baru dengan batas waktu 15 detik agar tidak menggantung.
      Position? pos = await Geolocator.getLastKnownPosition();
      pos ??= await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      _apply(pos.latitude, pos.longitude);
    } on TimeoutException {
      error = 'Lokasi belum didapat. Coba lagi di tempat terbuka, atau atur '
          'lokasi emulator di Extended controls.';
      placeLabel = null;
      regionKeywords = [];
    } catch (e) {
      error = e.toString();
      placeLabel = null;
      regionKeywords = [];
    }

    loading = false;
    notifyListeners();
  }

  void _apply(double lat, double lng) {
    _Place? nearest;
    var best = double.infinity;
    for (final p in _places) {
      final km = Geolocator.distanceBetween(lat, lng, p.lat, p.lng) / 1000;
      if (km < best) {
        best = km;
        nearest = p;
      }
    }

    if (nearest != null && best <= _maxKm) {
      placeLabel = '${nearest.city}, ${nearest.province}';
      regionKeywords = nearest.regions;
    } else {
      // Di luar daftar kota: tampilkan resep nasional.
      placeLabel = 'Lokasi terdeteksi';
      regionKeywords = ['Nasional'];
    }
  }
}
