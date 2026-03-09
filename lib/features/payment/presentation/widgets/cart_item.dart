import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/utils/show_dialog.utils.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/core/widgets/molecules/add_bar.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';

class CartItem extends StatefulWidget {
  final CartModel cartInfo;
  final Function(double) addCallback;
  final Function(double) subCallback;
  final Function()? dismissCallback;
  final bool isCaculating;
  final bool isSelected;
  final bool isDisabledChoose;
  final Function(bool, double)? onSelected;

  const CartItem({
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
  State<CartItem> createState() => _CartItemState();
}

class _CartItemState extends State<CartItem>
    with SingleTickerProviderStateMixin {
  SlidableController? dismissController;
  ValueNotifier? valueCountItem;
  CartModel? _valueCartItem;
  bool _isSeleted = false;

  addItem() {
    return () {
      valueCountItem!.value++;
      widget.addCallback(finalPaymentCart);
    };
  }

  subItem() {
    return () {
      valueCountItem!.value--;
      widget.subCallback(finalPaymentCart);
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

  @override
  void dispose() {
    super.dispose();
    dismissController?.dispose();
    valueCountItem?.dispose();
    valueCountItem = null;
    dismissController = null;
  }

  @override
  void didUpdateWidget(covariant CartItem oldWidget) {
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
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: context.resources.colors.themeColor.withOpacity(0.6),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(8),
                  topRight: Radius.circular(8),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Row(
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
                    child: Stack(
                      children: [
                        // Nội dung chính
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.cartInfo.name,
                              style: const TextStyle(fontSize: 14),
                            ),
                            Center(
                              child: AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (
                                  Widget child,
                                  Animation<double> animation,
                                ) {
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
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  convertValueToVND(widget.cartInfo.totalPrice),
                                  style: TextStyle(
                                    color: context.resources.colors.themeColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  convertValueToVND(widget.cartInfo.price),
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
                            const SizedBox(
                              height: 8,
                            ), // Padding để AddBar không đè lên
                          ],
                        ),
                        // AddBar đặt ở center right của phần thông tin
                        Positioned(
                          right: 0,
                          top: 0,
                          bottom: 0,
                          child: Center(
                            child: ValueListenableBuilder(
                              valueListenable: valueCountItem!,
                              builder: (context, value, child) => AddBar(
                                value: value,
                                addItem: () {
                                  widget.addCallback(finalPaymentCart);
                                  valueCountItem!.value++;
                                },
                                removeItem: () {
                                  widget.subCallback(finalPaymentCart);
                                  if (valueCountItem!.value > 1) {
                                    valueCountItem!.value--;
                                  }
                                },
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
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
