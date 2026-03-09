import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class InstallmentPromotionWidget extends StatelessWidget {
  const InstallmentPromotionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 400;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      insetPadding:
          const EdgeInsets.all(16), // Giảm padding để có thêm không gian
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85, // Tăng thêm 5%
          minWidth:
              isSmallScreen ? 300 : 360, // Điều chỉnh lại kích thước tối thiểu
          maxWidth: 480, // Giảm bớt maxWidth
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20), // Giảm padding bên trong
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      // Sử dụng Flexible cho tiêu đề dài
                      child: Text(
                        'Ưu đãi trả góp',
                        style: TextStyle(
                          fontSize: 22, // Giảm kích thước font
                          fontWeight: FontWeight.w800,
                          color: Colors.grey[900],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close,
                          size: 22,
                          color: Colors.grey[600]), // Giảm kích thước icon
                      onPressed: () => Navigator.of(context).pop(),
                      splashRadius: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Lựa chọn phương thức thanh toán phù hợp với bạn',
                  style: TextStyle(
                    fontSize: 14, // Giảm kích thước font
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 20),
                _buildPromotionCards(isSmallScreen, context),
                const SizedBox(height: 24),
                _buildSpecialOfferSection(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPromotionCards(bool isSmallScreen, BuildContext context) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isSmallScreen ? 2 : 3,
      mainAxisSpacing: 12, // Giảm khoảng cách
      crossAxisSpacing: 12, // Giảm khoảng cách
      childAspectRatio: isSmallScreen ? 0.9 : 1.0, // Điều chỉnh tỷ lệ
      padding: const EdgeInsets.symmetric(horizontal: 4), // Thêm padding ngang
      children: [
        _buildModernCard(
          context,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF4D4D), Color(0xFFE90707)],
          ),
          icon: Icons.credit_card,
          iconSize: 28, // Giảm kích thước icon
          title: 'Thanh toán thẻ',
          subtitle: 'Visa, Master, JCB',
          isWhiteText: true,
          titleFontSize: 14, // Giảm kích thước font
        ),
        _buildModernCard(
          context,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF4DA6FF), Color(0xFF288AD6)],
          ),
          icon: Icons.payment,
          iconSize: 28,
          title: 'Trả góp thẻ',
          subtitle: 'Visa, Master, JCB',
          isWhiteText: true,
          titleFontSize: 14,
        ),
        _buildModernCard(
          context,
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFF176), Color(0xFFF1EB1F)],
          ),
          iconSize: 28,
          title: 'Mua trả sau',
          titleStyle: TextStyle(
            color: const Color(0xFF235D97),
            fontWeight: FontWeight.bold,
            fontSize: 14, // Giảm kích thước font
          ),
          subtitleWidget: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.network(
                'https://pc.baokim.vn/platform/img/home-paylater-ngang-small.svg',
                height: 18, // Giảm kích thước
                placeholderBuilder: (context) => Container(
                  width: 18,
                  height: 18,
                  color: Colors.grey[200],
                ),
              ),
              const SizedBox(width: 4), // Giảm khoảng cách
              SvgPicture.network(
                'https://pc.baokim.vn/platform/img/icon-muadee.svg',
                height: 18,
                placeholderBuilder: (context) => Container(
                  width: 18,
                  height: 18,
                  color: Colors.grey[200],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildModernCard(
    BuildContext context, {
    required Gradient gradient,
    IconData? icon,
    double iconSize = 32,
    String? title,
    String? subtitle,
    Widget? subtitleWidget,
    TextStyle? titleStyle,
    double titleFontSize = 15,
    bool isWhiteText = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {},
        child: Container(
          constraints:
              const BoxConstraints(minHeight: 100), // Đặt chiều cao tối thiểu
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8, // Giảm blur
                offset: const Offset(0, 3), // Giảm offset
              ),
            ],
          ),
          padding: const EdgeInsets.all(12), // Giảm padding
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null)
                Icon(
                  icon,
                  size: iconSize,
                  color: isWhiteText ? Colors.white : const Color(0xFF235D97),
                ),
              if (icon != null) const SizedBox(height: 6), // Giảm khoảng cách
              if (title != null)
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 4), // Thêm padding ngang
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: titleStyle ??
                        TextStyle(
                          color: isWhiteText
                              ? Colors.white
                              : const Color(0xFF235D97),
                          fontWeight: FontWeight.bold,
                          fontSize: titleFontSize,
                        ),
                    maxLines: 2, // Giới hạn số dòng
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              const SizedBox(height: 4),
              if (subtitleWidget != null)
                subtitleWidget
              else if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isWhiteText
                          ? Colors.white.withOpacity(0.9)
                          : const Color(0xFF235D97),
                      fontSize: 12, // Giảm kích thước font
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecialOfferSection(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue.shade50, Colors.blue.shade100],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.shade200.withOpacity(0.2),
            blurRadius: 6, // Giảm blur
            offset: const Offset(0, 3), // Giảm offset
          ),
        ],
      ),
      padding: const EdgeInsets.all(16), // Giảm padding
      margin: const EdgeInsets.only(bottom: 8), // Thêm margin dưới
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  'Ưu đãi đặc biệt',
                  style: TextStyle(
                    fontSize: 16, // Giảm kích thước font
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade900,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8), // Giảm khoảng cách
              SvgPicture.network(
                'https://pc.baokim.vn/platform/img/home-paylater-ngang-small.svg',
                height: 20, // Giảm kích thước
                placeholderBuilder: (context) => Container(
                  width: 20,
                  height: 20,
                  color: Colors.grey[200],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10), // Giảm padding
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.7),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(5), // Giảm padding
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.network(
                    'https://pc.baokim.vn/platform/img/home-paylater-ngang-small.svg',
                    width: 20, // Giảm kích thước
                    placeholderBuilder: (context) => Container(
                      width: 20,
                      height: 20,
                      color: Colors.grey[200],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Giảm 5% tối đa 80k cho đơn hàng từ 0 đồng',
                        style: TextStyle(
                          fontSize: 14, // Giảm kích thước font
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Áp dụng cho khách hàng mới lần đầu sử dụng',
                        style: TextStyle(
                          fontSize: 12, // Giảm kích thước font
                          color: Colors.grey[800],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4), // Giảm padding
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFFF7043), Color(0xFFFF5252)],
                          ),
                          borderRadius:
                              BorderRadius.circular(16), // Giảm border radius
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.local_fire_department,
                                size: 14,
                                color: Colors.white), // Giảm kích thước icon
                            SizedBox(width: 4),
                            Text(
                              'SIÊU ƯU ĐÃI',
                              style: TextStyle(
                                fontSize: 11, // Giảm kích thước font
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Column(
              children: [
                Text(
                  'Hợp tác cùng',
                  style: TextStyle(
                    fontSize: 12, // Giảm kích thước font
                    color: Colors.blue.shade800,
                  ),
                ),
                const SizedBox(height: 4),
                SvgPicture.network(
                  'https://pc.baokim.vn/platform/img/bk-logo-promotion.svg',
                  height: 20, // Giảm kích thước
                  placeholderBuilder: (context) => Container(
                    width: 20,
                    height: 20,
                    color: Colors.grey[200],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
