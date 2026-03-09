import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: const Text('Hồ sơ cá nhân'),
        backgroundColor: colors.backgroundColor,
        elevation: 0,
      ),
      body: const Center(child: Text('User Profile Screen - Coming Soon')),
    );
  }
}
