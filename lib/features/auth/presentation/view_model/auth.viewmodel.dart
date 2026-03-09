import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/services/session_manager.dart';
import 'package:vnb_ban_hang/core/services/firebase_messaging.service.dart';
import 'package:vnb_ban_hang/features/auth/data/models/user.model.dart';
import 'package:vnb_ban_hang/features/auth/domain/usecases/auth.usecase.dart';

enum AuthState { initial, loading, authenticated, unauthenticated, error }

class AuthViewModel with ChangeNotifier {
  final AuthUseCase authUseCase;
  final SessionManager _sessionManager = SessionManager.instance;

  AuthViewModel({required this.authUseCase});

  // State management
  AuthState _authState = AuthState.initial;
  AuthState get authState => _authState;

  UserModel? _currentUser;
  UserModel? get currentUser => _currentUser ?? _sessionManager.currentUser;

  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // Loading states for specific actions
  bool _isRegistering = false;
  bool get isRegistering => _isRegistering;

  bool _isLoggingIn = false;
  bool get isLoggingIn => _isLoggingIn;

  bool _isUpdatingProfile = false;
  bool get isUpdatingProfile => _isUpdatingProfile;

  bool _isChangingPassword = false;
  bool get isChangingPassword => _isChangingPassword;

  /// Set loading state
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setIsLoggingIn(bool loggingIn) {
    _isLoggingIn = loggingIn;
    notifyListeners();
  }

  /// Set auth state
  Future<void> _setAuthState(AuthState state) async {
    _authState = state;
    notifyListeners();
  }

  /// Set error message
  void _setError(String? message) {
    _errorMessage = message;
    _setAuthState(AuthState.error);
  }

  /// Clear error
  void clearError() {
    _errorMessage = null;
    if (_authState == AuthState.error) {
      _setAuthState(
        _currentUser != null
            ? AuthState.authenticated
            : AuthState.unauthenticated,
      );
    }
  }

  /// Initialize auth state
  Future<void> initializeAuth() async {
    try {
      print('🚀 AuthViewModel: Initializing auth state...');
      _sessionManager.printSessionInfo();

      _setLoading(true);
      _setAuthState(AuthState.loading);

      // Check if user is already logged in via SessionManager
      if (_sessionManager.isLoggedIn && !_sessionManager.isTokenExpired) {
        _currentUser = _sessionManager.currentUser;
        _setAuthState(AuthState.authenticated);
        print(
          '✅ AuthViewModel: User already logged in: ${_currentUser?.displayName}',
        );
      } else {
        // Try auto login from server
        final response = await authUseCase.autoLogin();

        if (response.success && response.user != null) {
          _currentUser = response.user;
          _setAuthState(AuthState.authenticated);
          print(
            '✅ AuthViewModel: Auto login successful: ${_currentUser?.displayName}',
          );
        } else {
          _currentUser = null;
          _setAuthState(AuthState.unauthenticated);
          print(
            'ℹ️ AuthViewModel: Auto login failed or not logged in: ${response.message}',
          );
        }
      }
    } catch (e) {
      print('❌ AuthViewModel: Initialize auth error: $e');
      _currentUser = null;
      _setError('Failed to initialize auth: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Register new user
  Future<bool> register({
    required String email,
    required String password,
    required String displayName,
    String? phoneNumber,
  }) async {
    try {
      _isRegistering = true;
      _setLoading(true);
      clearError();
      notifyListeners();

      print('🔐 ViewModel: Registering user: $email');
      print(
        '📋 ViewModel: Register data - displayName: $displayName, phoneNumber: $phoneNumber',
      );

      final response = await authUseCase.register(
        email: email,
        password: password,
        displayName: displayName,
        phoneNumber: phoneNumber,
      );

      if (response.success && response.user != null) {
        _currentUser = response.user;

        // Save session data
        if (response.token != null && response.refreshToken != null) {
          await _sessionManager.saveSession(
            token: response.token!,
            refreshToken: response.refreshToken!,
            user: response.user!,
            expiryDate: DateTime.now().add(
              const Duration(days: 7),
            ), // 7 days expiry
          );
        }

        _setAuthState(AuthState.authenticated);
        print('✅ Registration successful: ${_currentUser?.displayName}');
        return true;
      } else {
        _setError(response.message ?? 'Registration failed');
        print('❌ Registration failed: ${response.message}');
        return false;
      }
    } catch (e) {
      _setError('Registration error: ${e.toString()}');
      print('❌ Registration error: $e');
      return false;
    } finally {
      _isRegistering = false;
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Login user
  Future<bool> login({required String email, required String password}) async {
    try {
      _setLoading(true);
      clearError();
      notifyListeners();

      print('🔐 Logging in user: $email');

      final response = await authUseCase.login(
        email: email,
        password: password,
      );

      if (response.success && response.user != null) {
        _currentUser = response.user;

        // Save session data
        if (response.token != null) {
          await _sessionManager.saveSession(
            token: response.token!,
            refreshToken: response.refreshToken!,
            user: response.user!,
            expiryDate: DateTime.now().add(
              const Duration(days: 7),
            ), // 7 days expiry
          );
        }

        _setAuthState(AuthState.authenticated);
        _isLoggingIn = true;

        // Update device token with user ID
        try {
          await FirebaseMessagingService.updateTokenWithUserId(
            _currentUser!.uid,
          );
          print('✅ Device token updated with user ID');
        } catch (e) {
          print('⚠️ Failed to update device token: $e');
          // Don't fail the login if device token update fails
        }

        print('✅ Login successful: ${_currentUser?.displayName}');
        return true;
      } else {
        _setError(response.message ?? 'Login failed');
        print('❌ Login failed: ${response.message}');
        return false;
      }
    } catch (e) {
      _setError('Login error: ${e.toString()}');
      print('❌ Login error: $e');
      return false;
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Logout user
  Future<void> logout() async {
    try {
      _setLoading(true);
      clearError();

      print('🔐 Logging out user');

      // Clear session data
      await _sessionManager.clearSession();

      // Remove user ID from device token
      try {
        await FirebaseMessagingService.removeUserIdFromToken();
        print('✅ User ID removed from device token');
      } catch (e) {
        print('⚠️ Failed to remove user ID from device token: $e');
        // Don't fail the logout if device token update fails
      }

      // Call server logout if needed
      await authUseCase.logout();

      _currentUser = null;
      _setAuthState(AuthState.unauthenticated);
      print('✅ Logout successful');
    } catch (e) {
      print('❌ Logout error: $e');
      // Even if server logout fails, clear local session
      await _sessionManager.clearSession();
      _currentUser = null;
      _setAuthState(AuthState.unauthenticated);
    } finally {
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Update user profile
  Future<bool> updateProfile({
    String? displayName,
    String? phoneNumber,
    String? avatar,
  }) async {
    try {
      _isUpdatingProfile = true;
      _setLoading(true);
      clearError();
      notifyListeners();

      print('🔄 Updating user profile');

      final response = await authUseCase.updateUser(
        displayName: displayName,
        phoneNumber: phoneNumber,
        avatar: avatar,
      );

      if (response.success && response.user != null) {
        _currentUser = response.user;
        notifyListeners();
        print('✅ Profile updated successfully');
        return true;
      } else {
        _setError(response.message ?? 'Update profile failed');
        print('❌ Update profile failed: ${response.message}');
        return false;
      }
    } catch (e) {
      _setError('Update profile error: ${e.toString()}');
      print('❌ Update profile error: $e');
      return false;
    } finally {
      _isUpdatingProfile = false;
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Change password
  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      _isChangingPassword = true;
      _setLoading(true);
      clearError();
      notifyListeners();

      print('🔄 Changing password');

      final response = await authUseCase.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );

      if (response.success) {
        print('✅ Password changed successfully');
        return true;
      } else {
        _setError(response.message ?? 'Change password failed');
        print('❌ Change password failed: ${response.message}');
        return false;
      }
    } catch (e) {
      _setError('Change password error: ${e.toString()}');
      print('❌ Change password error: $e');
      return false;
    } finally {
      _isChangingPassword = false;
      _setLoading(false);
      notifyListeners();
    }
  }

  /// Delete user account
  Future<bool> deleteAccount() async {
    try {
      _setLoading(true);
      clearError();

      print('🗑️ Deleting user account');

      final response = await authUseCase.deleteUser();

      if (response.success) {
        _currentUser = null;
        _setAuthState(AuthState.unauthenticated);
        print('✅ Account deleted successfully');
        return true;
      } else {
        _setError(response.message ?? 'Delete account failed');
        print('❌ Delete account failed: ${response.message}');
        return false;
      }
    } catch (e) {
      _setError('Delete account error: ${e.toString()}');
      print('❌ Delete account error: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh current user data
  Future<void> refreshUser() async {
    try {
      if (_authState != AuthState.authenticated) return;

      final response = await authUseCase.getCurrentUser();

      if (response.success && response.user != null) {
        _currentUser = response.user;
        notifyListeners();
        print('✅ User data refreshed');
      } else {
        // Token might be expired, logout
        await logout();
        print('⚠️ Token expired, logged out');
      }
    } catch (e) {
      print('❌ Refresh user error: $e');
      // Don't show error for background refresh
    }
  }

  /// Check if user is logged in
  bool get isAuthenticated =>
      _authState == AuthState.authenticated && _currentUser != null;

  /// Get user display name
  String get userDisplayName => _currentUser?.displayName ?? 'User';

  /// Get user email
  String get userEmail => _currentUser?.email ?? '';

  /// Get user avatar URL
  String? get userAvatar => _currentUser?.avatar;

  @override
  void dispose() {
    try {
      // Clear sensitive data
      _currentUser = null;
      _authState = AuthState.unauthenticated;
      _errorMessage = null;

      print('AuthViewModel disposed successfully');
    } catch (e) {
      print('Error disposing AuthViewModel: $e');
    } finally {
      super.dispose();
    }
  }
}
