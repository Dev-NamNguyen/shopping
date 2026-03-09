import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/services/notification.service.dart';
import 'package:vnb_ban_hang/core/services/session_manager.dart';
import 'package:vnb_ban_hang/core/utils/show_dialog.utils.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/theme.button.dart';
import 'package:vnb_ban_hang/core/widgets/molecules/add_bar.dart';
import 'package:vnb_ban_hang/features/auth/data/models/temp_user.model.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/order/data/models/create_order.model.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order.viewmodel.dart';
import 'package:vnb_ban_hang/features/payment/data/models/address.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/order.model.dart'
    as payment_order;
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';
import 'package:vnb_ban_hang/features/payment/domain/entities/summary_order.model.dart';
import 'package:vnb_ban_hang/features/payment/presentation/provider/address_manager.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/address_selection.screen.dart';
import 'package:vnb_ban_hang/features/payment/presentation/screens/baokim_payment.screen.dart';
import 'package:vnb_ban_hang/features/payment/presentation/utils/utils.dart';
import 'package:vnb_ban_hang/features/order/presentation/widgets/order.sacffold.dart';

class SummaryOrderScreen extends StatefulWidget {
  final SummaryOrderEntity? summaryOrder;
  const SummaryOrderScreen({super.key, required this.summaryOrder});

  @override
  State<SummaryOrderScreen> createState() => _SummaryOrderScreenState();
}

class _SummaryOrderScreenState extends State<SummaryOrderScreen> {
  final AddressManager _addressManager = AddressManager();
  final SessionManager _sessionManager = SessionManager.instance;
  AddressModel? temporaryAddress;
  late OrderViewModel _orderViewModel;
  String selectedPayment = 'cod'; // Set COD as default (original)
  final ValueNotifier<SummaryOrderEntity?> _summaryOrderEntity =
      ValueNotifier<SummaryOrderEntity?>(null);

  @override
  void initState() {
    super.initState();
    _summaryOrderEntity.value = widget.summaryOrder!;
    _addressManager.loadAddresses();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      // Load initial orders
      if (!_sessionManager.isLoggedIn) {
        if (_sessionManager.tempUser != null) {
          setState(() {
            temporaryAddress = AddressModel(
              name: _sessionManager.tempUser!.name,
              phone: _sessionManager.tempUser!.phone,
              location: '',
              addressDetail: _sessionManager.tempUser!.address,
            );
          });
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    _orderViewModel = context.watch<OrderViewModel>();
    return OrderScaffold(
      title: 'Tổng quan đơn hàng',
      bottomNavigationBar: ValueListenableBuilder(
        valueListenable: _summaryOrderEntity,
        builder: (context, value, wg) =>
            _buildBottomBar(_summaryOrderEntity.value!.totalCart.quantity),
      ),
      child: SingleChildScrollView(
        child: Column(
          children: [
            _buildAddressSection(),
            const Divider(),
            ValueListenableBuilder(
              valueListenable: _summaryOrderEntity,
              builder: (_, value, wg) => _buildListOrder(orders: value!.orders),
            ),
            const Divider(),
            ValueListenableBuilder(
              valueListenable: _summaryOrderEntity,
              builder: (_, value, wg) => _buildOrderSummary(value!.totalCart),
            ),
            _buildPaymentMethods(),
          ],
        ),
      ),
    );
  }

  Widget _buildListOrder({required List<payment_order.OrderModel> orders}) {
    return ListView.separated(
      separatorBuilder: (ctx, index) => const SizedBox(height: 8),
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (ctx, index) {
        final order = orders[index];
        return _buildProductCard(
          id: order.id,
          shopName: order.shopName,
          productName: order.name,
          price: order.price.toInt(),
          oldPrice: order.oldPrice.toInt(),
          imageUrl: order.imageUrl,
          discountPercent: order.discount.toInt(),
          quantity: order.quantity,
        );
      },
      itemCount: orders.length,
    );
  }

  Widget _buildAddressSection() {
    return ValueListenableBuilder(
      valueListenable: _addressManager.selectedAddress,
      builder: (context, selectedAddress, child) {
        if (!_sessionManager.isLoggedIn) {
          if (temporaryAddress != null) {
            return ListTile(
              leading: const Icon(Icons.location_on, color: Colors.green),
              title: Text(temporaryAddress?.displayName ?? ''),
              subtitle: Text(temporaryAddress?.fullAddress ?? ''),
              trailing: IconButton(
                onPressed: () async {
                  final result =
                      await AddressSelectionScreen.showEditAddressScreen(
                    context,
                    temporaryAddress!,
                  );
                  final isUpdate = await _orderViewModel.updateTempUser(
                    TempUserModel(
                      uid: _sessionManager.tempUser?.uid ?? "",
                      name: result?.name ?? "",
                      phone: result?.phone ?? "",
                      address: result?.fullAddress ?? "",
                    ),
                  );

                  if (isUpdate) {
                    setState(() {
                      temporaryAddress = result;
                    });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cập nhật địa chỉ thất bại'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
                icon: const Icon(Icons.edit, size: 16),
              ),
            );
          }

          return ListTile(
            leading: const Icon(Icons.location_on, color: Colors.grey),
            title: const Text('Chưa có địa chỉ'),
            subtitle: const Text('Vui lòng thêm địa chỉ giao hàng'),
            trailing: IconButton(
              onPressed: () async {
                final result =
                    await AddressSelectionScreen.showAddNewAddressScreen(
                  context,
                );
                final tempUser = await _orderViewModel.registerTempUser(
                  TempUserModel(
                    uid: "",
                    name: result?.name ?? "",
                    phone: result?.phone ?? "",
                    address: result?.fullAddress ?? "",
                  ),
                );

                print("Temp user: ${tempUser.uid}");

                if (tempUser.uid != null) {
                  final isSaved = await _sessionManager.saveTempUser(tempUser);

                  if (isSaved) {
                    setState(() {
                      temporaryAddress = result;
                    });
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cập nhật địa chỉ thất bại'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Cập nhật địa chỉ thất bại'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.add, color: Colors.red),
            ),
          );
        }

        if (selectedAddress == null) {
          return ListTile(
            leading: const Icon(Icons.location_on, color: Colors.grey),
            title: const Text('Chưa có địa chỉ'),
            subtitle: const Text('Vui lòng thêm địa chỉ giao hàng'),
            trailing: IconButton(
              onPressed: () async {
                await Navigator.pushNamed(context, RouteNames.addressSelection);
              },
              icon: const Icon(Icons.add, color: Colors.red),
            ),
          );
        }

        return ListTile(
          leading: const Icon(Icons.location_on, color: Colors.green),
          title: Text(selectedAddress.displayName),
          subtitle: Text(selectedAddress.fullAddress),
          trailing: IconButton(
            onPressed: () async {
              await Navigator.pushNamed(context, RouteNames.addressSelection);
              // if (result != null) {
              //   setState(() {});
              // }
            },
            icon: const Icon(Icons.arrow_forward_ios, size: 16),
          ),
        );
      },
    );
  }

  /// Builds a product card with shop name, product details, and quantity selector.
  Widget _buildProductCard({
    required String id,
    required String shopName,
    required String productName,
    required int price,
    required int oldPrice,
    required int discountPercent,
    required String imageUrl,
    required int quantity,
  }) {
    return Builder(
      builder: (context) {
        final ValueNotifier valueCountItem = ValueNotifier<int>(quantity);

        ColorsBase colors = context.resources.colors;
        return Card(
          color: colors.backgroundColor,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Container(
            padding: const EdgeInsets.all(8.0),
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(
                      imageUrl,
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Text(
                                convertValueToVND(price),
                                style: TextStyle(
                                  color: colors.themeColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                convertValueToVND(oldPrice),
                                style: const TextStyle(
                                  decoration: TextDecoration.lineThrough,
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '-$discountPercent%',
                                style: TextStyle(
                                  color: colors.themeColor,
                                  fontSize: 12,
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
                      valueListenable: valueCountItem,
                      builder: (context, value, child) => AddBar(
                        value: value,
                        addItem: () async {
                          valueCountItem.value++;
                          _summaryOrderEntity.value!.orders
                              .where((order) => order.id == id)
                              .first
                              .quantity++;
                          _summaryOrderEntity.value!.totalCart =
                              totalOrderPayment(
                            _summaryOrderEntity.value!.orders,
                          );

                          setState(() {
                            _summaryOrderEntity.value =
                                _summaryOrderEntity.value;
                          });
                        },
                        removeItem: () {
                          if (valueCountItem.value > 1) {
                            valueCountItem.value--;
                            _summaryOrderEntity.value!.orders
                                .where((order) => order.id == id)
                                .first
                                .quantity--;
                            _summaryOrderEntity.value!.totalCart =
                                totalOrderPayment(
                              _summaryOrderEntity.value!.orders,
                            );
                            setState(() {
                              _summaryOrderEntity.value =
                                  _summaryOrderEntity.value;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Builds a product item for the order summary list.
  Widget _buildOrderSummary(TotalCart? totalCart) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Tóm tắt đơn hàng',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(
            'Tổng phụ',
            convertValueToVND(totalCart!.totalOriginalPrice),
          ),
          _buildSummaryRow(
            'Vận chuyển',
            convertValueToVND(totalCart.shippingFee),
          ),
          _buildSummaryRow(
            'Tiết kiệm',
            '-${convertValueToVND(totalCart.totalDiscountValue)}',
          ),
          const Divider(),
          _buildSummaryRow(
            'Tổng',
            convertValueToVND(totalCart.finalPrice),
            isTotal: true,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isTotal = false}) {
    return Builder(
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: isTotal
                    ? const TextStyle(fontWeight: FontWeight.bold)
                    : null,
              ),
              Text(
                value,
                style: isTotal
                    ? TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.resources.colors.themeColor,
                      )
                    : null,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentMethods() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Phương thức thanh toán',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // Thanh toán qua thẻ
          _buildPaymentOption(
            title: 'Thanh toán qua thẻ',
            subtitle: 'Visa, Master, JCB',
            value: 'card',
          ),

          const SizedBox(height: 12),

          // Mua ngay - Trả sau
          _buildPaymentOption(
            title: 'Mua ngay - Trả sau',
            subtitle: 'HOME PayLater by HDBank',
            value: 'paylater',
          ),

          const SizedBox(height: 12),

          // Thanh toán khi giao
          _buildPaymentOption(
            title: 'Thanh toán khi giao',
            subtitle: 'COD - Cash on Delivery',
            value: 'cod',
            showInfo: true,
          ),

          const SizedBox(height: 16),

          // Xem tất cả tùy chọn
          // GestureDetector(
          //   onTap: () {
          //     // Handle see all options
          //   },
          //   child: Row(
          //     children: [
          //       Icon(Icons.credit_card, color: Colors.blue[600], size: 20),
          //       const SizedBox(width: 8),
          //       Icon(Icons.favorite, color: Colors.red[400], size: 16),
          //       const SizedBox(width: 8),
          //       Expanded(
          //         child: Text(
          //           'Xem tất cả tùy chọn',
          //           style: TextStyle(
          //             color: Colors.blue[600],
          //             fontSize: 16,
          //             fontWeight: FontWeight.w500,
          //           ),
          //         ),
          //       ),
          //       Icon(Icons.chevron_right, color: Colors.grey[600]),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(int quantity) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxHeight: 80),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: Colors.grey.shade300)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tổng ($quantity mặt hàng)',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Builder(
                  builder: (ctx) => Container(
                    height: 50,
                    alignment: Alignment.topRight,
                    margin: const EdgeInsets.symmetric(vertical: 8),
                    child: ThemeButton(
                      title: 'Đặt hàng',
                      type: ThemeButtonType.large,
                      onPressed: () async {
                        try {
                          if (selectedPayment.isEmpty) {
                            showModalBottomSheet(
                              context: ctx,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(16),
                                ),
                              ),
                              builder: (context) =>
                                  _buildBottomSheetPayment(context),
                            );
                            return;
                          }

                          if (selectedPayment != 'cod') {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const BaoKimPaymentScreen(),
                              ),
                            );
                            return;
                          }

                          if (!_sessionManager.isLoggedIn) {
                            if (temporaryAddress == null) {
                              showAlertDialog(
                                context: context,
                                title: 'Chưa chọn địa chỉ',
                                content:
                                    'Vui lòng chọn địa chỉ giao hàng trước khi đặt hàng.',
                              );
                              return;
                            }
                          }

                          if (_addressManager.selectedAddress.value == null) {
                            showAlertDialog(
                              context: context,
                              title: 'Chưa chọn địa chỉ',
                              content:
                                  'Vui lòng chọn địa chỉ giao hàng trước khi đặt hàng.',
                            );
                            return;
                          }

                          print(
                            "temp user: ${_sessionManager.tempUser?.toString()}",
                          );

                          final userInfo = _sessionManager.isLoggedIn
                              ? {
                                  'address': _addressManager
                                      .selectedAddress.value!.fullAddress,
                                  'orderUsername':
                                      _sessionManager.currentUser!.displayName,
                                  'orderUserPhone':
                                      _sessionManager.currentUser!.phoneNumber,
                                }
                              : null;

                          final res = await _orderViewModel.createOrder(
                            CreateOrderModel(
                              userId: _sessionManager.isLoggedIn
                                  ? _sessionManager.currentUser!.uid
                                  : _sessionManager.tempUser?.uid ?? '',
                              address: userInfo != null
                                  ? (userInfo['address'] ?? '')
                                  : temporaryAddress!.fullAddress,
                              orderUsername: userInfo != null
                                  ? (userInfo['orderUsername'] ?? '')
                                  : (temporaryAddress!.name ?? ''),
                              orderUserPhone: userInfo != null
                                  ? (userInfo['orderUserPhone'] ?? '')
                                  : (temporaryAddress!.phone ?? ''),
                              transaction: TransactionModel(
                                orderProductItems: [
                                  ..._summaryOrderEntity.value!.orders.map(
                                    (order) => OrderProductItem(
                                      id: order.id,
                                      name: order.name,
                                      price: order.price,
                                      imageUrl: order.imageUrl,
                                      idProduct: order.idProduct,
                                      discount: order.discount,
                                      quantity: order.quantity,
                                    ),
                                  ),
                                ],
                                total: _summaryOrderEntity
                                    .value!.totalCart.finalPrice,
                                paymentType: PaymentType.cod,
                                note: "",
                              ),
                            ),
                          );

                          // Hiển thị notification thành công
                          if (res) {
                            NotificationService.showOrderNotification(
                              title: "Đặt hàng thành công! 🎉",
                              message:
                                  "Đơn hàng của bạn đã được xác nhận. Chúng tôi sẽ liên hệ trong thời gian sớm nhất!",
                              orderId: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                            );

                            // Xóa chỉ những sản phẩm được đặt hàng khỏi giỏ hàng
                            if (widget.summaryOrder != null) {
                              for (var order in widget.summaryOrder!.orders) {
                                await CartManager().removeFromCart(order.id);
                              }
                              print(
                                '✅ Đã xóa ${widget.summaryOrder!.orders.length} sản phẩm được đặt hàng khỏi giỏ hàng',
                              );
                            }

                            // Cập nhật lại danh sách đơn hàng
                            if (_sessionManager.isLoggedIn) {
                              await _orderViewModel.loadOrders(
                                _sessionManager.currentUser!.uid,
                              );
                            }

                            // Hiển thị dialog thành công
                            showDialog(
                              context: context,
                              barrierDismissible: false,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  title: const Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 28,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Đặt hàng thành công!',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                  content: const Text(
                                    'Cảm ơn bạn đã đặt hàng! Chúng tôi sẽ liên hệ với bạn trong thời gian sớm nhất để xác nhận đơn hàng.',
                                    style: TextStyle(fontSize: 14),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        // Đóng dialog và quay về màn hình chính
                                        Navigator.of(
                                          context,
                                        ).pop(); // Đóng dialog
                                        Navigator.of(context).popUntil(
                                          (route) => route.isFirst,
                                        ); // Quay về màn hình chính
                                      },
                                      child: const Text(
                                        'OK',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.green,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          } else {
                            NotificationService.showOrderNotification(
                              title: "Đặt hàng thất bại",
                              message:
                                  "Đã có lỗi xảy ra, vui lòng thử lại sau.",
                              orderId: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                            );
                          }
                        } catch (e) {
                          NotificationService.showOrderNotification(
                            title: "Đặt hàng thất bại",
                            message: "Đã có lỗi xảy ra, vui lòng thử lại sau.",
                            orderId: DateTime.now()
                                .millisecondsSinceEpoch
                                .toString(),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomSheetPayment(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Phương thức thanh toán',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.account_balance_wallet),
            title: const Text('Ví MoMo'),
            onTap: () {
              setState(() => selectedPayment = 'momo');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.money),
            title: const Text('Thanh toán khi giao (COD)'),
            onTap: () {
              setState(() => selectedPayment = 'cod');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.account_balance),
            title: const Text('ZaloPay'),
            onTap: () {
              setState(() => selectedPayment = 'zalopay');
              Navigator.pop(context);
            },
          ),
          ListTile(
            leading: const Icon(Icons.credit_card),
            title: const Text('Thêm thẻ tín dụng/ghi nợ'),
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.payment),
            title: const Text('Thẻ ATM nội địa'),
            onTap: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentOption({
    required String title,
    required String value,
    String? subtitle,
    String? linkText,
    bool hasPromo = false,
    bool showInfo = false,
  }) {
    final bool isSelected = selectedPayment == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedPayment = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? Colors.blue[600]! : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(8),
          color: Colors.white,
        ),
        child: Row(
          children: [
            // Icon/Logo placeholder
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _getPaymentColor(value),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Center(
                child: Text(
                  _getPaymentIcon(value),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: hasPromo ? Colors.red[600] : Colors.grey[600],
                      ),
                    ),
                  ],
                  if (hasPromo && linkText != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      linkText,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.blue[600],
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Right side
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (linkText != null && !hasPromo) ...[
                  Text(
                    linkText,
                    style: TextStyle(
                      color: Colors.blue[600],
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.chevron_right, color: Colors.grey[600], size: 20),
                ] else if (showInfo) ...[
                  Icon(Icons.info_outline, color: Colors.grey[600], size: 20),
                  const SizedBox(width: 8),
                ],

                // Radio button
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.blue[600]! : Colors.grey[400]!,
                      width: 2,
                    ),
                    color: isSelected ? Colors.blue[600] : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white, size: 12)
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getPaymentColor(String value) {
    switch (value) {
      case 'card':
        return Colors.blue[600]!;
      case 'paylater':
        return Colors.purple[600]!;
      case 'cod':
        return Colors.green[600]!;
      default:
        return Colors.grey[600]!;
    }
  }

  String _getPaymentIcon(String value) {
    switch (value) {
      case 'card':
        return '💳';
      case 'paylater':
        return 'PL';
      case 'cod':
        return 'COD';
      default:
        return '💳';
    }
  }
}
