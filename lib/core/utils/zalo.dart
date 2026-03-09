import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> openZalo(BuildContext context, bool mounted) async {
  // Thông tin Zalo (thay đổi theo thông tin thực tế)
  const zaloPhone = '1508542797363030852'; // Số điện thoại Zalo của shop
  const zaloMessage = 'Xin chào! Tôi muốn tư vấn về sản phẩm.';

  // URL schemes để mở Zalo
  final zaloAppUrl =
      'zalo://conversation?phone=$zaloPhone&message=${Uri.encodeComponent(zaloMessage)}';
  final zaloWebUrl = 'https://zalo.me/$zaloPhone';

  try {
    // Thử mở app Zalo trước
    if (await canLaunchUrl(Uri.parse(zaloAppUrl))) {
      await launchUrl(Uri.parse(zaloAppUrl));
    } else if (await canLaunchUrl(Uri.parse(zaloWebUrl))) {
      // Nếu không có app thì mở web
      await launchUrl(
        Uri.parse(zaloWebUrl),
        mode: LaunchMode.externalApplication,
      );
    } else {
      // Fallback: Hiển thị thông báo
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Không thể mở Zalo. Vui lòng liên hệ: $zaloPhone'),
            backgroundColor: Color(0xFF0068FF),
            action: SnackBarAction(
              label: 'Copy SĐT',
              textColor: Colors.white,
              onPressed: () {
                // Copy số điện thoại (cần thêm clipboard package nếu muốn)
              },
            ),
          ),
        );
      }
    }
  } catch (e) {
    print('Error opening Zalo: $e');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Có lỗi xảy ra. Vui lòng thử lại sau.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
