import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';

class AuthRequestModel {
  final String email;
  final String password;
  final String? displayName;
  final String? phoneNumber;

  AuthRequestModel({
    required this.email,
    required this.password,
    this.displayName,
    this.phoneNumber,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {'email': email, 'password': password};

    if (displayName != null) data['displayName'] = displayName;
    if (phoneNumber != null) data['phoneNumber'] = phoneNumber;

    return data;
  }
}

class AuthResponseModel {
  final bool success;
  final UserModel? user;
  final String? token;
  final String? refreshToken;
  final String? message;

  AuthResponseModel({
    required this.success,
    this.user,
    this.token,
    this.refreshToken,
    this.message,
  });

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) {
    return AuthResponseModel(
      success: json['success'] ?? false,
      user: json['user'] != null ? UserModel.fromJson(json['user']) : null,
      token: json['token'],
      refreshToken: json['refreshToken'] ?? "",
      message: json['message'],
    );
  }
}

class ChangePasswordModel {
  final String oldPassword;
  final String newPassword;

  ChangePasswordModel({required this.oldPassword, required this.newPassword});

  Map<String, dynamic> toJson() {
    return {'oldPassword': oldPassword, 'newPassword': newPassword};
  }
}

class UpdateUserModel {
  final String? displayName;
  final String? phoneNumber;
  final String? avatar;

  UpdateUserModel({this.displayName, this.phoneNumber, this.avatar});

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};

    if (displayName != null) data['displayName'] = displayName;
    if (phoneNumber != null) data['phoneNumber'] = phoneNumber;
    if (avatar != null) data['avatar'] = avatar;

    return data;
  }
}
