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


  /// Initializes notifications, handles token storage, and updates the backend.
  Future<void> initNotifications() async {
    // 🔹 Request user permission for notifications
    await _firebaseMessaging.requestPermission();

    // 🔹 Get the current FCM token
    final fcmToken = await _firebaseMessaging.getToken();
    if (fcmToken == null) {
      // Could not get the token, maybe log this or handle it
      if (kDebugMode) {
        print('Failed to get FCM token.');
      }
      return;
    }

    if (kDebugMode) {
      print('FCM Token: $fcmToken');
    }

    // 🔹 Save the token and update the backend if it's new
    await _saveAndSendToken(fcmToken);

    // 🔹 Set up a listener for any future token refreshes
    _firebaseMessaging.onTokenRefresh.listen((newFcmToken) async {
      if (kDebugMode) {
        print('FCM Token Refreshed: $newFcmToken');
      }
      await _saveAndSendToken(newFcmToken);
    });

    // 🔹 Initialize local notifications and push listeners
    // await _initLocalNotifications(); // Your existing calls
    // initPushNotifications();         // Your existing calls
  }

  /// **[NEW HELPER]** Saves the token locally and updates the backend if needed.
  /// This prevents code duplication for initial setup and token refresh.
  Future<void> _saveAndSendToken(String fcmToken) async {
    final storageService = getIt<StorageService>();

    // Only update the backend if the token is new
    final storedToken = storageService.getFcmToken();
    if (storedToken == fcmToken) {
      if (kDebugMode) {
        print('FCM token is already up-to-date.');
      }
      return; // No need to do anything else
    }

    // Save the new token to local storage
    await storageService.saveFcmToken(fcmToken);

    // If a user is logged in, send the new token to your server
    final userId = storageService.getUserId();
    if (userId != null) {
      try {
        await getIt<ApiClient>().updateFcmToken(UpdateFcmTokenRequest(
          fcmToken: fcmToken,
          platform: "ANDROID", // Or determine dynamically e.g., using Platform.isIOS
          userId: userId,
        ));
        if (kDebugMode) {
          print('FCM token successfully sent to backend.');
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error sending FCM token to backend: $e');
        }
        // You might want to implement a retry mechanism here
      }
    }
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
