import 'package:vnb_ban_hang/features/auth/data/models/auth_request.model.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';

abstract class AuthRepository {
  Future<AuthResponseModel> register(AuthRequestModel request);
  Future<AuthResponseModel> login(String email, String password);
  Future<AuthResponseModel> logout();
  Future<AuthResponseModel> getCurrentUser();
  Future<AuthResponseModel> updateUser(UpdateUserModel updateData);
  Future<AuthResponseModel> changePassword(
    String oldPassword,
    String newPassword,
  );
  Future<AuthResponseModel> deleteUser();
  Future<bool> isLoggedIn();
  Future<String?> getToken();
  Future<UserModel?> getLocalUser();
  Future<bool> validateToken();
}
