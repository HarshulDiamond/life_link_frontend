import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:life_link/core/services/storage_service.dart';
import 'package:life_link/features/home/presentation/data/modal/update_fcm_token.dart';

import '../di/service_locator.dart';
import 'database_service/api_retrofit.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling a background message: ${message.messageId}");
  debugPrint('Message data: ${message.data}');
  debugPrint('Message notification: ${message.notification?.title}');
}

class FirebaseApi {
  final _firebaseMessaging = FirebaseMessaging.instance;
  final _localNotifications = FlutterLocalNotificationsPlugin();

  Future<void> initNotifications() async {
    // 🔹 Request user permission
    await _firebaseMessaging.requestPermission();

    // 🔹 Get token
    final fcmToken = await _firebaseMessaging.getToken();
    if (kDebugMode) {
      print('FCM Token: $fcmToken');
    }
    if(fcmToken!=null &&getIt<StorageService>().getToken()!=null ) {
      getIt<ApiClient>().updateFcmToken(UpdateFcmTokenRequest(
          fcmToken: fcmToken!,
          platform: "ANDROID",
          userId: getIt<StorageService>().getToken()!));
    }
    // 🔹 Initialize local notifications
    await _initLocalNotifications();

    // 🔹 Initialize FCM listeners
    initPushNotifications();
  }

  Future<void> _initLocalNotifications() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);

    await _localNotifications.initialize(initSettings);
  }

  void handleMessage(RemoteMessage? message) async {
    if (message == null) return;

    final notification = message.notification;
    final android = message.notification?.android;

    if (notification != null && android != null) {
      // 🔹 Show a local notification while app is in foreground
      _localNotifications.show(
        notification.hashCode,
        notification.title,
        notification.body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'high_importance_channel', // Channel ID
            'High Importance Notifications', // Channel name
            importance: Importance.max,
            priority: Priority.high,
          ),
        ),
      );
    }

    // Debug log
    debugPrint('Foreground Message: ${notification?.title}');
  }

  Future<void> initPushNotifications() async {
    // When app is opened from terminated state
    FirebaseMessaging.instance.getInitialMessage().then(handleMessage);

    // When app is in foreground
    FirebaseMessaging.onMessage.listen(handleMessage);

    // When app is in background
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  }
}
