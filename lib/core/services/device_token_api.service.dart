import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:flutter/foundation.dart';

/// API Service for managing device tokens
class DeviceTokenApiService {
  final BaseApiServices _apiService;

  DeviceTokenApiService(this._apiService);

  /// Register device token with user ID
  Future<Map<String, dynamic>?> registerDeviceToken({
    required String deviceToken,
    String? userId,
    required String platform,
    String? platformVersion,
    String? deviceModel,
    String? appVersion,
    bool notificationsEnabled = true,
  }) async {
    try {
      final data = {
        'device_token': deviceToken,
        'platform': platform,
        'platform_version': platformVersion,
        'device_model': deviceModel,
        'app_version': appVersion,
        'notifications_enabled': notificationsEnabled,
        'created_at': DateTime.now().toIso8601String(),
      };

      if (userId != null) {
        data['user_id'] = userId;
      }

      final response = await _apiService.postApiResponse(
        '/api/device-tokens',
        data,
      );

      if (kDebugMode) {
        print('✅ Device token registered successfully');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error registering device token: $e');
      }
      rethrow;
    }
  }

  /// Update device token with user ID (when user logs in)
  Future<Map<String, dynamic>?> updateDeviceTokenWithUser({
    required String deviceToken,
    required String userId,
  }) async {
    try {
      final response = await _apiService.putApiResponse(
        '/api/device-tokens/update-user',
        data: {
          'device_token': deviceToken,
          'user_id': userId,
          'updated_at': DateTime.now().toIso8601String(),
        },
      );

      if (kDebugMode) {
        print('✅ Device token updated with user ID: $userId');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating device token with user: $e');
      }
      rethrow;
    }
  }

  /// Remove user ID from device token (when user logs out)
  Future<Map<String, dynamic>?> removeUserFromDeviceToken({
    required String deviceToken,
  }) async {
    try {
      final response = await _apiService.putApiResponse(
        '/api/device-tokens/remove-user',
        data: {
          'device_token': deviceToken,
          'updated_at': DateTime.now().toIso8601String(),
        },
      );

      if (kDebugMode) {
        print('✅ User ID removed from device token');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error removing user from device token: $e');
      }
      rethrow;
    }
  }

  /// Update notification preferences
  Future<Map<String, dynamic>?> updateNotificationPreferences({
    required String deviceToken,
    required bool notificationsEnabled,
    Map<String, bool>? preferences,
  }) async {
    try {
      final data = {
        'device_token': deviceToken,
        'notifications_enabled': notificationsEnabled,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (preferences != null) {
        data['preferences'] = preferences;
      }

      final response = await _apiService.putApiResponse(
        '/api/device-tokens/preferences',
        data: data,
      );

      if (kDebugMode) {
        print('✅ Notification preferences updated');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error updating notification preferences: $e');
      }
      rethrow;
    }
  }

  /// Delete device token
  Future<void> deleteDeviceToken(String deviceToken) async {
    try {
      await _apiService.deleteApiResponse('/api/device-tokens/$deviceToken');

      if (kDebugMode) {
        print('✅ Device token deleted');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error deleting device token: $e');
      }
      rethrow;
    }
  }

  /// Get device token info
  Future<Map<String, dynamic>?> getDeviceTokenInfo(String deviceToken) async {
    try {
      final response = await _apiService.getApiResponse(
        '/api/device-tokens/$deviceToken',
      );

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting device token info: $e');
      }
      rethrow;
    }
  }

  /// Get user's device tokens
  Future<List<Map<String, dynamic>>?> getUserDeviceTokens(String userId) async {
    try {
      final response = await _apiService.getApiResponse(
        '/api/users/$userId/device-tokens',
      );

      if (response != null && response is List) {
        return List<Map<String, dynamic>>.from(response);
      }

      return null;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error getting user device tokens: $e');
      }
      rethrow;
    }
  }

  /// Test push notification
  Future<Map<String, dynamic>?> testPushNotification({
    required String deviceToken,
    String? title,
    String? body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final response = await _apiService
          .postApiResponse('/api/device-tokens/test-notification', {
        'device_token': deviceToken,
        'title': title ?? 'Test Notification',
        'body': body ?? 'This is a test notification',
        'data': data ?? {},
      });

      if (kDebugMode) {
        print('✅ Test notification sent');
      }

      return response;
    } catch (e) {
      if (kDebugMode) {
        print('❌ Error sending test notification: $e');
      }
      rethrow;
    }
  }
}
