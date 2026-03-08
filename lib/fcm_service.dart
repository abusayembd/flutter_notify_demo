import 'dart:convert';
import 'dart:io';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'details_page.dart';
import 'main.dart';
import 'notification_service.dart';

class FcmService {
  FcmService._();
  static final FcmService instance = FcmService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> init() async {
    // 1. Request permission
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    debugPrint('FCM Permission status: ${settings.authorizationStatus}');

    // // application one: 2. Handle foreground messages ONLY
    // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
    //   debugPrint('Got a message whilst in the foreground!');
    //
    //   if (message.notification != null) {
    //     LocalNotifService.instance.showNow(
    //       title: message.notification!.title ?? 'New Message',
    //       body: message.notification!.body ?? '',
    //     );
    //   }
    // });
    //Application two: Foreground Routing.
    // Right now, if the app is open and you get a Firebase message,
    // your LocalNotifService pops up a banner. But if you tap that banner,
    // nothing happens. This is because flutter_local_notifications handles
    // that banner, not Firebase directly.
    // We need to pass the Firebase data payload into the local notification,
    // and then tell the local notification what to do when tapped.
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');

      if (message.notification != null) {
        LocalNotifService.instance.showNow(
          title: message.notification!.title ?? 'New Message',
          body: message.notification!.body ?? '',
          // 🌟 Convert the Map to a JSON string and pass it
          payload: jsonEncode(message.data),
        );
      }
    });
  }

  Future<String?> getToken() async {
    try {
      String? token = await _messaging.getToken();
      debugPrint("FCM Token: $token");
      return token;
    } catch (e) {
      debugPrint("Error getting FCM token: $e");
      return null;
    }
  }
  Future<String?> getDeviceId() async {
    final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        debugPrint("Device ID (Android): ${androidInfo.id}");
        return androidInfo.id;
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        debugPrint("Device ID (iOS): ${iosInfo.identifierForVendor}");
        return iosInfo.identifierForVendor;
      }
    } catch (e) {
      debugPrint("Error getting device ID: $e");
    }
    return null;
  }
  // 🌟 NEW METHOD: Setup what happens when a notification is tapped
  Future<void> setupInteractMessage() async {
    // SCENARIO 1: App is completely terminated, and user taps the notification
    RemoteMessage? initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessage(initialMessage);
    }

    // SCENARIO 2: App is in the background (sleeping), and user taps the notification
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessage);
  }

  // Helper method to read the data and route the user
  void _handleMessage(RemoteMessage message) {
    debugPrint("Notification Tapped! Data payload: ${message.data}");
    // Check if the backend sent a specific 'screen' key in the data payload
    if (message.data['screen'] == 'details') {
      // Navigate using the Global Key
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (context) => DetailsPage(
            // Pass any extra ID the backend sent (like leave_id)
            payloadData: message.data['leave_id'] ?? 'No ID provided',
          ),
        ),
      );
    }
    //How to Test the Tap Navigation in Firebase Console
    //Go to the Firebase Console -> Messaging -> New Campaign.
    //
    // Fill out the Title and Text like before.
    //
    // The Magic Step: Scroll down to Step 5 (Additional options).
    //
    // Look for Custom data. Add these key/value pairs:
    //
    // Key: screen | Value: details
    //
    // Key: leave_id | Value: 12345
    //
    // Click Send test message and paste your FCM token.
  }
}