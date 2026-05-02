import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:siagaid/core/constants/app_constants.dart';
import 'package:siagaid/features/notification/domain/usecases/register_device.dart';

class FCMService {
  final FirebaseMessaging _messaging;
  final RegisterDevice _registerDevice;
  final SharedPreferences _prefs;

  FCMService({
    required FirebaseMessaging messaging,
    required RegisterDevice registerDevice,
    required SharedPreferences prefs,
  })  : _messaging = messaging,
        _registerDevice = registerDevice,
        _prefs = prefs;

  /// Initialize FCM and register device
  Future<void> initialize() async {
    // Request permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional) {
      debugPrint('FCM: User granted permission');
      await _getTokenAndRegister();
      _setupTokenRefreshListener();
      _setupMessageHandlers();
    } else {
      debugPrint('FCM: User denied permission');
    }
  }

  /// Get FCM token and register with backend
  Future<void> _getTokenAndRegister() async {
    try {
      final token = await _messaging.getToken();
      if (token != null) {
        debugPrint('FCM Token: $token');
        await _prefs.setString(AppConstants.fcmTokenKey, token);
        await _registerDevice(token);
      }
    } catch (e) {
      debugPrint('FCM: Failed to get token: $e');
    }
  }

  /// Listen for token refresh
  void _setupTokenRefreshListener() {
    _messaging.onTokenRefresh.listen((newToken) async {
      debugPrint('FCM: Token refreshed');
      await _prefs.setString(AppConstants.fcmTokenKey, newToken);
      await _registerDevice(newToken);
    });
  }

  /// Setup message handlers
  void _setupMessageHandlers() {
    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      debugPrint('FCM: Foreground message received: ${message.notification?.title}');
      // Handle foreground notification (show local notification)
    });

    // Background/Terminated message tap
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      debugPrint('FCM: Message opened app: ${message.data}');
      // Handle notification tap (navigate to detail)
    });
  }

  /// Check for initial message (app opened from notification)
  Future<RemoteMessage?> getInitialMessage() async {
    return await _messaging.getInitialMessage();
  }
}

/// Background message handler (must be top-level function)
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  debugPrint('FCM: Background message: ${message.messageId}');
}
