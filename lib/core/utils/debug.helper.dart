import 'package:shared_preferences/shared_preferences.dart';

class DebugHelper {
  /// Debug SharedPreferences để xem token và user data
  static Future<void> debugSharedPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      print('🔍 === DEBUG SHARED PREFERENCES ===');

      // Check auth token
      final token = prefs.getString('auth_token');
      print(
          '🔑 Token: ${token != null ? '${token.substring(0, 20)}...' : 'null'}');

      // Check user data
      final userData = prefs.getString('user_data');
      print('👤 User Data: ${userData ?? 'null'}');

      // List all keys
      final keys = prefs.getKeys();
      print('🗝️ All keys: $keys');

      print('🔍 === END DEBUG ===');
    } catch (e) {
      print('❌ Debug SharedPreferences error: $e');
    }
  }

  /// Clear all auth data (for testing)
  static Future<void> clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_data');
      print('🧹 Auth data cleared');
    } catch (e) {
      print('❌ Clear auth data error: $e');
    }
  }
}
