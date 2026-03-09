import 'package:flutter/material.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class PolicyBanner extends StatelessWidget {
  const PolicyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: Colors.grey.shade200,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LineAwesomeIcons.comment_dots_solid,
            color: colors.themeColor,
            size: 15,
          ),
          const SizedBox(width: 8),
          Text(
            "100% phản hồi trong vòng 24 giờ",
            style: TextStyle(color: colors.itemColor, fontSize: 8),
          ),
          const Spacer(),
          Icon(
            LineAwesomeIcons.truck_solid,
            color: colors.themeColor,
            size: 15,
          ),
          const SizedBox(width: 8),
          Text(
            "80% vận chuyển trong vòng 24 giờ",
            style: TextStyle(color: colors.itemColor, fontSize: 8),
          ),
        ],
      ),
    );
  }
}
