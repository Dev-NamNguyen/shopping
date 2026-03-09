import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/utils/show_dialog.utils.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/core/widgets/molecules/add_bar.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';

class CartItemWidget extends StatefulWidget {
  final CartModel cartInfo;
  final Function() addCallback;
  final Function() subCallback;
  final Function()? dismissCallback;
  final bool isCaculating;
  final bool isSelected;
  final bool isDisabledChoose;
  final Function(bool, double)? onSelected;

  const CartItemWidget({
    super.key,
    required this.cartInfo,
    required this.addCallback,
    required this.subCallback,
    this.dismissCallback,
    this.isCaculating = false,
    this.isSelected = false,
    this.onSelected,
    this.isDisabledChoose = false,
  });

  @override
  State<CartItemWidget> createState() => _CartItemWidgetState();
}

class _CartItemWidgetState extends State<CartItemWidget>
    with SingleTickerProviderStateMixin {
  SlidableController? dismissController;
  ValueNotifier? valueCountItem;
  CartModel? _valueCartItem;
  bool _isSeleted = false;

  double get finalPaymentCart {
    if (valueCountItem == null) return 0.0;
    if (valueCountItem!.value <= 0) return 0.0;
    if (_valueCartItem == null) return 0.0;
    if (_valueCartItem!.totalPrice <= 0) return 0.0;
    if (_valueCartItem!.price <= 0) return 0.0;
    if (_valueCartItem!.discount <= 0) return 0.0;
    if (_valueCartItem!.quantity <= 0) return 0.0;
    if (_valueCartItem!.totalPrice < _valueCartItem!.price) {
      return _valueCartItem!.totalPrice * valueCountItem!.value.toDouble();
    }
    if (_valueCartItem!.totalPrice > _valueCartItem!.price) {
      return (_valueCartItem!.totalPrice -
              (_valueCartItem!.totalPrice * _valueCartItem!.discount / 100)) *
          valueCountItem!.value.toDouble();
    }
    // Trả về giá trị của valueCountItem nếu không có điều kiện nào khác
    return valueCountItem?.value.toDouble() ?? 0.0;
  }

  addItem() {
    return () {
      valueCountItem!.value++;
      widget.addCallback();
    };
  }

  subItem() {
    return () {
      valueCountItem!.value--;
      widget.subCallback();
    };
  }

  @override
  void initState() {
    super.initState();
    dismissController = SlidableController(this);
    _valueCartItem = widget.cartInfo;
    _isSeleted = widget.isSelected;
    valueCountItem = ValueNotifier<int>(_valueCartItem!.quantity);
  }

  @override
  void dispose() {
    super.dispose();
    dismissController?.dispose();
    valueCountItem?.dispose();
    valueCountItem = null;
    dismissController = null;
  }

  @override
  void didUpdateWidget(covariant CartItemWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cartInfo != _valueCartItem) {
      _valueCartItem = widget.cartInfo;
      valueCountItem?.value = _valueCartItem!.quantity;
    }

    if (widget.isSelected != _isSeleted) {
      _isSeleted = widget.isSelected;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Slidable(
      controller: dismissController,
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            borderRadius: BorderRadius.circular(8),
            padding: const EdgeInsets.only(right: 8),
            onPressed: (context) {
              showAlertDialog(
                context: context,
                title: "Xoá sản phẩm",
                content: "Bạn có chắc muốn xoá sản phẩm này khỏi giỏ hàng?",
                onActionPressed: () {
                  if (widget.dismissCallback != null) {
                    widget.dismissCallback!();
                  }
                },
                onCancelPressed: () {},
              );
            },
            backgroundColor: context.resources.colors.themeColor.withOpacity(
              0.05,
            ),
            foregroundColor: context.resources.colors.delete,
            icon: Icons.delete,
            label: "Xoá",
          ),
        ],
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 4,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Checkbox(
                        visualDensity: const VisualDensity(
                          horizontal: -4,
                          vertical: -4,
                        ),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        value: _isSeleted,
                        onChanged: !widget.isDisabledChoose
                            ? (value) {
                                setState(() {
                                  _isSeleted = value ?? false;
                                });

                                widget.onSelected?.call(
                                  _isSeleted,
                                  finalPaymentCart,
                                );
                              }
                            : null,
                      ),
                      Image.network(
                        widget.cartInfo.imageUrl,
                        width: 60,
                        height: 60,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              widget.cartInfo.name,
                              style: const TextStyle(fontSize: 14),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder:
                                  (Widget child, Animation<double> animation) {
                                return AnimatedBuilder(
                                  animation: animation,
                                  child: child,
                                  builder: (context, child) {
                                    final isShowingFrontSide =
                                        animation.value < 0.5;
                                    if (isShowingFrontSide) {
                                      return Transform(
                                        alignment: FractionalOffset.center,
                                        transform: Matrix4.identity()
                                          ..setEntry(3, 2, 0.001)
                                          ..rotateY(
                                            animation.value * math.pi,
                                          ),
                                        child: child,
                                      );
                                    } else {
                                      return Transform(
                                        alignment: FractionalOffset.center,
                                        transform: Matrix4.identity()
                                          ..setEntry(3, 2, 0.001)
                                          ..rotateY(
                                            (1 - animation.value) * math.pi,
                                          ),
                                        child: child,
                                      );
                                    }
                                  },
                                );
                              },
                              child: Text(
                                widget.cartInfo.variation,
                                key: ValueKey(widget.cartInfo.variation),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  convertValueToVND(widget.cartInfo.price),
                                  style: TextStyle(
                                    color: context.resources.colors.themeColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  convertValueToVND(widget.cartInfo.oldPrice),
                                  style: const TextStyle(
                                    decoration: TextDecoration.lineThrough,
                                    color: Colors.grey,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '-${widget.cartInfo.discount.toInt()}%',
                                  style: TextStyle(
                                    color: context.resources.colors.themeColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  // AddBar ở hàng riêng biệt
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      ValueListenableBuilder(
                        valueListenable: valueCountItem!,
                        builder: (context, value, child) => AddBar(
                          value: value,
                          addItem: () {
                            widget.addCallback();
                            valueCountItem!.value++;
                          },
                          removeItem: () {
                            widget.subCallback();
                            if (valueCountItem!.value > 1) {
                              valueCountItem!.value--;
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Divider(),
            // if (widget.cartInfo.note != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.cartInfo.note ?? "Note: No note",
                    style: TextStyle(
                      color: context.resources.colors.themeColor,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
