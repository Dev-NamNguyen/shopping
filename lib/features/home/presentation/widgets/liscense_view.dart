import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';

class LiscenseView extends StatelessWidget {
  const LiscenseView({super.key});

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;
    return GridView.count(
      shrinkWrap: true,
      primary: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.6,
      crossAxisSpacing: 5,
      mainAxisSpacing: 5,
      crossAxisCount: 2,
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 1,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.network(
                  "https://cdn.shopvnb.com/themes/images/policy_image_2.svg",
                  height: 25,
                  width: 25,
                  color: colors.themeColor,
                ),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(color: colors.themeColor, fontSize: 12),
                    children: const [
                      TextSpan(text: "Vận chuyển "),
                      TextSpan(
                        text: "TOÀN QUỐC",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Thanh toán khi nhận",
                  style: TextStyle(fontSize: 12, color: colors.themeColor),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 1,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.network(
                  "https://cdn.shopvnb.com/themes/images/policy_image_1.svg",
                  color: colors.themeColor,
                  height: 25,
                  width: 25,
                ),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(color: colors.themeColor, fontSize: 12),
                    children: const [
                      TextSpan(
                        text: "Bảo đảm chất lượng",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                // const SizedBox(height: 4),
                // Text(
                //   "Sản phẩm bảo đảm chất lượng",
                //   style: TextStyle(fontSize: 12, color: colors.themeColor),
                //   textAlign: TextAlign.center,
                // ),
              ],
            ),
          ),
        ),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 1,
          child: Container(
            width: 180,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.network(
                  "https://cdn.shopvnb.com/themes/images/thanh_toan.svg",
                  color: colors.themeColor,
                  height: 25,
                  width: 25,
                ),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(color: colors.themeColor, fontSize: 12),
                    children: const [
                      TextSpan(text: "Tiến hành "),
                      TextSpan(
                        text: "THANH TOÁN",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                RichText(
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(color: colors.themeColor, fontSize: 12),
                    children: const [
                      TextSpan(text: "nhiều "),
                      TextSpan(
                        text: "PHƯƠNG THỨC",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 1,
          child: Container(
            width: 180,
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvgPicture.network(
                  "https://cdn.shopvnb.com/themes/images/doi_san_pham.svg",
                  height: 25,
                  width: 25,
                  color: colors.themeColor,
                ),
                const SizedBox(height: 8),
                RichText(
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    style: TextStyle(color: colors.themeColor, fontSize: 12),
                    children: const [
                      TextSpan(
                        text: "Đổi sản phầm mới ",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "nếu sản phẩm lỗi",
                  style: TextStyle(fontSize: 12, color: colors.themeColor),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
