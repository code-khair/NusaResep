import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Pembungkus flutter_local_notifications untuk dua kebutuhan:
/// 1) timer memasak (notifikasi saat waktu habis, tetap bunyi walau app ditutup)
/// 2) pengingat memasak harian pada jam pilihan pengguna.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _timerId = 1001;
  static const _dailyId = 2001;

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    // Zona waktu tetap WIB (Malang). Cukup untuk lingkup tugas ini.
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));

    // Buat channel secara eksplisit (suara + getar) agar tidak dibuat diam-diam.
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    // Timer: dibunyikan sebagai alarm (nada & volume alarm, lebih panjang).
    await impl?.createNotificationChannel(const AndroidNotificationChannel(
      'cook_timer_v4',
      'Timer memasak',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
      audioAttributesUsage: AudioAttributesUsage.alarm,
    ));
    await impl?.createNotificationChannel(const AndroidNotificationChannel(
      'daily_reminder_v3',
      'Pengingat memasak harian',
      importance: Importance.max,
      playSound: true,
      enableVibration: true,
    ));
  }

  /// Meminta izin notifikasi (Android 13+). Mengembalikan true bila diizinkan.
  Future<bool> requestPermission() async {
    final impl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await impl?.requestNotificationsPermission();
    return granted ?? true;
  }

  NotificationDetails _details(String channelId, String channelName,
      {bool insistent = false}) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        enableVibration: true,
        category: AndroidNotificationCategory.reminder,
        audioAttributesUsage:
            insistent ? AudioAttributesUsage.alarm : AudioAttributesUsage.notification,
        // FLAG_INSISTENT (4): nada diulang sampai notifikasi disentuh.
        additionalFlags: insistent ? Int32List.fromList(<int>[4]) : null,
        // Berhenti otomatis setelah 30 detik agar tidak berbunyi terus.
        timeoutAfter: insistent ? 30000 : null,
        autoCancel: true,
      ),
    );
  }

  /// Menjadwalkan notifikasi "masakan siap" setelah [duration].
  Future<void> scheduleCookTimer(String recipeName, Duration duration) async {
    await _plugin.zonedSchedule(
      _timerId,
      'Timer selesai ⏰',
      '$recipeName sudah waktunya diangkat!',
      tz.TZDateTime.now(tz.local).add(duration),
      _details('cook_timer_v4', 'Timer memasak', insistent: true),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelCookTimer() => _plugin.cancel(_timerId);

  /// Pengingat harian berulang pada jam [hour]:[minute].
  Future<void> scheduleDailyReminder(int hour, int minute) async {
    final now = tz.TZDateTime.now(tz.local);
    var first =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (first.isBefore(now)) first = first.add(const Duration(days: 1));

    await _plugin.zonedSchedule(
      _dailyId,
      'Waktunya masak! 🍳',
      'Yuk cek resep Nusantara hari ini di NusaResep.',
      first,
      _details('daily_reminder_v3', 'Pengingat memasak harian'),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> cancelDailyReminder() => _plugin.cancel(_dailyId);
}
