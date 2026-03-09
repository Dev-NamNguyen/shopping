import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/services/session_manager.dart';

class AuthGuard extends StatelessWidget {
  final Widget child;
  final bool requireAuth;

  const AuthGuard({super.key, required this.child, this.requireAuth = true});

  @override
  Widget build(BuildContext context) {
    final sessionManager = SessionManager.instance;

    // If auth is not required, show child directly
    if (!requireAuth) {
      return child;
    }

    // Check if user is logged in
    if (sessionManager.isLoggedIn && !sessionManager.isTokenExpired) {
      return child;
    }

    // User is not logged in, redirect to auth screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Navigator.of(context).pushReplacementNamed(RouteNames.auth);
    });

    // Show loading while redirecting
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}

// Extension to easily wrap widgets with AuthGuard
extension AuthGuardExtension on Widget {
  Widget withAuthGuard({bool requireAuth = true}) {
    return AuthGuard(requireAuth: requireAuth, child: this);
  }
}
