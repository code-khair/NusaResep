import 'dart:async';

import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';

/// Halaman baru (UAS): timer memasak dengan notifikasi saat waktu habis.
class CookTimerScreen extends StatefulWidget {
  final Recipe recipe;
  const CookTimerScreen({super.key, required this.recipe});

  @override
  State<CookTimerScreen> createState() => _CookTimerScreenState();
}

class _CookTimerScreenState extends State<CookTimerScreen> {
  late int _minutes = widget.recipe.duration;
  Timer? _ticker;
  Duration _left = Duration.zero;
  bool _running = false;

  String get _label {
    final m = _left.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = _left.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = _left.inHours;
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  Future<void> _start() async {
    final ns = NotificationService.instance;
    await ns.requestPermission();
    final total = Duration(minutes: _minutes);
    await ns.scheduleCookTimer(widget.recipe.name, total);

    setState(() {
      _left = total;
      _running = true;
    });
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_left.inSeconds <= 1) {
        t.cancel();
        setState(() {
          _left = Duration.zero;
          _running = false;
        });
      } else {
        setState(() => _left -= const Duration(seconds: 1));
      }
    });
  }

  Future<void> _stop() async {
    _ticker?.cancel();
    await NotificationService.instance.cancelCookTimer();
    setState(() {
      _running = false;
      _left = Duration.zero;
    });
  }

  @override
  void dispose() {
    // Notifikasi terjadwal tetap berjalan walau halaman ditutup.
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.recipe;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timer memasak',
            style: TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(r.emoji, style: const TextStyle(fontSize: 56)),
              const SizedBox(height: 8),
              Text(r.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 28),
              Text(
                _running ? _label : '$_minutes mnt',
                style: const TextStyle(
                    fontSize: 56,
                    fontWeight: FontWeight.w800,
                    color: AppColors.daun),
              ),
              const SizedBox(height: 16),
              if (!_running)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filledTonal(
                      onPressed: _minutes > 1
                          ? () => setState(() => _minutes -= 5 < _minutes ? 5 : 1)
                          : null,
                      icon: const Icon(Icons.remove_rounded),
                    ),
                    const SizedBox(width: 16),
                    IconButton.filledTonal(
                      onPressed: () => setState(() => _minutes += 5),
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              const SizedBox(height: 24),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _running ? AppColors.cabai : AppColors.daun,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                ),
                onPressed: _running ? _stop : _start,
                icon: Icon(_running ? Icons.stop_rounded : Icons.play_arrow_rounded),
                label: Text(_running ? 'Batalkan' : 'Mulai timer'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Notifikasi akan berbunyi saat waktu habis, walau aplikasi ditutup.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.teksPudar, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
