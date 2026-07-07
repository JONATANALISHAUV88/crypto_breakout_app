import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  static Future<void> initialize() async {
    // בקשת הרשאות (קריטי ל-iOS)
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('✅ User granted push notification permission');
    }

    // הדפסת הטוקן (שימושי לשליחת הודעות טסט מה-Firebase Console)
    String? token = await _messaging.getToken();
    debugPrint('📱 FCM Token: $token');

    // האזנה להודעות כשהאפליקציה פתוחה (Foreground)
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('🔔 Got a message whilst in the foreground!');
      if (message.notification != null) {
        debugPrint('Message also contained a notification: ${message.notification!.title}');
        // TODO: אפשר להוסיף כאן סנאקבר (SnackBar) או פופ-אפ בתוך האפליקציה
      }
    });
  }
}