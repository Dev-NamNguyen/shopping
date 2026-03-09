import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/theme.button.dart';
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';

class PaymentInfoAction extends StatelessWidget {
  final TotalCart infoTotalCart;
  final bool isLoading;
  final Function()? onPayment;
  const PaymentInfoAction({
    super.key,
    required this.infoTotalCart,
    this.isLoading = false,
    required this.onPayment,
  });

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                convertValueToVND(infoTotalCart.totalPrice),
                style: TextStyle(
                  color: colors.themeColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Phí vận chuyển: ${convertValueToVND(infoTotalCart.shippingFee)}',
                style: const TextStyle(fontSize: 12),
              ),
              Text(
                'Tiết kiệm: ${convertValueToVND(infoTotalCart.totalDiscountValue)}',
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Container(
              alignment: Alignment.topRight,
              height: 50,
              child: ThemeButton(
                isDisabled: infoTotalCart.quantity <= 0 ? true : false,
                type: ThemeButtonType.medium,
                title: "Thanh toán (${infoTotalCart.quantity})",
                onPressed: onPayment,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
