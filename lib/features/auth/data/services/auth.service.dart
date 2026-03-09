import 'dart:convert';
import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/data/network/network_api_services.dart';
import 'package:vnb_ban_hang/core/environment/environment.dart';
import 'package:vnb_ban_hang/features/auth/data/models/auth_request.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/temp_user.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  final BaseApiServices apiServices = NetworkApiServices();

  Future<UserModel?> getTempUser(String id) async {
    try {
      final response = await apiServices.getApiResponse(
        '${Environment.apiBaseURL}/auth/tempUser',
        queries: {'id': id},
      );
      if (response is Map<String, dynamic> && response['success'] == true) {
        return UserModel.fromJson(response['user']);
      }
      throw Exception('Failed to fetch temporary user');
    } catch (e) {
      throw Exception('Error fetching temporary user: $e');
    }
  }

  Future<TempUserModel> registerTempUser(TempUserModel user) async {
    try {
      print('🔐 Registering temporary user: ${user.toString()}');
      final res = await apiServices.postApiResponse(
        '${Environment.apiBaseURL}/auth/registerTempUser',
        user.toJson(),
      );
      if (res['success'] != true) {
        throw Exception('Failed to register temporary user: ${res['message']}');
      }
      print('✅ Temporary user registered successfully: ${res['data']["uid"]}');
      return TempUserModel.fromJson(res['data']);
    } catch (e) {
      throw Exception('Failed to register temporary user: $e');
    }
  }

  Future<bool> updateTempUser(TempUserModel user) async {
    try {
      final res = await apiServices.putApiResponse(
        '${Environment.apiBaseURL}/auth/updateTempUser',
        data: user.toJson(),
        queries: {'id': user.uid ?? ""},
      );
      if (res['success'] != true) {
        throw Exception('Failed to update temporary user: ${res['message']}');
      }
      return true;
    } catch (e) {
      throw Exception('Failed to update temporary user: $e');
    }
  }

  /// Đăng ký user mới
  Future<AuthResponseModel> register(AuthRequestModel request) async {
    try {
      print('🔐 Registering user: ${request.email}');

      final requestBody = request.toJson();
      print('📤 Register request body: $requestBody');
      print(
        '🌐 Register URL: ${ConstantsApp.baseUrl + ConstantsApp.authRegister}',
      );

      final response = await apiServices.postApiResponse(
        ConstantsApp.baseUrl + ConstantsApp.authRegister,
        requestBody,
      );

      print('✅ Register response: $response');

      final authResponse = AuthResponseModel.fromJson(response);

      // Lưu token nếu thành công
      if (authResponse.success && authResponse.token != null) {
        await _saveToken(authResponse.token!);
        await _saveUser(authResponse.user!);
      }

      return authResponse;
    } catch (e) {
      print('❌ Register error: $e');
      return AuthResponseModel(
        success: false,
        message: 'Registration failed: ${e.toString()}',
      );
    }
  }

  /// Đăng nhập user
  Future<AuthResponseModel> login(String email, String password) async {
    try {
      print('🔐 Logging in user: $email');

      final request = AuthRequestModel(email: email, password: password);
      final requestBody = request.toJson();
      print('📤 Login request body: $requestBody');
      print('🌐 Login URL: ${ConstantsApp.baseUrl + ConstantsApp.authLogin}');

      final response = await apiServices.postApiResponse(
        ConstantsApp.baseUrl + ConstantsApp.authLogin,
        requestBody,
      );

      print('✅ Login response: $response');
      print('🔍 Response type: ${response.runtimeType}');

      final authResponse = AuthResponseModel.fromJson(response);
      print('🔍 AuthResponse created: success=${authResponse.success}');

      // // Lưu token nếu thành công
      // if (authResponse.success && authResponse.token != null) {
      //   print('💾 Saving token and user data');
      //   await _saveToken(authResponse.token!);
      //   if (authResponse.user != null) {
      //     await _saveUser(authResponse.user!);
      //   }
      // }

      return authResponse;
    } catch (e) {
      print('❌ Login error: $e');
      print('❌ Login error type: ${e.runtimeType}');
      return AuthResponseModel(
        success: false,
        message: 'Login failed: ${e.toString()}',
      );
    }
  }

  /// Đăng xuất
  Future<AuthResponseModel> logout() async {
    try {
      print('🔐 Logging out user');

      final token = await getToken();
      if (token != null) {
        try {
          await apiServices.postApiResponse(
            ConstantsApp.baseUrl + ConstantsApp.authLogout,
            {'token': token},
          );
        } catch (e) {
          print('⚠️ Logout API error: $e');
          // Continue with local logout even if API fails
        }
      }

      // Clear local storage
      await _clearAuthData();

      return AuthResponseModel(
        success: true,
        message: 'Logged out successfully',
      );
    } catch (e) {
      print('❌ Logout error: $e');
      return AuthResponseModel(
        success: false,
        message: 'Logout failed: ${e.toString()}',
      );
    }
  }

  /// Lấy thông tin user hiện tại
  Future<AuthResponseModel> getCurrentUser() async {
    try {
      final token = await getToken();
      if (token == null) {
        return AuthResponseModel(success: false, message: 'No token found');
      }

      final response = await apiServices.getApiResponse(
        ConstantsApp.baseUrl + ConstantsApp.authGetUser + '?token=$token',
      );

      final authResponse = AuthResponseModel.fromJson(response);

      // Cập nhật thông tin user trong local storage
      if (authResponse.success && authResponse.user != null) {
        await _saveUser(authResponse.user!);
      }

      return authResponse;
    } catch (e) {
      print('❌ Get current user error: $e');
      return AuthResponseModel(
        success: false,
        message: 'Failed to get user info: ${e.toString()}',
      );
    }
  }

  /// Cập nhật thông tin user
  Future<AuthResponseModel> updateUser(UpdateUserModel updateData) async {
    try {
      final token = await getToken();
      if (token == null) {
        return AuthResponseModel(success: false, message: 'No token found');
      }

      final requestData = updateData.toJson();
      requestData['token'] = token;

      final response = await apiServices.postApiResponse(
        ConstantsApp.baseUrl + ConstantsApp.authUpdateUser,
        requestData,
      );

      final authResponse = AuthResponseModel.fromJson(response);

      // Cập nhật thông tin user trong local storage
      if (authResponse.success && authResponse.user != null) {
        await _saveUser(authResponse.user!);
      }

      return authResponse;
    } catch (e) {
      print('❌ Update user error: $e');
      return AuthResponseModel(
        success: false,
        message: 'Update failed: ${e.toString()}',
      );
    }
  }

  /// Đổi mật khẩu
  Future<AuthResponseModel> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    try {
      final token = await getToken();
      if (token == null) {
        return AuthResponseModel(success: false, message: 'No token found');
      }

      final request = ChangePasswordModel(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      final requestData = request.toJson();
      requestData['token'] = token;

      final response = await apiServices.postApiResponse(
        ConstantsApp.baseUrl + ConstantsApp.authChangePassword,
        requestData,
      );

      return AuthResponseModel.fromJson(response);
    } catch (e) {
      print('❌ Change password error: $e');
      return AuthResponseModel(
        success: false,
        message: 'Change password failed: ${e.toString()}',
      );
    }
  }

  /// Xóa user
  Future<AuthResponseModel> deleteUser() async {
    try {
      final token = await getToken();
      if (token == null) {
        return AuthResponseModel(success: false, message: 'No token found');
      }

      final response = await apiServices.postApiResponse(
        ConstantsApp.baseUrl + ConstantsApp.authDeleteUser,
        {'token': token},
      );

      final authResponse = AuthResponseModel.fromJson(response);

      // Clear local storage if successful
      if (authResponse.success) {
        await _clearAuthData();
      }

      return authResponse;
    } catch (e) {
      print('❌ Delete user error: $e');
      return AuthResponseModel(
        success: false,
        message: 'Delete user failed: ${e.toString()}',
      );
    }
  }

  // ================ LOCAL STORAGE METHODS ================

  /// Lưu token
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ConstantsApp.authTokenKey, token);
    print('💾 Token saved');
  }

  /// Lấy token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ConstantsApp.authTokenKey);
  }

  /// Lưu thông tin user
  Future<void> _saveUser(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ConstantsApp.userDataKey, jsonEncode(user.toJson()));
    print('💾 User data saved: ${user.displayName}');
  }

  /// Lấy thông tin user từ local storage
  Future<UserModel?> getLocalUser() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final userDataString = prefs.getString(ConstantsApp.userDataKey);
      if (userDataString != null) {
        // Parse JSON string back to Map
        final userData = Map<String, dynamic>.from(jsonDecode(userDataString));
        return UserModel.fromJson(userData);
      }
    } catch (e) {
      print('❌ Error getting local user: $e');
    }
    return null;
  }

  /// Kiểm tra trạng thái đăng nhập
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Clear all auth data
  Future<void> _clearAuthData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ConstantsApp.authTokenKey);
    await prefs.remove(ConstantsApp.userDataKey);
    print('🗑️ Auth data cleared');
  }

  /// Validate token (check if still valid)
  Future<bool> validateToken() async {
    try {
      print('🔍 Validating token...');

      // Kiểm tra token có tồn tại không
      final token = await getToken();
      if (token == null || token.isEmpty) {
        print('⚠️ No token found');
        return false;
      }

      // Thử gọi API để validate
      final response = await getCurrentUser();
      print('🔍 Token validation result: ${response.success}');
      return response.success;
    } catch (e) {
      print('❌ Token validation error: $e');

      // Kiểm tra loại lỗi để quyết định
      final errorString = e.toString().toLowerCase();

      // Nếu là lỗi authentication (401, 403) thì token invalid
      if (errorString.contains('401') ||
          errorString.contains('403') ||
          errorString.contains('unauthorized') ||
          errorString.contains('forbidden')) {
        print('🚫 Token is invalid (auth error)');
        return false;
      }

      // Nếu là lỗi network khác, coi như token vẫn valid để tránh logout user
      print('🌐 Network error, assuming token is still valid');
      return true;
    }
  }
}
