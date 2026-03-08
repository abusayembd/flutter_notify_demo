import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'fcm_service.dart';
import 'notification_service.dart';

class NotificationPage extends StatelessWidget {
  const NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Local Notifications Demo ')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () async {
                await LocalNotifService.instance.showNow(
                  title: 'Hello',
                  body: 'This is an instant notification',
                );
              },
              child: const Text('Show Now'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {

                await LocalNotifService.instance.scheduleAfter(
                  seconds: 10,
                  title: 'Scheduled',
                  body: 'This should appear after 10 seconds',
                );
                debugPrint("Scheduled After 10s");
              },
              child: const Text('Schedule After 10s'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                await LocalNotifService.instance.scheduleDaily(
                  hour: 15,
                  minute: 12,
                  title: 'Daily Reminder',
                  body: 'Good morning! This repeats daily at 3:12 ',
                );
                debugPrint("Schedule Daily 3:11 PM");
              },
              child: const Text('Schedule Daily 3:11 PM'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () async {
                debugPrint("Cancel All tapped");
                await LocalNotifService.instance.cancelAll();

              },
              child: const Text('Cancel All'),
            ),// --- NEW UI SECTION FOR FIREBASE ---
            const SizedBox(height: 32),
            const Divider(thickness: 2),
            const SizedBox(height: 16),
            const Text(
                'Remote Push Notifications',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
            ),
            const SizedBox(height: 12),

            // 🌟 HERE IS THE NEW BUTTON 🌟
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.shade100),
              onPressed: () async {
                // 1. Fetch the token from your new service
                String? token = await FcmService.instance.getToken();

                if (token != null && context.mounted) {
                  // 2. Automatically copy it to the phone's clipboard
                  await Clipboard.setData(ClipboardData(text: token));

                  // 3. Show a little popup at the bottom of the screen confirming it worked
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('FCM Token copied to clipboard!'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              },
              child: const Text('Get & Copy FCM Token'),
            ),
            const SizedBox(height: 12), // Add a little spacing

            // 🌟 NEW BUTTON FOR DEVICE ID 🌟
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.shade100),
              onPressed: () async {
                String? deviceId = await FcmService.instance.getDeviceId();

                if (deviceId != null) {
                  await Clipboard.setData(ClipboardData(text: deviceId));
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Device ID copied to clipboard!'),
                      duration: Duration(seconds: 3),
                    ),
                  );
                }
              },
              child: const Text('Get & Copy Device ID'),
            ),

          ],
        ),
      ),
    );
  }
}