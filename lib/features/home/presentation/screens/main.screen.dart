import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/mixins/lifecycle_aware.mixin.dart';
import 'package:vnb_ban_hang/core/services/session_manager.dart';
import 'package:vnb_ban_hang/features/auth/presentation/screens/performance_user_profile.screen.dart';
import 'package:vnb_ban_hang/features/auth/presentation/screens/login_prompt.screen.dart';
import 'package:vnb_ban_hang/features/auth/presentation/view_model/auth.viewmodel.dart';
import 'package:vnb_ban_hang/features/home/presentation/screens/home.screen.dart';
import 'package:vnb_ban_hang/features/product/presentation/screens/product.screen.dart';
import 'package:vnb_ban_hang/features/video/presentation/screens/video.screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);

  // Base screens
  final List<Widget> _baseScreens = const [
    HomeScreen(),
    ProductScreen(),
    VideoScreen(),
  ];

  // Bottom nav items
  final List<BottomNavItem> _bottomNavItems = const [
    BottomNavItem(
      icon: Icons.home_outlined,
      activeIcon: Icons.home,
      label: 'Trang chủ',
    ),
    BottomNavItem(
      icon: Icons.shopping_bag_outlined,
      activeIcon: Icons.shopping_bag,
      label: 'Sản phẩm',
    ),
    BottomNavItem(
      icon: LineAwesomeIcons.tv_solid,
      activeIcon: LineAwesomeIcons.tv_solid,
      label: 'Video',
    ),
    // BottomNavItem(
    //   icon: Icons.notifications_outlined,
    //   activeIcon: Icons.notifications,
    //   label: 'Thông báo',
    // ),
    BottomNavItem(
      icon: Icons.person_outline,
      activeIcon: Icons.person,
      label: 'Tài khoản',
    ),
  ];

  @override
  void initState() {
    super.initState();

    // Listen to tab changes
    _currentIndex.addListener(() {
      // Tab change tracking can be added here if needed
    });

    // Initialize auth state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authViewModel = context.read<AuthViewModel>();
      authViewModel.initializeAuth().then((_) {
        // Auth initialization completed
      }).catchError((error) {
        // Handle auth initialization error
      });
    });
  }

  @override
  void dispose() {
    _currentIndex.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final paddingBottom = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      body: ValueListenableBuilder<int>(
        valueListenable: _currentIndex,
        builder: (context, selectedIndex, child) {
          return Consumer<AuthViewModel>(
            builder: (context, authViewModel, child) {
              if (selectedIndex == 4) {
                // Check authentication for profile tab
              }

              // Tạo dynamic screens với wrapper
              final screens = [
                _ScreenWrapper(
                  isActive: selectedIndex == 0,
                  child: _baseScreens[0],
                ), // HomeScreen
                _ScreenWrapper(
                  isActive: selectedIndex == 1,
                  child: _baseScreens[1],
                ), // ProductScreen
                _ScreenWrapper(
                  isActive: selectedIndex == 2,
                  child: _baseScreens[2],
                ), // VideoScreen
                // _ScreenWrapper(
                //   isActive: selectedIndex == 3,
                //   child: _baseScreens[3],
                // ), // NotificationScreen
                // Screen thứ 4: UserInfo nếu đã login, LoginPrompt nếu chưa
                _ScreenWrapper(
                  isActive: selectedIndex == 3,
                  child: SessionManager.instance.isLoggedIn
                      ? const PerformanceUserProfile()
                      : const LoginPromptScreen(),
                ),
              ];

              return IndexedStack(index: selectedIndex, children: screens);
            },
          );
        },
      ),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: _currentIndex,
        builder: (context, selectedIndex, child) {
          return Container(
            decoration: BoxDecoration(
              color: selectedIndex == 2
                  ? colors.itemColor
                  : colors.backgroundColor,
            ),
            child: Padding(
              // padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              padding: EdgeInsets.only(
                left: 8,
                right: 8,
                top: 4,
                bottom: math.max(0, paddingBottom - 8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: _bottomNavItems.asMap().entries.map((entry) {
                  final index = entry.key;
                  final item = entry.value;
                  final isSelected = selectedIndex == index;

                  return GestureDetector(
                    onTap: () => _currentIndex.value = index,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colors.themeColor.withOpacity(0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Column(
                          key: ValueKey(isSelected),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isSelected ? item.activeIcon : item.icon,
                              color: isSelected
                                  ? selectedIndex == 1
                                      ? colors.itemColor2
                                      : colors.themeColor
                                  : (selectedIndex == 2 && !isSelected)
                                      ? colors.backgroundColor
                                      : Colors.grey,
                              size: 24,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              item.label,
                              style: TextStyle(
                                color: isSelected
                                    ? (selectedIndex == 1
                                        ? colors.itemColor2
                                        : colors.themeColor)
                                    : (selectedIndex == 2 && !isSelected)
                                        ? colors.backgroundColor
                                        : Colors.grey,
                                fontSize: 8,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

// Wrapper để quản lý active state của từng screen
class _ScreenWrapper extends StatefulWidget {
  final Widget child;
  final bool isActive;

  const _ScreenWrapper({required this.child, required this.isActive});

  @override
  State<_ScreenWrapper> createState() => _ScreenWrapperState();
}

class _ScreenWrapperState extends State<_ScreenWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true; // Giữ state khi chuyển tab

  @override
  void initState() {
    super.initState();
    print(
      '[ScreenWrapper] initState: ${widget.child.runtimeType}, isActive: ${widget.isActive}',
    );
  }

  @override
  void didUpdateWidget(_ScreenWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Detect khi trang chuyển từ active sang inactive hoặc ngược lại
    if (oldWidget.isActive != widget.isActive) {
      print(
        '[ScreenWrapper] didUpdateWidget: ${widget.child.runtimeType} - ${oldWidget.isActive} -> ${widget.isActive}',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return LifecycleNotifier(isActive: widget.isActive, child: widget.child);
  }
}

class BottomNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
  });
}
