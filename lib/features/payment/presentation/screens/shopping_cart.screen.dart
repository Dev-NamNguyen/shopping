import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/payment.utils.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';
import 'package:vnb_ban_hang/features/payment/presentation/utils/utils.dart';
import 'package:vnb_ban_hang/features/payment/presentation/widgets/cart_item.dart';
import 'package:vnb_ban_hang/features/payment/presentation/widgets/payment_info_action.dart';
import 'package:vnb_ban_hang/features/payment/presentation/widgets/shopping_cart_scaffold.dart';

class ShoppingCartScreen extends StatefulWidget {
  const ShoppingCartScreen({super.key});

  @override
  State<ShoppingCartScreen> createState() => _ShoppingCartScreenState();
}

class _ShoppingCartScreenState extends State<ShoppingCartScreen> {
  bool isSetting = false;
  bool isCaculating = false;
  Map<String, String> mapSelectedBuy = {};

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

  @override
  void initState() {
    super.initState();
    // Khởi tạo listCart từ CartManager
    listCart = CartManager().cartItems;
    calculatingFinalPayment();

    // Lắng nghe sự thay đổi của cart để cập nhật tính toán
    listCart.addListener(() {
      calculatingFinalPayment();
    });
  }

  setSettingRole(bool value) {
    setState(() {
      isSetting = value;
    });
  }

  void setIsCaculating(bool value) {
    setState(() {
      isCaculating = value;
    });
  }

  void itemSelectHandler(bool isSelected, String id, double finalPaymentCart) {
    print(
      'Item selected: $id, isSelected: $isSelected, finalPaymentCart: $finalPaymentCart',
    );

    final index = listCart.value.indexWhere((item) => item.id == id);
    if (index != -1) {
      final updatedItem = listCart.value[index];
      updatedItem.isSelected = isSelected;
      listCart.value[index] = updatedItem;
      calculatingFinalPayment();
    }
  }

  void calculatingFinalPayment() async {
    print('Calculating final payment...');
    setIsCaculating(true);
    infoTotalCart.value.isCaculating = true;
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
    } else {
      infoTotalCart.value = totalFinalPayment(selectedItems);
    }

    setIsCaculating(false);
    infoTotalCart.value.isCaculating = false;
  }

  unSelectAllItems() {
    for (var item in listCart.value) {
      item.isSelected = false;
    }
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
                    return CartItem(
                      dismissCallback: () {
                        value.removeAt(index);
                        setState(() {
                          listCart.value = value;
                        });
                        calculatingFinalPayment();
                      },
                      cartInfo: cartItem,
                      addCallback: (finalPay) {
                        print('Add callback called for item: ${cartItem.id}');
                        cartItem.quantity++;
                        calculatingFinalPayment();
                      },
                      subCallback: (finalpay) {
                        print('Sub callback called for item: ${cartItem.id}');
                        if (cartItem.quantity > 1) {
                          cartItem.quantity--;
                          calculatingFinalPayment();
                        }
                      },
                      isSelected: cartItem.isSelected,
                      onSelected: (value, finalPaymentCart) =>
                          itemSelectHandler(
                        value,
                        cartItem.id,
                        finalPaymentCart,
                      ),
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

  @override
  void dispose() {
    // Cleanup listener khi dispose widget
    listCart.removeListener(() {
      calculatingFinalPayment();
    });
    super.dispose();
  }
}
