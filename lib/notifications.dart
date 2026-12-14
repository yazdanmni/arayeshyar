import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'data/models.dart';
import 'jalali_utils.dart';

class Notifier {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static const _channelId = 'appointments';
  static const _channelName = 'یادآوری نوبت‌ها';
  static const _channelDesc = 'اعلان یادآوری نوبت مشتریان سالن';

  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Tehran'));
    } catch (_) {
      // keep default location if tz data is unavailable
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
      defaultPresentAlert: true,
      defaultPresentSound: true,
    );

    try {
      await _plugin.initialize(
        settings: const InitializationSettings(android: android, iOS: ios),
      );
      _ready = true;
    } catch (e) {
      debugPrint('notifier init failed: $e');
    }
  }

  static Future<bool> requestPermissions() async {
    await init();
    var granted = true;
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (android != null) {
        final n = await android.requestNotificationsPermission();
        granted = n ?? true;
        try {
          await android.requestExactAlarmsPermission();
        } catch (_) {}
      }
      final ios = _plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();
      if (ios != null) {
        final ok = await ios.requestPermissions(alert: true, badge: true, sound: true);
        granted = ok ?? true;
      }
    } catch (e) {
      debugPrint('permission request failed: $e');
    }
    return granted;
  }

  static int idFor(String apptId) => apptId.hashCode & 0x7fffffff;

  static NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
          enableVibration: true,
          color: Color(0xFF9E9EFF),
          category: AndroidNotificationCategory.reminder,
          visibility: NotificationVisibility.public,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBadge: true,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      );

  static Future<void> scheduleFor(Appt a) async {
    await init();
    await cancelFor(a.id);
    if (!a.reminder || !a.status.isActive) return;

    final when = a.dateTime.subtract(Duration(minutes: a.reminderMin));
    if (when.isBefore(DateTime.now())) return;

    final body =
        '${clock(a.start)} — ${a.serviceName} • ${durLabel(a.duration)}';
    try {
      await _plugin.zonedSchedule(
        id: idFor(a.id),
        title: 'یادآوری نوبت ${a.customerName}',
        body: body,
        scheduledDate: tz.TZDateTime.from(when, tz.local),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: a.id,
      );
    } catch (_) {
      // fallback: inexact scheduling (no exact-alarm permission)
      try {
        await _plugin.zonedSchedule(
          id: idFor(a.id),
          title: 'یادآوری نوبت ${a.customerName}',
          body: body,
          scheduledDate: tz.TZDateTime.from(when, tz.local),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: a.id,
        );
      } catch (e) {
        debugPrint('schedule failed: $e');
      }
    }
  }

  static Future<void> cancelFor(String apptId) async {
    await init();
    try {
      await _plugin.cancel(id: idFor(apptId));
    } catch (_) {}
  }

  static Future<void> resync(List<Appt> appts) async {
    await init();
    try {
      await _plugin.cancelAll();
    } catch (_) {}
    for (final a in appts) {
      await scheduleFor(a);
    }
  }

  static Future<int> pendingCount() async {
    await init();
    try {
      final p = await _plugin.pendingNotificationRequests();
      return p.length;
    } catch (_) {
      return 0;
    }
  }

  static Future<void> showTest() async {
    await init();
    try {
      await _plugin.show(
        id: 999999,
        title: 'آریاشیار',
        body: 'اعلان‌ها فعال است؛ یادآوری نوبت‌ها به موقع ارسال می‌شود.',
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('show failed: $e');
    }
  }
}
