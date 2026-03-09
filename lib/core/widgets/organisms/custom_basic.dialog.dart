import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';

class CustomBasicDialog extends StatelessWidget {
  final String? title;
  final String? description;
  final String? actionText;
  final String? cancelText;
  final Function()? onActionPressed;
  final Function()? onCancelPressed;
  const CustomBasicDialog({
    super.key,
    this.title,
    this.description,
    this.actionText,
    this.cancelText,
    this.onActionPressed,
    this.onCancelPressed,
  });

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;
    return AlertDialog(
      backgroundColor: colors.backgroundColor,
      title: Row(
        children: [
          Image.asset("assets/icons/black_logo.png", height: 40, width: 40),
          const SizedBox(width: 15),
          Text(
            title ?? "Shop VNB",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      content: Text(description ?? "Shop VNB - Nơi mua sắm tin cậy"),
      actions: [
        TextButton(
          onPressed: () {
            if (onCancelPressed != null) {
              onCancelPressed!();
            }

            Navigator.pop(context);
          },
          child: Text(
            cancelText ?? 'Huỷ',
            style: TextStyle(color: colors.themeColor),
          ),
        ),
        TextButton(
          style: ButtonStyle(
            shape: WidgetStateProperty.all(
              RoundedRectangleBorder(
                side: BorderSide(color: colors.notPriorityColor),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          onPressed: () async {
            if (onActionPressed != null) {
              await onActionPressed!();
            }

            Navigator.pop(context);
          },
          child: Text(
            actionText ?? "Đồng ý",
            style: TextStyle(color: colors.notPriorityColor),
          ),
        ),
      ],
    );
  }
}
