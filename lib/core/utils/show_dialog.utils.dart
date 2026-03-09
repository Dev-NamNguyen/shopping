import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/widgets/organisms/custom_basic.dialog.dart';

void showAlertDialog({
  required BuildContext context,
  required title,
  required content,
  Function()? onActionPressed,
  Function()? onCancelPressed,
  String actionText = 'Đồng ý',
  String cancelText = 'Thoát',
}) {
  showDialog(
    context: context,
    builder: (context) {
      return CustomBasicDialog(
        title: title,
        description: content,
        actionText: actionText,
        cancelText: cancelText,
        onActionPressed: onActionPressed ?? () => Navigator.pop(context),
        onCancelPressed: onCancelPressed ?? () => {},
      );
    },
  );
}

void showErrorDialog({required BuildContext context, required String message}) {
  showAlertDialog(
    context: context,
    title: 'Lỗi',
    content: message,
    actionText: 'OK',
    onActionPressed: () => {},
  );
}

void showLoadingDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return Center(child: CircularProgressIndicator());
    },
  );
}

void hideLoadingDialog(BuildContext context) {
  if (Navigator.canPop(context)) {
    Navigator.pop(context);
  }
}
