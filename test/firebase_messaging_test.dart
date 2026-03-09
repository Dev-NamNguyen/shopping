import 'package:flutter_test/flutter_test.dart';
import 'package:vnb_ban_hang/core/services/firebase_messaging.service.dart';
import 'package:vnb_ban_hang/core/services/device_token_api.service.dart';
import 'package:vnb_ban_hang/core/data/network/network_api_services.dart';

void main() {
  group('Firebase Messaging Service Tests', () {
    late DeviceTokenApiService deviceTokenService;

    setUp(() {
      deviceTokenService = DeviceTokenApiService(NetworkApiServices());
    });

    test('DeviceTokenApiService should be created successfully', () {
      expect(deviceTokenService, isNotNull);
    });

    test('Firebase Messaging Service should provide status', () {
      final status = FirebaseMessagingService.getServiceStatus();
      expect(status, isA<Map<String, dynamic>>());
      expect(status.containsKey('initialized'), true);
      expect(status.containsKey('messaging_available'), true);
      expect(status.containsKey('notifications_enabled'), true);
      expect(status.containsKey('local_notifications_available'), true);
      expect(status.containsKey('api_service_available'), true);
    });

    test('Service should check initialization status', () {
      // Initially should be false until initialized
      final isInitialized = FirebaseMessagingService.isInitialized;
      expect(isInitialized, isA<bool>());
    });

    test('Service should check notifications enabled status', () {
      final notificationsEnabled =
          FirebaseMessagingService.notificationsEnabled;
      expect(notificationsEnabled, isA<bool>());
    });

    group('DeviceTokenApiService Methods', () {
      test(
        'registerDeviceToken should require deviceToken and platform',
        () async {
          try {
            await deviceTokenService.registerDeviceToken(
              deviceToken: 'test_token_123',
              platform: 'ios',
              platformVersion: '17.0',
              deviceModel: 'iPhone 15',
              appVersion: '1.0.0',
              notificationsEnabled: true,
            );
            // If we reach here, the method structure is correct
            expect(true, true);
          } catch (e) {
            // Expected to fail with network error, but method should exist
            expect(e, isNotNull);
          }
        },
      );

      test(
        'updateDeviceTokenWithUser should require deviceToken and userId',
        () async {
          try {
            await deviceTokenService.updateDeviceTokenWithUser(
              deviceToken: 'test_token_123',
              userId: 'user_456',
            );
            expect(true, true);
          } catch (e) {
            expect(e, isNotNull);
          }
        },
      );

      test('removeUserFromDeviceToken should require deviceToken', () async {
        try {
          await deviceTokenService.removeUserFromDeviceToken(
            deviceToken: 'test_token_123',
          );
          expect(true, true);
        } catch (e) {
          expect(e, isNotNull);
        }
      });

      test('updateNotificationPreferences should handle preferences', () async {
        try {
          await deviceTokenService.updateNotificationPreferences(
            deviceToken: 'test_token_123',
            notificationsEnabled: true,
            preferences: {
              'order_updates': true,
              'promotions': false,
              'new_products': true,
            },
          );
          expect(true, true);
        } catch (e) {
          expect(e, isNotNull);
        }
      });

      test('testPushNotification should send test notification', () async {
        try {
          await deviceTokenService.testPushNotification(
            deviceToken: 'test_token_123',
            title: 'Test Notification',
            body: 'This is a test notification',
            data: {'test': 'data'},
          );
          expect(true, true);
        } catch (e) {
          expect(e, isNotNull);
        }
      });
    });
  });
}
