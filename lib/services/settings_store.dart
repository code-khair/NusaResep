import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'notification_service.dart';

/// Pengaturan pengingat memasak harian (disimpan permanen).
class SettingsStore extends ChangeNotifier {
  SettingsStore._();
  static final SettingsStore instance = SettingsStore._();

  bool reminderEnabled = false;
  int reminderHour = 17;
  int reminderMinute = 0;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    reminderEnabled = p.getBool('reminder_on') ?? false;
    reminderHour = p.getInt('reminder_h') ?? 17;
    reminderMinute = p.getInt('reminder_m') ?? 0;
    if (reminderEnabled) {
      await NotificationService.instance
          .scheduleDailyReminder(reminderHour, reminderMinute);
    }
  }

  Future<void> _save() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('reminder_on', reminderEnabled);
    await p.setInt('reminder_h', reminderHour);
    await p.setInt('reminder_m', reminderMinute);
  }

  Future<void> setReminder(bool on) async {
    final ns = NotificationService.instance;
    if (on) {
      final ok = await ns.requestPermission();
      if (!ok) return;
      await ns.scheduleDailyReminder(reminderHour, reminderMinute);
    } else {
      await ns.cancelDailyReminder();
    }
    reminderEnabled = on;
    notifyListeners();
    await _save();
  }

  Future<void> setTime(int h, int m) async {
    reminderHour = h;
    reminderMinute = m;
    if (reminderEnabled) {
      await NotificationService.instance.scheduleDailyReminder(h, m);
    }
    notifyListeners();
    await _save();
  }
}
