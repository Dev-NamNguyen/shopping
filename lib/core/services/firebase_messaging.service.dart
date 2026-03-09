import 'dart:io';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/services/device_token_api.service.dart';
import 'package:vnb_ban_hang/core/services/session_manager.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';

/// Firebase Messaging Service for device tokens and push notifications
class FirebaseMessagingService {
  static FirebaseMessaging? _messaging;
  static FlutterLocalNotificationsPlugin? _localNotifications;
  static DeviceTokenApiService? _deviceTokenApiService;
  static bool _isInitialized = false;
  static bool _notificationsEnabled = false;

  // Notification channel for Android
  static const AndroidNotificationChannel channel = AndroidNotificationChannel(
    'high_importance_channel',
    'High Importance Notifications',
    description: 'This channel is used for important notifications.',
    importance: Importance.high,
  );

  /// Initialize Firebase Messaging service
  static Future<void> initialize({BaseApiServices? apiService}) async {
    try {
      if (kDebugMode) {
        print('🔔 Initializing Firebase Messaging Service...');
      }

      // Initialize DeviceTokenApiService
      if (apiService != null) {
        _deviceTokenApiService = DeviceTokenApiService(apiService);
      }

      // Initialize Firebase Messaging
      if (!await _initializeMessaging()) {
        if (kDebugMode) {
          print(
            '⚠️ Firebase Messaging not available, service will continue in limited mode',
          );
        }
        _isInitialized = true;
        return;
      }

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Request notification permissions
      await _requestPermissions();

      // Get and register device token
      await _registerDeviceToken();

      // Set up message handlers
      _setupMessageHandlers();

      _isInitialized = true;

      if (kDebugMode) {
        print('✅ Firebase Messaging Service initialized successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Firebase Messaging Service initialization failed: $e');
        print('📝 App will continue without push notifications');
      }
      _isInitialized = true;
    }
  }

  /// Initialize Firebase Messaging
  static Future<bool> _initializeMessaging() async {
    try {
      _messaging = FirebaseMessaging.instance;

      // Test if messaging is available with better error handling
      String? token = await _messaging!.getToken().timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          if (kDebugMode) {
            print(
              '⚠️ Firebase Messaging getToken timeout - this is normal on iOS simulator or when APNs is not configured',
            );
          }
          return null;
        },
      );

      if (token != null && token.isNotEmpty) {
        if (kDebugMode) {
          print('✅ Firebase Messaging initialized successfully');
          print(
            '🔑 Token preview: ${token.substring(0, token.length > 30 ? 30 : token.length)}...',
          );
        }
        return true;
      } else {
        if (kDebugMode) {
          print('⚠️ Firebase Messaging initialized but no token available');
          print(
            '📱 This is normal on iOS simulator or when APNs is not configured',
          );
          print(
            '🔧 To fix: Enable Push Notifications in Xcode and configure APNs in Firebase Console',
          );
        }
        return false;
      }
    } on Exception catch (e) {
      String errorStr = e.toString().toLowerCase();

      if (kDebugMode) {
        print('❌ Firebase Messaging initialization failed: $e');

        if (errorStr.contains('invalid fetch response') ||
            errorStr.contains('token')) {
          print('🔧 Quick Fix:');
          print('   1. Open Xcode: xed ios/');
          print('   2. Enable Push Notifications capability');
          print('   3. Configure APNs key in Firebase Console');
          print('   4. Test on real iOS device (not simulator)');
        }

        _printTroubleshootingGuide(e);
      }
      return false;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Unexpected Firebase Messaging error: $e');
        _printTroubleshootingGuide(e);
      }
      return false;
    }
  }

  /// Initialize local notifications
  static Future<void> _initializeLocalNotifications() async {
    try {
      _localNotifications = FlutterLocalNotificationsPlugin();

      // Android initialization
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization
      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestSoundPermission: true,
        requestBadgePermission: true,
        requestAlertPermission: true,
      );

      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _localNotifications!.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );

      // Create notification channel for Android
      if (Platform.isAndroid) {
        await _localNotifications!
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.createNotificationChannel(channel);
      }

      if (kDebugMode) {
        print('✅ Local notifications initialized');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Local notifications initialization failed: $e');
      }
    }
  }

  /// Request notification permissions
  static Future<void> _requestPermissions() async {
    try {
      if (_messaging == null) return;

      NotificationSettings settings = await _messaging!.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      _notificationsEnabled =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
              settings.authorizationStatus == AuthorizationStatus.provisional;

      if (kDebugMode) {
        print('📱 Notification permission: ${settings.authorizationStatus}');
        print('🔔 Notifications enabled: $_notificationsEnabled');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error requesting permissions: $e');
      }
    }
  }

  /// Get device token
  static Future<String?> getDeviceToken() async {
    try {
      if (_messaging == null) {
        if (kDebugMode) {
          print('⚠️ Firebase Messaging not available');
        }
        return null;
      }

      String? token = await _messaging!.getToken();

      if (kDebugMode && token != null) {
        print('🔑 Device Token: ${token.substring(0, 50)}...');
      }

      return token;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting device token: $e');
      }
      return null;
    }
  }

  /// Register device token to API
  static Future<void> _registerDeviceToken() async {
    try {
      String? token = await getDeviceToken();
      if (token != null && _deviceTokenApiService != null) {
        await sendTokenToAPI(token);

        // Listen for token refresh
        _messaging?.onTokenRefresh.listen((newToken) {
          sendTokenToAPI(newToken);
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error registering device token: $e');
      }
    }
  }

  /// Send device token to API
  static Future<void> sendTokenToAPI(String token) async {
    try {
      if (_deviceTokenApiService == null) {
        if (kDebugMode) {
          print('⚠️ API service not available, skipping token registration');
        }
        return;
      }

      UserModel? currentUser = SessionManager.instance.currentUser;

      await _deviceTokenApiService!.registerDeviceToken(
        deviceToken: token,
        userId: currentUser?.uid,
        platform: Platform.operatingSystem,
        platformVersion: Platform.operatingSystemVersion,
        deviceModel: _getDeviceModel(),
        appVersion: '1.0.0',
        notificationsEnabled: _notificationsEnabled,
      );

      if (kDebugMode) {
        print('✅ Device token registered to API successfully');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error sending token to API: $e');
      }
    }
  }

  /// Setup message handlers for different app states
  static void _setupMessageHandlers() {
    if (_messaging == null) return;

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle notification opened app
    FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);

    // Handle notification that opened app from terminated state
    _handleInitialMessage();

    if (kDebugMode) {
      print('✅ Message handlers configured');
    }
  }

  /// Handle foreground messages
  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    if (kDebugMode) {
      print('📨 Foreground message received: ${message.messageId}');
      print('📋 Title: ${message.notification?.title}');
      print('📋 Body: ${message.notification?.body}');
      print('📋 Data: ${message.data}');
    }

    // Show local notification for foreground messages
    await _showLocalNotification(message);
  }

  /// Handle message that opened app
  static Future<void> _handleMessageOpenedApp(RemoteMessage message) async {
    if (kDebugMode) {
      print('📱 App opened via notification: ${message.messageId}');
      print('📋 Data: ${message.data}');
    }

    // Handle navigation based on message data
    _handleNotificationNavigation(message.data);
  }

  /// Handle initial message (app opened from terminated state)
  static Future<void> _handleInitialMessage() async {
    try {
      RemoteMessage? initialMessage = await _messaging?.getInitialMessage();

      if (initialMessage != null) {
        if (kDebugMode) {
          print(
            '📱 App launched via notification: ${initialMessage.messageId}',
          );
        }

        // Delay navigation to ensure app is fully loaded
        await Future.delayed(const Duration(seconds: 1));
        _handleNotificationNavigation(initialMessage.data);
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error handling initial message: $e');
      }
    }
  }

  /// Show local notification for foreground messages
  static Future<void> _showLocalNotification(RemoteMessage message) async {
    try {
      if (_localNotifications == null) return;

      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      if (notification != null) {
        await _localNotifications!.show(
          notification.hashCode,
          notification.title,
          notification.body,
          NotificationDetails(
            android: AndroidNotificationDetails(
              channel.id,
              channel.name,
              channelDescription: channel.description,
              importance: Importance.high,
              priority: Priority.high,
              icon: android?.smallIcon,
            ),
            iOS: const DarwinNotificationDetails(
              presentAlert: true,
              presentBadge: true,
              presentSound: true,
            ),
          ),
          payload: message.data.isNotEmpty ? message.data.toString() : null,
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error showing local notification: $e');
      }
    }
  }

  /// Handle notification navigation
  static void _handleNotificationNavigation(Map<String, dynamic> data) {
    if (kDebugMode) {
      print('🧭 Handling notification navigation: $data');
    }

    // TODO: Implement navigation logic based on data
    // Example:
    // if (data.containsKey('route')) {
    //   String route = data['route'];
    //   NavigationService.navigateTo(route);
    // }
  }

  /// Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    if (kDebugMode) {
      print('📱 Notification tapped: ${response.payload}');
    }

    // TODO: Handle notification tap navigation
  }

  /// Update token with user ID when user logs in
  static Future<void> updateTokenWithUserId(String userId) async {
    if (!_isInitialized || _deviceTokenApiService == null) {
      if (kDebugMode) {
        print('⚠️ Service not ready, skipping user update');
      }
      return;
    }

    try {
      String? token = await getDeviceToken();
      if (token != null) {
        await _deviceTokenApiService!.updateDeviceTokenWithUser(
          deviceToken: token,
          userId: userId,
        );

        if (kDebugMode) {
          print('✅ Token updated with user ID: $userId');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating token with user ID: $e');
      }
    }
  }

  /// Remove user ID when user logs out
  static Future<void> removeUserIdFromToken() async {
    if (!_isInitialized || _deviceTokenApiService == null) {
      if (kDebugMode) {
        print('⚠️ Service not ready, skipping user removal');
      }
      return;
    }

    try {
      String? token = await getDeviceToken();
      if (token != null) {
        await _deviceTokenApiService!.removeUserFromDeviceToken(
          deviceToken: token,
        );

        if (kDebugMode) {
          print('✅ User ID removed from token');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error removing user ID from token: $e');
      }
    }
  }

  /// Subscribe to topic
  static Future<void> subscribeToTopic(String topic) async {
    try {
      if (_messaging == null) return;

      await _messaging!.subscribeToTopic(topic);

      if (kDebugMode) {
        print('✅ Subscribed to topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error subscribing to topic $topic: $e');
      }
    }
  }

  /// Unsubscribe from topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    try {
      if (_messaging == null) return;

      await _messaging!.unsubscribeFromTopic(topic);

      if (kDebugMode) {
        print('✅ Unsubscribed from topic: $topic');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error unsubscribing from topic $topic: $e');
      }
    }
  }

  /// Get device model
  static String _getDeviceModel() {
    if (Platform.isAndroid) {
      return 'Android Device';
    } else if (Platform.isIOS) {
      return 'iOS Device';
    }
    return 'Unknown Device';
  }

  /// Print troubleshooting guide
  static void _printTroubleshootingGuide(dynamic error) {
    String errorStr = error.toString().toLowerCase();

    if (kDebugMode) {
      print('📋 Firebase Messaging Troubleshooting:');

      if (errorStr.contains('invalid fetch response') ||
          errorStr.contains('token')) {
        print('   Token Fetch Issues:');
        print('   1. Test on real iOS device (not simulator)');
        print('   2. Verify Push Notifications capability in Xcode project');
        print('   3. Check Apple Developer Account and certificates');
        print('   4. Ensure GoogleService-Info.plist is correctly added');
        print(
          '   5. Run: cd ios && pod install && cd .. && flutter clean && flutter build ios',
        );
      } else if (errorStr.contains('apns') || errorStr.contains('ios')) {
        print('   iOS/APNs Issues:');
        print('   1. Test on real device (not simulator)');
        print('   2. Check Push Notifications capability in Xcode');
        print('   3. Verify Apple Developer Account setup');
        print('   4. Check GoogleService-Info.plist configuration');
        print('   5. Ensure APNs certificates are valid in Firebase Console');
      } else if (errorStr.contains('missingplugin')) {
        print('   Plugin Issues:');
        print('   1. Run: flutter clean && flutter pub get');
        print('   2. For iOS: cd ios && pod install');
        print('   3. Restart IDE and rebuild');
        print('   4. Check firebase_messaging version compatibility');
      } else if (errorStr.contains('permission') ||
          errorStr.contains('authorization')) {
        print('   Permission Issues:');
        print('   1. Check notification permissions in device settings');
        print('   2. Ensure Info.plist has correct notification permissions');
        print('   3. Re-request permissions if needed');
      } else {
        print('   General Issues:');
        print('   1. Check internet connection');
        print('   2. Verify Firebase project configuration');
        print('   3. Check GoogleService-Info.plist/google-services.json');
        print('   4. Ensure Firebase project has correct bundle ID');
        print('   5. Check Firebase Console for APNs key configuration');
      }

      print('   💡 Note: Firebase Messaging may not work on iOS simulator');
      print('   📱 Always test push notifications on real devices');
    }
  }

  /// Check if service is initialized
  static bool get isInitialized => _isInitialized;

  /// Check if notifications are enabled
  static bool get notificationsEnabled => _notificationsEnabled;

  /// Get service status
  static Map<String, dynamic> getServiceStatus() {
    return {
      'initialized': _isInitialized,
      'messaging_available': _messaging != null,
      'notifications_enabled': _notificationsEnabled,
      'local_notifications_available': _localNotifications != null,
      'api_service_available': _deviceTokenApiService != null,
    };
  }
}

/// Background message handler (must be top-level function)
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    print('📨 Background message received: ${message.messageId}');
    print('📋 Title: ${message.notification?.title}');
    print('📋 Body: ${message.notification?.body}');
    print('📋 Data: ${message.data}');
  }

  // TODO: Handle background message processing
  // Example: Save to local database, trigger sync, etc.
}
