import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:dio/dio.dart';

// Background message handler
// This needs to be a top-level function outside of any class
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint("Handling a background message: ${message.messageId}");
}

class NotificationService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  String? _currentToken;

  /// Get the current FCM token.
  String? get currentToken => _currentToken;

  Future<void> initNotifications() async {
    debugPrint('--- Starting Notification Initialization ---');

    // 0. Request permission via permission_handler
    var status = await Permission.notification.status;
    if (status.isDenied || status.isLimited) {
      status = await Permission.notification.request();
    }

    // Small delay to ensure the UI is fully ready
    await Future.delayed(const Duration(seconds: 1));

    // 1. Request Permission via Firebase
    await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    // 2. Initialize Local Notifications & Channel
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);

    await _localNotifications.initialize(settings: initializationSettings);

    // Create High Importance Channel for Android
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'high_importance_channel',
      'High Importance Notifications',
      description: 'This channel is used for important notifications.',
      importance: Importance.max,
    );

    final androidImplementation = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(channel);
      await androidImplementation.requestNotificationsPermission();
    }

    // 3. Get the FCM Token
    try {
      _currentToken = await _firebaseMessaging.getToken();
      debugPrint('====================================');
      debugPrint('FCM Token: $_currentToken');
      debugPrint('====================================');
    } catch (e) {
      debugPrint('Error getting FCM token: $e');
    }

    // 4. Listen for token refresh
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      debugPrint('FCM Token refreshed: $newToken');
      _currentToken = newToken;
      // The token will be re-registered on next app launch or can be sent
      // immediately if we have access to the API client here
    });

    // 5. Initialize background message handler
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 6. Handle foreground messages — show a local notification
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('Got a message whilst in the foreground!');
      debugPrint('Message data: ${message.data}');

      final notification = message.notification;
      if (notification != null) {
        _localNotifications.show(
          id: notification.hashCode,
          title: notification.title,
          body: notification.body,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              'high_importance_channel',
              'High Importance Notifications',
              channelDescription:
                  'This channel is used for important notifications.',
              importance: Importance.max,
              priority: Priority.high,
              icon: '@mipmap/ic_launcher',
            ),
          ),
        );
      }
    });
  }

  /// Register the FCM token with the Laravel backend.
  Future<void> registerTokenWithBackend(Dio dio) async {
    if (_currentToken == null) return;

    try {
      await dio.post(
        '/fcm-token',
        data: {'token': _currentToken, 'device_name': 'android'},
      );
      debugPrint('FCM token registered with backend');
    } catch (e) {
      debugPrint('Error registering FCM token with backend: $e');
    }
  }

  /// Remove the FCM token from the Laravel backend (on logout).
  Future<void> removeTokenFromBackend(Dio dio) async {
    if (_currentToken == null) return;

    try {
      await dio.delete('/fcm-token', data: {'token': _currentToken});
      debugPrint('FCM token removed from backend');
    } catch (e) {
      debugPrint('Error removing FCM token from backend: $e');
    }
  }
}
