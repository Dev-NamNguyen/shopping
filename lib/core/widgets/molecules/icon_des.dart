import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class IconDescription extends StatelessWidget {
  final String? description;
  final IconData? icon;
  final Color? color;
  final Function()? onPressed;
  const IconDescription({
    super.key,
    this.description,
    this.icon,
    this.color,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    return GestureDetector(
      onTap: () {
        if (onPressed != null) {
          onPressed!();
        }
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Icon(icon ?? Icons.info, color: color ?? colors.primaryColor),
          // const SizedBox(width: 1),
          Text(
            description ?? 'IS',
            style: TextStyle(color: color ?? colors.primaryColor, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
