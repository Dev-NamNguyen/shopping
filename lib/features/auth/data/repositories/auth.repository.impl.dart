import 'package:vnb_ban_hang/features/auth/data/models/auth_request.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:vnb_ban_hang/features/auth/data/services/auth.service.dart';
import 'package:vnb_ban_hang/features/auth/domain/repositories/auth.repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthService authService;

  AuthRepositoryImpl({required this.authService});

  @override
  Future<AuthResponseModel> register(AuthRequestModel request) async {
    return await authService.register(request);
  }

  @override
  Future<AuthResponseModel> login(String email, String password) async {
    return await authService.login(email, password);
  }

  @override
  Future<AuthResponseModel> logout() async {
    return await authService.logout();
  }

  @override
  Future<AuthResponseModel> getCurrentUser() async {
    return await authService.getCurrentUser();
  }

  @override
  Future<AuthResponseModel> updateUser(UpdateUserModel updateData) async {
    return await authService.updateUser(updateData);
  }

  @override
  Future<AuthResponseModel> changePassword(
    String oldPassword,
    String newPassword,
  ) async {
    return await authService.changePassword(oldPassword, newPassword);
  }

  @override
  Future<AuthResponseModel> deleteUser() async {
    return await authService.deleteUser();
  }

  @override
  Future<bool> isLoggedIn() async {
    return await authService.isLoggedIn();
  }

  @override
  Future<String?> getToken() async {
    return await authService.getToken();
  }

  @override
  Future<UserModel?> getLocalUser() async {
    return await authService.getLocalUser();
  }

  @override
  Future<bool> validateToken() async {
    return await authService.validateToken();
  }
}
