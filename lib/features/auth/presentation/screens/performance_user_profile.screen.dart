import 'package:flutter/material.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/show_dialog.utils.dart';
import 'package:vnb_ban_hang/core/utils/zalo.dart';
import 'package:vnb_ban_hang/features/auth/presentation/screens/user_account_detail.screen.dart';
import 'package:vnb_ban_hang/features/auth/presentation/view_model/auth.viewmodel.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/cart/presentation/screens/show_room_cart.screen.dart';
import 'package:vnb_ban_hang/features/cart/presentation/widgets/order_flan.widget.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart';

class PerformanceUserProfile extends StatefulWidget {
  const PerformanceUserProfile({super.key});

  @override
  State<PerformanceUserProfile> createState() => _PerformanceUserProfileState();
}

class _PerformanceUserProfileState extends State<PerformanceUserProfile> {
  // Show a bottom sheet prompting login or continue as guest
  void _showGuestSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final colors = context.resources.colors;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.lock_outline, color: colors.themeColor),
                  const SizedBox(width: 8),
                  const Text(
                    'Bạn đang ở chế độ Khách',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Đăng nhập để xem lịch sử đơn hàng, quản lý yêu thích, đánh giá và sử dụng voucher.',
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                    Navigator.pushNamed(context, RouteNames.auth);
                  },
                  child: const Text('Đăng nhập / Đăng ký'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Tiếp tục với tư cách khách'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _navigateOrRequireAuth({
    required bool isGuest,
    required VoidCallback onAllowed,
  }) {
    if (isGuest) {
      _showGuestSheet();
    } else {
      onAllowed();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    final paddingTop = MediaQuery.of(context).padding.top;
    final authVM = context.watch<AuthViewModel>();
    final bool isGuest = !authVM.isAuthenticated;
    final String displayName = isGuest ? 'Khách' : (authVM.userDisplayName);

    return Container(
      color: Colors.grey.shade100,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            color: Colors.grey.shade100,
            child: Stack(
              children: [
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  bottom: paddingTop - 20,
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.themeColor,
                      boxShadow: const [
                        BoxShadow(
                          color: Colors.black38,
                          blurRadius: 5,
                          offset: Offset(0, 3),
                        ),
                      ],
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(10),
                        bottomRight: Radius.circular(10),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.only(
                    top: paddingTop,
                    left: 25,
                    right: 25,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ValueListenableBuilder<List<CartModel>>(
                            valueListenable: CartManager().cartItems,
                            builder: (context, cartItems, child) {
                              return IconButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ShowRoomCartScreen(),
                                    ),
                                  );
                                },
                                icon: Badge(
                                  backgroundColor: colors.itemColor2,
                                  isLabelVisible: cartItems.isNotEmpty,
                                  textStyle: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                  ),
                                  label: Text(
                                    '${CartManager().getTotalQuantity()}',
                                  ),
                                  child: Icon(
                                    Icons.shopping_cart_outlined,
                                    color: colors.backgroundColor,
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              _navigateOrRequireAuth(
                                isGuest: isGuest,
                                onAllowed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const UserAccountDetailScreen(
                                        name: 'Nam Nguyễn',
                                        phone: '085812345678',
                                        email: 'namnguyen@gmail.com',
                                        avatarUrl: 'assets/jpgs/avatar.jpg',
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            icon: const Icon(Icons.settings_outlined),
                            color: Colors.white,
                          ),
                          IconButton(
                            onPressed: () {
                              if (isGuest) {
                                Navigator.pushNamed(context, RouteNames.auth);
                              } else {
                                showAlertDialog(
                                  context: context,
                                  title: "Đăng xuất",
                                  content:
                                      "Bạn có chắc chắn muốn đăng xuất khỏi tài khoản?",
                                  actionText: "Đăng xuất",
                                  onActionPressed: () async {
                                    await authVM.logout();
                                  },
                                );
                              }
                            },
                            icon: Icon(isGuest ? Icons.login : Icons.logout),
                            color: Colors.white,
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              _navigateOrRequireAuth(
                                isGuest: isGuest,
                                onAllowed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const UserAccountDetailScreen(
                                        name: 'Nam Nguyễn',
                                        phone: '085812345678',
                                        email: 'namnguyen@gmail.com',
                                        avatarUrl: 'assets/jpgs/avatar.jpg',
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: ClipOval(
                              child: isGuest
                                  ? Container(
                                      width: 55,
                                      height: 55,
                                      color: Colors.white,
                                      child: Icon(
                                        Icons.person,
                                        color: colors.themeColor,
                                        size: 30,
                                      ),
                                    )
                                  : Image.asset(
                                      'assets/jpgs/avatar.jpg',
                                      width: 55,
                                      height: 55,
                                      fit: BoxFit.cover,
                                      errorBuilder:
                                          (context, error, stackTrace) {
                                        return Container(
                                          color: Colors.white,
                                          child: Icon(
                                            Icons.person,
                                            color: colors.themeColor,
                                            size: 30,
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                displayName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  isGuest
                                      ? 'Chế độ Khách'
                                      : 'Thành viên từ 2023',
                                  style: TextStyle(
                                    color: colors.themeColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      const OrderPlanWidget(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                const SizedBox(height: 24),
                const Text(
                  'HOẠT ĐỘNG CỦA TÔI',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                _buildMenuItem(
                  LineAwesomeIcons.exchange_alt_solid,
                  'Lịch sử mua hàng',
                  onTap: () {
                    _navigateOrRequireAuth(
                      isGuest: isGuest,
                      onAllowed: () {
                        Navigator.pushNamed(
                          context,
                          RouteNames.transactionHistory,
                          arguments: {'tab': OrderStatus.baokim.value},
                        );
                      },
                    );
                  },
                ),
                _buildMenuItem(
                  LineAwesomeIcons.heart_solid,
                  'Yêu thích',
                  onTap: () {
                    _navigateOrRequireAuth(
                      isGuest: isGuest,
                      onAllowed: () {
                        Navigator.pushNamed(context, RouteNames.wishlist);
                      },
                    );
                  },
                ),
                _buildMenuItem(
                  LineAwesomeIcons.star_solid,
                  'Đánh giá',
                  onTap: () {
                    _navigateOrRequireAuth(
                      isGuest: isGuest,
                      onAllowed: () {
                        Navigator.pushNamed(context, RouteNames.rating);
                      },
                    );
                  },
                ),
                // _buildMenuItem(
                //   LineAwesomeIcons.clock_solid,
                //   'Sản phẩm đã xem',
                //   onTap: () {
                //     Navigator.pushNamed(context, '/last-seen-product');
                //   },
                // ),
                _buildMenuItem(
                  LineAwesomeIcons.ticket_alt_solid,
                  'Voucher của tôi',
                  onTap: () {
                    _navigateOrRequireAuth(
                      isGuest: isGuest,
                      onAllowed: () {
                        Navigator.pushNamed(context, RouteNames.myVoucher);
                      },
                    );
                  },
                ),
                const SizedBox(height: 32),
                const Text(
                  'KHÁC',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),
                // _buildMenuItem(
                //   LineAwesomeIcons.comments_solid,
                //   'Chat với CSKH',
                //   onTap: () {
                //     Navigator.pushNamed(context, '/chat-cskh');
                //   },
                // ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () async {
                      await openZalo(context, mounted);
                    },
                    child: Row(
                      children: [
                        Image.network(
                          "https://iconlogovector.com/uploads/images/2024/11/sm-672c066b31fd3-Zalo.webp",
                          width: 24,
                          height: 24,
                        ),
                        const SizedBox(width: 16),
                        const Text(
                          'Chat với CSKH',
                          style: TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // _buildMenuItem(
                //   LineAwesomeIcons.question_circle_solid,
                //   'Trung tâm trợ giúp',
                //   onTap: () {
                //     Navigator.pushNamed(context, '/help-center');
                //   },
                // ),
                _buildMenuItem(
                  LineAwesomeIcons.info_circle_solid,
                  'Thông tin',
                  onTap: () {
                    Navigator.pushNamed(context, RouteNames.companyInfo);
                  },
                ),
                // _buildMenuItem(
                //   LineAwesomeIcons.mobile_alt_solid,
                //   'Về ứng dụng',
                //   onTap: () {
                //     Navigator.pushNamed(context, '/about-app');
                //   },
                // ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(IconData icon, String title, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, size: 24, color: Colors.black54),
            const SizedBox(width: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black87,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
