import 'dart:typed_data';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'models.dart';

/// Rings when a timer ends. Android itself does the ringing, so it works with
/// the phone locked or another app open.
abstract class Alarm {
  Future<void> init();
  Future<bool> isAllowed();
  Future<void> askPermission();
  Future<void> openSettings();

  /// [ringSeconds] is null when the alarm rings until it is stopped.
  Future<void> schedule(RunningTimer timer, {required int? ringSeconds});

  /// Cancels an alarm that is still to come, or silences one that is ringing.
  Future<void> cancel(int id);

  /// Forgets the old sound length, so Android's settings list only one alarm.
  Future<void> forgetSound(int? ringSeconds);
}

class AndroidAlarm implements Alarm {
  final _plugin = FlutterLocalNotificationsPlugin();

  AndroidFlutterLocalNotificationsPlugin get _android =>
      _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()!;

  @override
  Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(android: AndroidInitializationSettings('ic_timer')),
    );
  }

  @override
  Future<bool> isAllowed() async => await _android.areNotificationsEnabled() ?? false;

  @override
  Future<void> askPermission() => _android.requestNotificationsPermission();

  @override
  Future<void> openSettings() => _android.openAppNotificationSettings();

  // Android ties the sound to a channel for good, so each length has its own.
  String _channel(int? ringSeconds) => 'alarm_${ringSeconds ?? 'until_stopped'}';

  @override
  Future<void> schedule(RunningTimer timer, {required int? ringSeconds}) {
    final seconds = ringSeconds ?? 10;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channel(ringSeconds),
        'Timer alarm',
        channelDescription: 'Rings when a timer ends',
        importance: Importance.max,
        priority: Priority.max,
        category: AndroidNotificationCategory.alarm,
        audioAttributesUsage: AudioAttributesUsage.alarm,
        visibility: NotificationVisibility.public,
        sound: RawResourceAndroidNotificationSound('alarm_$seconds'),
        vibrationPattern: Int64List.fromList([
          0,
          for (var i = 0; i < seconds; i++) ...[200, 100, 200, 100, 200, 200],
        ]),
        fullScreenIntent: true,
        // 4 is Android's FLAG_INSISTENT: repeat the sound until it is stopped.
        additionalFlags: ringSeconds == null ? Int32List.fromList([4]) : null,
      ),
    );
    final title = '${timer.name}: time’s up';
    // An undone cancel can bring back a timer that has ended in the meantime.
    if (timer.isUp(DateTime.now())) {
      return _plugin.show(id: timer.id, title: title, notificationDetails: details);
    }
    return _plugin.zonedSchedule(
      id: timer.id,
      title: title,
      scheduledDate: tz.TZDateTime.from(timer.endAt, tz.UTC),
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.alarmClock,
    );
  }

  @override
  Future<void> cancel(int id) => _plugin.cancel(id: id);

  @override
  Future<void> forgetSound(int? ringSeconds) => _android.deleteNotificationChannel(channelId: _channel(ringSeconds));
}
