import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';
import 'package:vnb_ban_hang/features/payment/presentation/utils/utils.dart';
import 'package:vnb_ban_hang/features/cart/presentation/widgets/cart_item.widget.dart';
import 'package:vnb_ban_hang/features/payment/presentation/widgets/payment_info_action.dart';
import 'package:vnb_ban_hang/features/payment/presentation/widgets/shopping_cart_scaffold.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  bool isSetting = false;
  bool isCaculating = false;

  final infoTotalCart = ValueNotifier<TotalCart>(
    TotalCart(
      totalOriginalPrice: 0.0,
      totalPrice: 0.0,
      shippingFee: 0.0,
      totalDiscountValue: 0.0,
      quantity: 0,
      note: null,
    ),
  );

  // Sử dụng CartManager thay vì hardcoded data
  late final ValueNotifier<List<CartModel>> listCart;
  late final VoidCallback _cartListener;

  @override
  void initState() {
    super.initState();
    // Khởi tạo listCart từ CartManager
    listCart = CartManager().cartItems;
    calculatingFinalPayment();

    // Lắng nghe sự thay đổi của cart để cập nhật tính toán
    _cartListener = () {
      if (!mounted) return;
      calculatingFinalPayment();
    };
    listCart.addListener(_cartListener);
  }

  @override
  void dispose() {
    // Cleanup listener khi dispose widget
    listCart.removeListener(_cartListener);
    infoTotalCart.dispose();
    super.dispose();
  }

  setSettingRole(bool value) {
    if (!mounted) return;
    setState(() {
      isSetting = value;
    });
  }

  void setIsCaculating(bool value) {
    if (!mounted) return;
    setState(() {
      isCaculating = value;
    });
  }

  void _notifyCartStateChanged() {
    if (!mounted) return;
    setState(() {});
  }

  void itemSelectHandler(bool isSelected, String id, double finalPaymentCart) {
    final index = listCart.value.indexWhere((item) => item.id == id);
    if (index != -1) {
      final updatedItem = listCart.value[index];
      updatedItem.isSelected = isSelected;
      // Trigger ValueNotifier listeners by assigning a new list instance
      listCart.value = List<CartModel>.from(listCart.value);
      _notifyCartStateChanged();
      calculatingFinalPayment();
    }
  }

  void calculatingFinalPayment() async {
    setIsCaculating(true);
    // Mark calculating in infoTotalCart if supported by model
    try {
      infoTotalCart.value.isCaculating = true;
    } catch (_) {}

    final selectedItems =
        listCart.value.where((item) => item.isSelected).toList();

    if (selectedItems.isEmpty) {
      infoTotalCart.value = TotalCart(
        totalOriginalPrice: 0.0,
        totalPrice: 0.0,
        shippingFee: 0.0,
        totalDiscountValue: 0.0,
        quantity: 0,
        note: null,
      );
      setIsCaculating(false);
      return;
    }

    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;

    // Calculate final payment
    double totalPrice = 0.0;
    double totalOriginalPrice = 0.0;
    double shippingFee = 27000; // Default shipping fee
    double totalDiscountValue = 0.0;
    int quantity = 0;

    for (final item in selectedItems) {
      print(
        'Calculating item: ${item.id}, price: ${item.price}, quantity: ${item.quantity} oldPrice: ${item.oldPrice}',
      );
      totalOriginalPrice += item.oldPrice * item.quantity;
      totalPrice += item.totalPrice;
      totalDiscountValue +=
          (item.oldPrice * item.discount / 100) * item.quantity;
      quantity += item.quantity;
    }

    final totalCart = TotalCart(
      totalOriginalPrice: totalOriginalPrice,
      totalPrice: totalPrice,
      shippingFee: shippingFee,
      totalDiscountValue: totalDiscountValue,
      quantity: quantity,
      note: null,
    );

    if (!mounted) return;
    infoTotalCart.value = totalCart;
    setIsCaculating(false);
  }

  @override
  Widget build(BuildContext context) {
    return ShoppingCartScaffold(
      itemCount: listCart.value.length,
      bottomBar: _buildBottomBar(),
      child: Column(
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: listCart,
              builder: (context, value, child) {
                if (value.isEmpty) {
                  return Center(
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: const Text(
                        "Giỏ hàng đang trống bạn hãy chọn những sản phẩm yêu thích để mua sắm nào!🚀🚀🚀",
                      ),
                    ),
                  );
                }
                return ListView.separated(
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  itemCount: value.length,
                  itemBuilder: (context, index) {
                    final cartItem = value[index];
                    if (cartItem.isDeleted) {
                      return const SizedBox.shrink();
                    }
                    return CartItemWidget(
                      dismissCallback: () {
                        final newList = List<CartModel>.from(listCart.value)
                          ..removeAt(index);
                        listCart.value = newList;
                        _notifyCartStateChanged();
                        calculatingFinalPayment();
                      },
                      cartInfo: cartItem,
                      addCallback: () {
                        cartItem.quantity++;
                        // Notify listeners/UI
                        listCart.value = List<CartModel>.from(listCart.value);
                        _notifyCartStateChanged();
                        calculatingFinalPayment();
                      },
                      subCallback: () {
                        if (cartItem.quantity > 1) {
                          cartItem.quantity--;
                          // Notify listeners/UI
                          listCart.value = List<CartModel>.from(listCart.value);
                          _notifyCartStateChanged();
                          calculatingFinalPayment();
                        }
                      },
                      isSelected: cartItem.isSelected,
                      onSelected: (value, finalPayment) =>
                          itemSelectHandler(value, cartItem.id, finalPayment),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return SafeArea(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 80),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(3, -4),
              ),
            ],
          ),
          child: ValueListenableBuilder(
            valueListenable: infoTotalCart,
            builder: (context, value, child) => PaymentInfoAction(
              infoTotalCart: value,
              onPayment: () => {
                print(
                  'Navigating to info order with total cart: ${infoTotalCart.toString()}',
                ),
                Navigator.pushNamed(
                  context,
                  RouteNames.summaryOrder,
                  arguments: {
                    'summaryOrder': convertSummaryOrderToEntity(
                      listCart.value.where((it) => it.isSelected).toList(),
                      infoTotalCart.value,
                    ),
                  },
                ),
              },
            ),
          ),
        ),
      ),
    );
  }
}
