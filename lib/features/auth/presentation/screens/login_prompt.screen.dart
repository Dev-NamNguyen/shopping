import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';

class LoginPromptScreen extends StatefulWidget {
  final VoidCallback? onLoginSuccess;

  const LoginPromptScreen({super.key, this.onLoginSuccess});

  @override
  State<LoginPromptScreen> createState() => _LoginPromptScreenState();
}

class _LoginPromptScreenState extends State<LoginPromptScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: MediaQuery.of(context).size.height -
                  MediaQuery.of(context).padding.top -
                  MediaQuery.of(context).padding.bottom -
                  48,
            ),
            child: IntrinsicHeight(
              child: Column(
                children: [
                  // Header spacer
                  const SizedBox(height: 40),

                  // Main illustration/icon
                  FadeInDown(
                    duration: const Duration(milliseconds: 800),
                    child: Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            context.resources.colors.themeColor.withOpacity(
                              0.1,
                            ),
                            context.resources.colors.themeColor.withOpacity(
                              0.05,
                            ),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(50),
                      ),
                      child: Icon(
                        Icons.person_outline_rounded,
                        size: 50,
                        color: context.resources.colors.themeColor,
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Title
                  FadeInUp(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      'Chào mừng bạn!',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Subtitle
                  FadeInUp(
                    delay: const Duration(milliseconds: 400),
                    child: Text(
                      'Đăng nhập để trải nghiệm đầy đủ các tính năng của VNB Shop',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Benefits list
                  FadeInUp(
                    delay: const Duration(milliseconds: 600),
                    child: Column(
                      children: [
                        _buildBenefitItem(
                          Icons.shopping_cart_outlined,
                          'Quản lý giỏ hàng',
                          'Lưu trữ và theo dõi sản phẩm yêu thích',
                        ),
                        const SizedBox(height: 16),
                        _buildBenefitItem(
                          Icons.history_rounded,
                          'Lịch sử đơn hàng',
                          'Xem và theo dõi tình trạng đơn hàng',
                        ),
                        const SizedBox(height: 16),
                        _buildBenefitItem(
                          Icons.card_giftcard_outlined,
                          'Ưu đãi độc quyền',
                          'Nhận voucher và khuyến mãi đặc biệt',
                        ),
                      ],
                    ),
                  ),

                  // const Spacer(),

                  // Minimum spacing before buttons
                  const SizedBox(height: 32),

                  // Login button
                  FadeInUp(
                    delay: const Duration(milliseconds: 800),
                    child: Container(
                      width: double.infinity,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                          colors: [
                            context.resources.colors.themeColor,
                            context.resources.colors.themeColor.withOpacity(
                              0.8,
                            ),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: context.resources.colors.themeColor
                                .withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () async {
                            await Navigator.pushNamed(context, RouteNames.auth);
                            if (widget.onLoginSuccess != null) {
                              widget.onLoginSuccess!();
                            }
                          },
                          child: Container(
                            alignment: Alignment.center,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.login_rounded,
                                  color:
                                      context.resources.colors.backgroundColor,
                                  size: 22,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Đăng nhập ngay',
                                  style: TextStyle(
                                    color: context
                                        .resources.colors.backgroundColor,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Guest order lookup button (no login required)
                  FadeInUp(
                    delay: const Duration(milliseconds: 900),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: context.resources.colors.themeColor,
                            width: 1.2,
                          ),
                          foregroundColor: context.resources.colors.themeColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(
                            context,
                            RouteNames.guestOrderLookup,
                          );
                        },
                        icon: const Icon(Icons.search_rounded),
                        label: const Text('Tra cứu đơn hàng (khách)'),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Guest order lookup button (no login required)
                  FadeInUp(
                    delay: const Duration(milliseconds: 900),
                    child: SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: context.resources.colors.themeColor,
                            width: 1.2,
                          ),
                          foregroundColor: context.resources.colors.themeColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        onPressed: () {
                          Navigator.pushNamed(context, "/lookup_warranty");
                        },
                        icon: const Icon(Icons.search_rounded),
                        label: const Text('Tra cứu bảo hành (khách)'),
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  // // Guest mode button
                  // FadeInUp(
                  //   delay: const Duration(milliseconds: 1000),
                  //   child: TextButton(
                  //     onPressed: () {
                  //       // Handle guest mode navigation
                  //       ScaffoldMessenger.of(context).showSnackBar(
                  //         SnackBar(
                  //           content:
                  //               const Text('Chế độ khách sẽ sớm được hỗ trợ'),
                  //           backgroundColor:
                  //               context.resources.colors.themeColor,
                  //           behavior: SnackBarBehavior.floating,
                  //           shape: RoundedRectangleBorder(
                  //             borderRadius: BorderRadius.circular(10),
                  //           ),
                  //         ),
                  //       );
                  //     },
                  //     child: Text(
                  //       'Tiếp tục với tư cách khách',
                  //       style: TextStyle(
                  //         color: context.resources.colors.themeColor,
                  //         fontSize: 15,
                  //         fontWeight: FontWeight.w500,
                  //       ),
                  //     ),
                  //   ),
                  // ),

                  // const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBenefitItem(IconData icon, String title, String description) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: context.resources.colors.themeColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: context.resources.colors.themeColor,
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey.shade800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
