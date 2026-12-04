import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/launcher_icon');

    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _notificationsPlugin.initialize(initializationSettings);

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Amman'));
  }

  Future<void> requestPermissions() async {
    final androidImplementation =
        _notificationsPlugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'petcare_channel_instant',
      'إشعارات فورية',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true,
      sound: RawResourceAndroidNotificationSound('cat_meow'),
    );

    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await _notificationsPlugin.show(id, title, body, platformDetails);
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'petcare_scheduled_channel_sound_v1',
      'إشعارات مجدولة بصوت',
      channelDescription: 'إشعارات مجدولة للمهام مع صوت',
      importance: Importance.max,
      priority: Priority.high,
      playSound: true, // <--- فعلنا الصوت
      sound: RawResourceAndroidNotificationSound('cat_meow'),
    );

    const NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    final utcTime = scheduledDate.toUtc();
    var scheduleTime = tz.TZDateTime.from(utcTime, tz.local);
    final now = tz.TZDateTime.now(tz.local);

    if (scheduleTime.isBefore(now)) {
      scheduleTime = now.add(const Duration(seconds: 5));
    }

    try {
      await _notificationsPlugin.zonedSchedule(
        id,
        title,
        body,
        scheduleTime,
        platformDetails,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      print("DEBUG: SCHEDULED SUCCESS WITH SOUND!");
    } catch (e) {
      print("DEBUG ERROR: $e");
    }
  }
}
