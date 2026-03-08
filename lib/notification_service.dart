import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import 'details_page.dart';
import 'main.dart';

class LocalNotifService {
  LocalNotifService._();
  static final LocalNotifService instance = LocalNotifService._();

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'default_channel',
    'Default Notifications',
    description: 'General notifications',
    importance: Importance.high,
  );

  Future<void> init() async {
    // Note: Make sure you have an icon named ic_launcher in your android/app/src/main/res/mipmap folders
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    // await _plugin.initialize(settings: initSettings);
    await _plugin.initialize(
      settings:  initSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if (response.payload != null) {
          debugPrint('Local Notification Tapped! Payload: ${response.payload}');

          try {
            // 1. Decode the string back into a Map
            final data = jsonDecode(response.payload!);

            // 2. Check the screen routing logic
            if (data['screen'] == 'details') {
              // 3. Navigate using your Global Key!
              navigatorKey.currentState?.push(
                MaterialPageRoute(
                  builder: (context) => DetailsPage(
                    payloadData: data['leave_id'] ?? 'No ID provided',
                  ),
                ),
              );
            }
          } catch (e) {
            debugPrint('Error parsing notification payload: $e');
          }
        }
      },
    );

    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();

    await android?.createNotificationChannel(_channel);

    // Android 13+ permission prompt
    await android?.requestNotificationsPermission();

    // Android 14+ exact alarms permission (only needed if using exact schedule)
    await android?.requestExactAlarmsPermission();
  }

  int _id() => DateTime.now().millisecondsSinceEpoch.remainder(100000);

  NotificationDetails get _details => const NotificationDetails(
    android: AndroidNotificationDetails(
      'default_channel',
      'Default Notifications',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> showNow({required String title, required String body,String? payload,}) async {
    await _plugin.show(
      id: _id(),
      title: title,
      body: body,
      notificationDetails: _details,
      payload: payload,
    );
  }

  /// Schedule after N seconds using timezone-safe scheduling
  Future<void> scheduleAfter({
    required int seconds,
    required String title,
    required String body,
  }) async {
    final scheduledDate =
    tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));

    await _plugin.zonedSchedule(
      id: _id(),
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: _details,
      // ❌ uiLocalNotificationDateInterpretation has been removed by the package authors
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  /// Schedule daily at a fixed time (e.g. 9:00)
  Future<void> scheduleDaily({
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);

    if (next.isBefore(now)) {
      next = next.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: 2001,
      title: title,
      body: body,
      scheduledDate: next,
      notificationDetails: _details,
      matchDateTimeComponents: DateTimeComponents.time, // daily
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelAll() => _plugin.cancelAll();
}