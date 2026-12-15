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

  /// URI of the device ringtone chosen by the user ('' = default alarm sound).
  static String soundUri = '';

  /// Stable short hash used to give each sound its own Android channel, since
  /// Android fixes a channel's sound at creation time.
  static String _hash(String s) {
    var h = 0x811c9dc5;
    for (final c in s.codeUnits) {
      h ^= c;
      h = (h * 0x01000193) & 0xffffffff;
    }
    return h.toRadixString(16);
  }

  static String _channelFor(String uri) =>
      uri.isEmpty ? _channelId : 'appointments_${_hash(uri)}';

  static String get channelId => _channelFor(soundUri);

  /// Applies a new ringtone and removes the previous custom channel so the
  /// Android notification settings don't fill up with stale entries.
  static Future<void> setSound(String uri) async {
    final prev = soundUri;
    if (prev == uri) return;
    soundUri = uri;
    if (prev.isNotEmpty) {
      try {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await android?.deleteNotificationChannel(channelId: _channelFor(prev));
      } catch (_) {}
    }
  }

  static Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Tehran'));
    } catch (_) {
      // keep default location if tz data is unavailable
    }

    const android = AndroidInitializationSettings('@drawable/ic_stat_logo');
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

  static NotificationDetails get _details {
    final uri = soundUri;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        _channelFor(uri),
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.max,
        priority: Priority.max,
        playSound: true,
        // The device's own ringtone, played on the alarm audio stream.
        sound: uri.isEmpty ? null : UriAndroidNotificationSound(uri),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
        color: const Color(0xFF9E9EFF),
        category: AndroidNotificationCategory.alarm,
        visibility: NotificationVisibility.public,
      ),
      iOS: const DarwinNotificationDetails(
        presentAlert: true,
        presentSound: true,
        presentBadge: true,
        interruptionLevel: InterruptionLevel.timeSensitive,
      ),
    );
  }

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
        title: 'آرایش یار',
        body: 'اعلان‌ها فعال است؛ یادآوری نوبت‌ها به موقع ارسال می‌شود.',
        notificationDetails: _details,
      );
    } catch (e) {
      debugPrint('show failed: $e');
    }
  }
}
