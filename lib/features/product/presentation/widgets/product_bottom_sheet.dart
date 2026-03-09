import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/core/widgets/atoms/theme.button.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/payment/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/payment/data/models/total_cart.model.dart';
import 'package:vnb_ban_hang/features/payment/domain/entities/summary_order.model.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/summary_order.screen.dart';
import 'package:vnb_ban_hang/features/product/data/models/info_product.model.dart';

class ProductBottomSheet extends StatefulWidget {
  final InfoProductModel infoProduct;
  final bool
      isDirectPayment; // true = thanh toán ngay, false = thêm vào giỏ hàng
  const ProductBottomSheet({
    super.key,
    required this.infoProduct,
    this.isDirectPayment = false,
  });

  @override
  State<ProductBottomSheet> createState() => _ProductBottomSheetState();
}

class _ProductBottomSheetState extends State<ProductBottomSheet> {
  int selectedColorIndex = 0;
  int selectedSizeIndex = -1;
  int quantity = 1;

  List<Map<String, dynamic>> colors = [];

  List<Map<String, dynamic>> sizes = [
    {'size': '37', 'inStock': true},
    {'size': '37.5', 'inStock': true},
    {'size': '38', 'inStock': true},
    {'size': '39', 'inStock': true},
    {'size': '39.5', 'inStock': true},
    {'size': '40', 'inStock': true},
    {'size': '40.5', 'inStock': true},
    {'size': '41', 'inStock': true},
    {'size': '42', 'inStock': true},
    {'size': '43', 'inStock': true},
    {'size': '44', 'inStock': true},
    {'size': '44.5', 'inStock': true},
  ];

  @override
  void initState() {
    super.initState();

    final variantProduct = widget.infoProduct.variantProduct
        ?.where((v) => v.image.isNotEmpty)
        .toList();

    if (variantProduct != null && variantProduct.isNotEmpty) {
      // colors = widget.infoProduct.variantProduct?.map((variant) {
      //       return {
      //         'name': variant.name,
      //         'image': variant.images.isNotEmpty ? variant.images[0] : '',
      //         'inStock': true,
      //       };
      //     }).toList() ??
      //     [];

      for (var i = 0; i < variantProduct.length; i++) {
        var variant = variantProduct[i];

        // Convert small images to large images for better quality
        String imageUrl = variant.images.isNotEmpty ? variant.images[0] : '';
        final largeImageUrl = convertImageUrl(imageUrl, targetSize: '300x300');

        colors.add({
          'name': variant.name,
          'image': largeImageUrl,
          'inStock': i > 0,
        });
      }
    } else {
      colors = [
        {
          'name': 'Màu mặc định',
          'image': widget.infoProduct.images.isNotEmpty
              ? widget.infoProduct.images[0]
              : '',
          'inStock': true,
        },
      ];
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isSelectedProductInStock = colors[selectedColorIndex]['inStock'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Header: Image + Price + Stock
            Row(
              children: [
                SizedBox(
                  width: 80,
                  height: 80,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image(
                          key: ValueKey(
                            'product-image-${widget.infoProduct.idProduct}-${selectedColorIndex}',
                          ),
                          image: ResizeImage(
                            NetworkImage(
                              colors.isNotEmpty
                                  ? colors[selectedColorIndex]['image']
                                  : widget.infoProduct.images[0],
                            ),
                            width: 160, // Increased from 80 for better quality
                            height: 160,
                          ),
                          fit: BoxFit.cover,
                          width: 80,
                          height: 80,
                          filterQuality: FilterQuality.high,
                          gaplessPlayback: true,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              width: 80,
                              height: 80,
                              color: Colors.grey.shade100,
                              alignment: Alignment.center,
                              child: const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                            width: 80,
                            height: 80,
                            color: Colors.grey.shade100,
                            alignment: Alignment.center,
                            child: Icon(
                              Icons.broken_image,
                              color: Colors.grey.shade400,
                              size: 30,
                            ),
                          ),
                        ),
                      ),
                      if (!isSelectedProductInStock)
                        Container(
                          width: 80,
                          height: 20,
                          color: Colors.grey.withOpacity(0.8),
                          alignment: Alignment.center,
                          child: const Text(
                            'Hết hàng',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      convertValueToVND(widget.infoProduct.price),
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (widget.infoProduct.oldPrice > 0)
                      RichText(
                        text: TextSpan(
                          children: [
                            const TextSpan(
                              text: 'Giá niêm yết: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                            TextSpan(
                              text: convertValueToVND(
                                widget.infoProduct.oldPrice,
                              ),
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 4),
                    Text('Kho: ${isSelectedProductInStock ? 'Còn hàng' : '0'}'),
                  ],
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),

            /// Color Selection
            const Text('Màu'),
            const SizedBox(height: 8),
            if (colors.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: List.generate(colors.length, (index) {
                  bool isSelected = selectedColorIndex == index;
                  return GestureDetector(
                    onTap: () {
                      if (mounted) {
                        setState(() {
                          selectedColorIndex = index;
                        });
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        color: colors[index]['inStock']
                            ? (isSelected ? Colors.red.shade50 : Colors.white)
                            : Colors.grey.shade200,
                        border: Border.all(
                          color: isSelected ? Colors.red : Colors.grey,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image(
                                key: ValueKey(
                                  'thumb-${index}-${colors[index]['image']}',
                                ),
                                image: ResizeImage(
                                  NetworkImage(colors[index]['image']),
                                  width: 40, // Increased for better quality
                                  height: 40,
                                ),
                                width: 20,
                                height: 20,
                                fit: BoxFit.cover,
                                filterQuality: FilterQuality.high,
                                gaplessPlayback: true,
                                errorBuilder: (context, error, stackTrace) =>
                                    Container(
                                  color: Colors.grey.shade300,
                                  child: const Icon(
                                    Icons.image,
                                    size: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            colors[index]['name'],
                            style: TextStyle(
                              color: colors[index]['inStock']
                                  ? Colors.black
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),

            const SizedBox(height: 16),

            /// Size Selection
            if (widget.infoProduct.type == 'shoes')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Size'),
                  const SizedBox(height: 8),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      childAspectRatio: 2,
                    ),
                    itemCount: sizes.length,
                    itemBuilder: (context, index) {
                      bool isSelected = selectedSizeIndex == index;
                      bool isAvailable = sizes[index]['inStock'];
                      return GestureDetector(
                        onTap: isAvailable
                            ? () {
                                if (mounted) {
                                  setState(() {
                                    selectedSizeIndex = index;
                                  });
                                }
                              }
                            : null,
                        child: Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isAvailable
                                ? (isSelected
                                    ? Colors.red.shade50
                                    : Colors.white)
                                : Colors.grey.shade200,
                            border: Border.all(
                              color: isSelected ? Colors.red : Colors.grey,
                            ),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            sizes[index]['size'],
                            style: TextStyle(
                              color: isAvailable ? Colors.black : Colors.grey,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Kích thước'),
                  const SizedBox(height: 8),
                  Text(
                    'Không có kích thước cụ thể cho sản phẩm này.',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),

            /// Quantity Selector
            const Text('Số lượng'),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton(
                  onPressed: quantity > 1
                      ? () {
                          if (mounted) {
                            setState(() => quantity--);
                          }
                        }
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$quantity',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  onPressed: () {
                    if (mounted) {
                      setState(() => quantity++);
                    }
                  },
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),

            const SizedBox(height: 16),

            /// Add to Cart or Direct Payment Button
            SizedBox(
              width: double.infinity,
              child: ThemeButton(
                title: widget.isDirectPayment
                    ? "Thanh toán ngay"
                    : "Thêm vào giỏ hàng",
                isDisabled: isSelectedProductInStock
                    ? widget.infoProduct.type == "shoes"
                        ? isSelectedProductInStock && selectedSizeIndex == -1
                        : false
                    : true,
                onPressed: () async {
                  // Thu thập thông tin sản phẩm đã chọn
                  final selectedColor = colors[selectedColorIndex]['name'];
                  final selectedSize = widget.infoProduct.type == "shoes" &&
                          selectedSizeIndex != -1
                      ? sizes[selectedSizeIndex]['size']
                      : null;

                  final info = widget.infoProduct;

                  if (widget.isDirectPayment) {
                    // Thanh toán ngay - chuyển sang trang thanh toán
                    Navigator.pop(context); // Đóng bottom sheet

                    // Tạo cart item cho thanh toán
                    await CartManager().addToCart(
                      productName: info.name,
                      brand: info.brand,
                      price: info.price,
                      oldPrice: info.oldPrice,
                      imageUrl: info.images.isNotEmpty ? info.images[0] : '',
                      selectedColor: selectedColor,
                      selectedSize: selectedSize,
                      quantity: quantity,
                      idProduct: info.idProduct ?? '',
                      discount: info.oldPrice > 0
                          ? (100 - ((info.price * 100) / info.oldPrice)).toInt()
                          : 0,
                    );

                    // Tạo order cho sản phẩm
                    final orderModel = OrderModel(
                      id: DateTime.now().millisecondsSinceEpoch.toString(),
                      name: info.name,
                      imageUrl: info.images.isNotEmpty ? info.images[0] : '',
                      oldPrice: info.oldPrice,
                      price: info.price,
                      quantity: quantity,
                      description: selectedColor +
                          (selectedSize != null ? ', Size: $selectedSize' : ''),
                      shopName: info.brand,
                      variation: selectedColor +
                          (selectedSize != null ? ', Size: $selectedSize' : ''),
                      discount: info.oldPrice > 0
                          ? (100 - ((info.price * 100) / info.oldPrice)).toInt()
                          : 0,
                      idProduct: info.idProduct ?? '',
                    );

                    // Tạo total cart
                    final totalCart = TotalCart(
                      totalOriginalPrice: info.oldPrice * quantity,
                      totalPrice: info.price * quantity,
                      shippingFee: 30000, // Phí ship mặc định
                      totalDiscountValue: info.oldPrice > 0
                          ? (info.oldPrice - info.price) * quantity
                          : 0.0,
                      quantity: quantity,
                    );

                    // Tạo summary order
                    final summaryOrder = SummaryOrderEntity(
                      orders: [orderModel],
                      totalCart: totalCart,
                    );

                    // Chuyển sang trang tóm tắt đơn hàng
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            SummaryOrderScreen(summaryOrder: summaryOrder),
                      ),
                    );
                  } else {
                    // Thêm vào giỏ hàng sử dụng CartManager
                    await CartManager().addToCart(
                      productName: info.name,
                      brand: info.brand,
                      price: info.price,
                      oldPrice: info.oldPrice,
                      imageUrl: info.images.isNotEmpty ? info.images[0] : '',
                      selectedColor: selectedColor,
                      selectedSize: selectedSize,
                      quantity: quantity,
                      idProduct: info.idProduct ?? '',
                      discount: info.oldPrice > 0
                          ? (100 - ((info.price * 100) / info.oldPrice)).toInt()
                          : 0,
                    );

                    // Show success message
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Đã thêm ${info.name} (${selectedColor}${selectedSize != null ? ', size $selectedSize' : ''}) vào giỏ hàng',
                        ),
                        backgroundColor: Colors.green,
                        duration: const Duration(seconds: 2),
                        // action: SnackBarAction(
                        //   label: 'Xem giỏ hàng',
                        //   textColor: Colors.white,
                        //   onPressed: () {
                        //     Navigator.push(
                        //       context,
                        //       MaterialPageRoute(
                        //         builder: (context) =>
                        //             const ShowRoomCartScreen(),
                        //       ),
                        //     );
                        //   },
                        // ),
                      ),
                    );
                  }
                },
              ),
            ),

            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
