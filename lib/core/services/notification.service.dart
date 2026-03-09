import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  static final FlutterLocalNotificationsPlugin
      _flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  factory NotificationService() => _instance;

  NotificationService._internal();

  static FlutterLocalNotificationsPlugin get flutterLocalNotificationsPlugin =>
      _flutterLocalNotificationsPlugin;

  /// Khởi tạo notification service
  static Future<void> initialize() async {
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
      requestCriticalPermission: true,
      notificationCategories: [
        DarwinNotificationCategory(
          'message',
          actions: [
            DarwinNotificationAction.plain(
              'reply',
              'Trả lời',
              options: {
                DarwinNotificationActionOption.foreground,
              },
            ),
          ],
        ),
      ],
    );

    final InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onDidReceiveNotificationResponse,
    );

    // Tạo notification channel cho Android
    if (Platform.isAndroid) {
      await _createNotificationChannels();
      // Request permission cho Android 13+
      await requestNotificationPermission();
    }

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      await requestNotificationPermission();
    }
  }

  /// Tạo notification channels cho Android
  static Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel chatChannel = AndroidNotificationChannel(
      'chat_channel',
      'Chat Messages',
      description: 'Thông báo tin nhắn chat mới',
      importance: Importance.high,
      enableLights: true,
      enableVibration: true,
      ledColor: Colors.orange,
      showBadge: true,
      playSound: true,
    );

    const AndroidNotificationChannel orderChannel = AndroidNotificationChannel(
      'order_channel',
      'Order Updates',
      description: 'Thông báo cập nhật đơn hàng',
      importance: Importance.high,
      enableLights: true,
      enableVibration: true,
      ledColor: Colors.green,
      showBadge: true,
      playSound: true,
    );

    // Tạo channels
    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(chatChannel);

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(orderChannel);

    debugPrint('✅ Android notification channels created');
  }

  static void _onDidReceiveNotificationResponse(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
    // TODO: Xử lý điều hướng nếu cần
  }

  static void _onDidReceiveLocalNotification(
      int id, String? title, String? body, String? payload) {
    debugPrint('Local Notification received: $title - $body');
  }

  /// Hiển thị thông báo chat
  static Future<void> showChatNotification({
    required String senderName,
    required String message,
    required String chatId,
    String? senderAvatar,
  }) async {
    try {
      debugPrint('🔔 Preparing to show notification...');

      if (Platform.isIOS) {
        final granted = await isNotificationPermissionGranted();
        if (!granted) {
          final requested = await requestNotificationPermission();
          if (!requested) return;
        }
      }

      final int notificationId = chatId.hashCode;
      DarwinNotificationAttachment? avatarAttachment;

      if (Platform.isIOS && senderAvatar != null && senderAvatar.isNotEmpty) {
        try {
          final uri = Uri.parse(senderAvatar);
          final response = await http.get(uri);
          final bytes = response.bodyBytes;

          final tempDir = await getTemporaryDirectory();
          final filePath = '${tempDir.path}/avatar_$chatId.jpg';

          final file = File(filePath);
          await file.writeAsBytes(bytes);

          avatarAttachment = DarwinNotificationAttachment(filePath);
        } catch (e) {
          debugPrint('❗ Error downloading avatar: $e');
        }
      }

      var androidDetails = AndroidNotificationDetails(
        'chat_channel',
        'Chat Messages',
        channelDescription: 'Thông báo tin nhắn chat mới',
        importance: Importance.high,
        priority: Priority.high,
        color: Colors.orange,
        enableLights: true,
        enableVibration: true,
        visibility: NotificationVisibility.public,
        playSound: true,
        styleInformation: BigTextStyleInformation(
          message,
          htmlFormatBigText: true,
          contentTitle: senderName,
          htmlFormatContentTitle: true,
        ),
      );

      final iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default.caf',
        badgeNumber: 1,
        subtitle: 'Tin nhắn mới',
        threadIdentifier: 'chat_$chatId',
        categoryIdentifier: 'message',
        interruptionLevel: InterruptionLevel.active,
        attachments: avatarAttachment != null ? [avatarAttachment] : null,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _flutterLocalNotificationsPlugin.show(
        notificationId,
        senderName,
        message,
        notificationDetails,
        payload: chatId,
      );

      debugPrint('✅ Notification shown successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error showing notification: $e');
      debugPrint('❌ Stack trace: $stackTrace');
    }
  }

  /// Hiển thị thông báo đơn hàng
  static Future<void> showOrderNotification({
    required String title,
    required String message,
    required String orderId,
    String? imageUrl,
  }) async {
    try {
      debugPrint('🔔 Preparing to show order notification...');

      // Kiểm tra và yêu cầu permission cho Android 13+
      if (Platform.isAndroid) {
        final granted = await isNotificationPermissionGranted();
        if (!granted) {
          final requested = await requestNotificationPermission();
          if (!requested) {
            debugPrint('❌ Notification permission denied');
            return;
          }
        }
      } else if (Platform.isIOS) {
        final granted = await isNotificationPermissionGranted();
        if (!granted) {
          final requested = await requestNotificationPermission();
          if (!requested) return;
        }
      }

      final int notificationId = orderId.hashCode;

      var androidDetails = AndroidNotificationDetails(
        'order_channel',
        'Order Updates',
        channelDescription: 'Thông báo cập nhật đơn hàng',
        importance: Importance.high,
        priority: Priority.high,
        color: Colors.green,
        enableLights: true,
        enableVibration: true,
        visibility: NotificationVisibility.public,
        playSound: true,
        styleInformation: BigTextStyleInformation(
          message,
          htmlFormatBigText: true,
          contentTitle: title,
          htmlFormatContentTitle: true,
        ),
        icon: '@mipmap/ic_launcher',
      );

      final iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
        sound: 'default.caf',
        badgeNumber: 1,
        subtitle: 'Cập nhật đơn hàng',
        threadIdentifier: 'order_$orderId',
        interruptionLevel: InterruptionLevel.active,
      );

      final notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _flutterLocalNotificationsPlugin.show(
        notificationId,
        title,
        message,
        notificationDetails,
        payload: orderId,
      );

      debugPrint('✅ Order notification shown successfully');
    } catch (e, stackTrace) {
      debugPrint('❌ Error showing order notification: $e');
      debugPrint('❌ Stack trace: $stackTrace');
    }
  }

  /// Xử lý socket message
  static Future<void> handleSocketMessage(Map<String, dynamic> message) async {
    try {
      if (message['type'] == 'chat') {
        await showChatNotification(
          senderName: message['sender'] ?? 'Unknown',
          message: message['text'] ?? 'New message',
          chatId: message['chatId'] ?? '0',
          senderAvatar: message['avatar'],
        );
      }
    } catch (e, stackTrace) {
      debugPrint('❌ Error processing socket message: $e');
      debugPrint('❌ Stack trace: $stackTrace');
    }
  }

  static Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  static Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  static Future<bool> isNotificationPermissionGranted() async {
    if (Platform.isAndroid) {
      final androidPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final result = await androidPlugin?.areNotificationsEnabled() ?? false;
      debugPrint('🔍 [Android] Notification permission: $result');
      return result;
    } else if (Platform.isIOS) {
      final iosPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      final result = await iosPlugin?.checkPermissions();
      debugPrint('🔍 [iOS] Notification permission: ${result?.toString()}');
      return result?.isEnabled ?? false;
    }
    return false;
  }

  static Future<bool> requestNotificationPermission() async {
    if (Platform.isAndroid) {
      final androidPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();
      final result =
          await androidPlugin?.requestNotificationsPermission() ?? false;
      debugPrint('📩 [Android] Requested notification permission: $result');
      return result;
    } else if (Platform.isIOS) {
      final iosPlugin = _flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>();
      final result = await iosPlugin?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
            critical: true,
          ) ??
          false;
      debugPrint('📩 [iOS] Requested notification permission: $result');
      return result;
    }
    return false;
  }

  static Future<bool> isAppInForeground() async {
    final AppLifecycleState? state = WidgetsBinding.instance.lifecycleState;
    return state == AppLifecycleState.resumed;
  }

  /// Dispose notification service and clean up resources
  static Future<void> dispose() async {
    try {
      // Cancel all notifications
      await cancelAllNotifications();

      // Clean up any cached data
      print('NotificationService disposed successfully');
    } catch (e) {
      print('Error disposing NotificationService: $e');
    }
  }
}
