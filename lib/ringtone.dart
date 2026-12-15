import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One sound exposed by the device (alarm, notification or ringtone).
class RingtoneOption {
  const RingtoneOption({
    required this.title,
    required this.uri,
    required this.type,
    this.isDefault = false,
  });

  final String title;
  final String uri;

  /// alarm | notification | ringtone
  final String type;
  final bool isDefault;

  factory RingtoneOption.fromMap(Map<Object?, Object?> m) => RingtoneOption(
        title: (m['title'] as String?)?.trim().isNotEmpty == true
            ? (m['title'] as String).trim()
            : 'بدون نام',
        uri: (m['uri'] as String?) ?? '',
        type: (m['type'] as String?) ?? 'alarm',
        isDefault: (m['isDefault'] as bool?) ?? false,
      );

  String get typeLabel => switch (type) {
        'alarm' => 'آلارم',
        'notification' => 'اعلان',
        'ringtone' => 'زنگ تماس',
        _ => 'صدا',
      };
}

/// Bridge to the device's own ringtones (Android). On iOS the system only
/// allows the default notification sound, so [supported] is false there.
class DeviceRingtones {
  DeviceRingtones._();

  static const MethodChannel _ch = MethodChannel('arayeshyar/ringtone');

  static bool get supported => !kIsWeb && Platform.isAndroid;

  static Future<List<RingtoneOption>> list() async {
    if (!supported) return const [];
    try {
      final res = await _ch.invokeMethod<List<Object?>>('list');
      return (res ?? const <Object?>[])
          .whereType<Map>()
          .map(RingtoneOption.fromMap)
          .where((e) => e.uri.isNotEmpty)
          .toList();
    } catch (e) {
      debugPrint('ringtone list failed: $e');
      return const [];
    }
  }

  static Future<String?> defaultAlarm() async {
    if (!supported) return null;
    try {
      return await _ch.invokeMethod<String>('defaultAlarm');
    } catch (_) {
      return null;
    }
  }

  /// Plays a short preview of the given sound on the alarm audio stream.
  static Future<void> preview(String uri, {int seconds = 4}) async {
    if (!supported || uri.isEmpty) return;
    try {
      await _ch.invokeMethod('play', {'uri': uri, 'seconds': seconds});
    } catch (e) {
      debugPrint('ringtone preview failed: $e');
    }
  }

  static Future<void> stop() async {
    if (!supported) return;
    try {
      await _ch.invokeMethod('stop');
    } catch (_) {}
  }
}
