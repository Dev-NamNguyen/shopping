import 'package:vnb_ban_hang/features/auth/data/models/auth_request.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:vnb_ban_hang/features/auth/domain/repositories/auth.repository.dart';

class AuthUseCase {
  final AuthRepository repository;

  AuthUseCase({required this.repository});

  /// Đăng ký user mới
  Future<AuthResponseModel> register({
    required String email,
    required String password,
    required String displayName,
    String? phoneNumber,
  }) async {
    print('📝 UseCase: Creating register request');
    print(
      '📝 UseCase: email=$email, displayName=$displayName, phoneNumber=$phoneNumber',
    );

    final request = AuthRequestModel(
      email: email,
      password: password,
      displayName: displayName,
      phoneNumber: phoneNumber,
    );

    print('📝 UseCase: Request created, calling repository.register()');
    return await repository.register(request);
  }

  /// Đăng nhập
  Future<AuthResponseModel> login({
    required String email,
    required String password,
  }) async {
    return await repository.login(email, password);
  }

  /// Đăng xuất
  Future<AuthResponseModel> logout() async {
    return await repository.logout();
  }

  /// Lấy thông tin user hiện tại
  Future<AuthResponseModel> getCurrentUser() async {
    return await repository.getCurrentUser();
  }

  /// Cập nhật thông tin user
  Future<AuthResponseModel> updateUser({
    String? displayName,
    String? phoneNumber,
    String? avatar,
  }) async {
    final updateData = UpdateUserModel(
      displayName: displayName,
      phoneNumber: phoneNumber,
      avatar: avatar,
    );
    return await repository.updateUser(updateData);
  }

  /// Đổi mật khẩu
  Future<AuthResponseModel> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    return await repository.changePassword(oldPassword, newPassword);
  }

  /// Xóa user
  Future<AuthResponseModel> deleteUser() async {
    return await repository.deleteUser();
  }

  /// Kiểm tra trạng thái đăng nhập
  Future<bool> isLoggedIn() async {
    return await repository.isLoggedIn();
  }

  /// Lấy token
  Future<String?> getToken() async {
    return await repository.getToken();
  }

  /// Lấy thông tin user từ local storage
  Future<UserModel?> getLocalUser() async {
    return await repository.getLocalUser();
  }

  /// Validate token
  Future<bool> validateToken() async {
    return await repository.validateToken();
  }

  /// Auto login - kiểm tra token và tự động đăng nhập
  Future<AuthResponseModel> autoLogin() async {
    try {
      print('🔄 Auto login: Checking login status...');
      final isLoggedIn = await this.isLoggedIn();
      print('🔄 Auto login: isLoggedIn = $isLoggedIn');

      if (!isLoggedIn) {
        print('ℹ️ Auto login: Not logged in');
        return AuthResponseModel(success: false, message: 'Not logged in');
      }

      print('🔄 Auto login: Validating token...');
      final isValidToken = await validateToken();
      print('🔄 Auto login: isValidToken = $isValidToken');

      if (!isValidToken) {
        print('⚠️ Auto login: Token expired, clearing auth data');
        // Token expired, clear auth data
        await logout();
        return AuthResponseModel(success: false, message: 'Token expired');
      }

      print('✅ Auto login: Token valid, getting current user...');
      // Token is valid, get current user info
      return await getCurrentUser();
    } catch (e) {
      print('❌ Auto login error: $e');
      return AuthResponseModel(
        success: false,
        message: 'Auto login failed: ${e.toString()}',
      );
    }
  }
}
