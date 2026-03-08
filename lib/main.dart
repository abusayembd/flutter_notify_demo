import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

import 'fcm_service.dart';
import 'firebase_options.dart';
import 'notification_page.dart';
import 'notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // If you're going to use Firebase services in the background, you must call initializeApp again here!
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint("Handling a background message: ${message.messageId}");
}
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // ✅ Register the background handler right after Firebase init
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await _initTimeZones();
  await LocalNotifService.instance.init();
  await FcmService.instance.init(); // This now only handles permissions & foreground
// 🌟 Initialize the tap listener
  await FcmService.instance.setupInteractMessage();
  runApp(const NotifyDemo());
}

Future<void> _initTimeZones() async {
  tz_data.initializeTimeZones();
  final String tzName = (await FlutterTimezone.getLocalTimezone()).identifier;
  tz.setLocalLocation(tz.getLocation(tzName));
}

class NotifyDemo extends StatelessWidget {
  const NotifyDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
      navigatorKey: navigatorKey,
      home: NotificationPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

