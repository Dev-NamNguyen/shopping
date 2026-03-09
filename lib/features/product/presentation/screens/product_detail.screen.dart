import 'dart:convert';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/cart/presentation/screens/show_room_cart.screen.dart';
import 'package:vnb_ban_hang/features/product/data/models/info_product.model.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/product/data/models/product_detail.model.dart';
import 'package:vnb_ban_hang/features/product/data/models/variant_product.model.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_detail.entity.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product_rating.entity.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product_detail.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/product_bottom_sheet.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/product_description.dart';

import '../widgets/installment_promotion_widget.dart';

enum KeyMenuAction {
  backToMain("Quay về trang chủ"),
  shareLink("Chia sẻ liên kết");

  final String value;

  const KeyMenuAction(this.value);
}

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late ProductDetailViewModel productDetailViewModel;
  late ProductViewModel productViewModel;
  late ProductDetailEntity? productEntity;
  ProductRatingEntity? _productRating;
  List<VariantProductModel> _variantProducts = [];
  InfoProductModel _infoProduct = InfoProductModel();
  List<String> _descriptionProduct = [];
  Map<String, String> _specificationMap = {};

  List<String> imgList = [];
  List<String> promotions = [];
  String _currentVariantKey = "default"; // Track current variant for unique key

  @override
  void initState() {
    super.initState();
    // Khởi tạo CartManager
    CartManager().initialize();

    Future.microtask(() async {
      await productDetailViewModel.loadProductDetail();
      productEntity = productDetailViewModel.productDetail;

      if (productEntity != null) {
        _infoProduct = InfoProductModel(
          idProduct: productDetailViewModel.idProduct,
          name: productEntity!.productDetail!.name,
          brand: productEntity!.productDetail!.brand,
          status: productEntity!.productDetail!.status,
          price: productEntity!.productDetail!.price,
          oldPrice: productEntity!.productDetail!.oldPrice,
          description: productEntity!.productDetail!.description,
          specification: productEntity!.productDetail!.specificationMap,
          variantProduct: productEntity!.productDetail!.variantProducts,
          type: productEntity!.productDetail!.type,
          images: productEntity!.productDetail!.thumbNailsURLs,
        );
      }

      await productDetailViewModel.loadProductRating();
      _productRating = productDetailViewModel.productRating;

      // Set first variant as active
      for (final variant in productEntity!.productDetail!.variantProducts!) {
        if (variant.images.isEmpty) {
          variant.images.add(variant.image);
          _variantProducts.add(variant);
          continue;
        }

        _variantProducts.add(variant);
      }

      // Loại bỏ các variant không có ảnh => để tránh lỗi hiển thị
      _variantProducts.removeWhere((v) => v.image.isEmpty);

      // Sắp xếp theo images giam dần
      _variantProducts.sort(
        (a, b) => b.images.length.compareTo(a.images.length),
      );

      setState(() {
        if (!mounted) return;
        _descriptionProduct = productEntity!.productDetail!.description.split(
          '\n',
        );
        _specificationMap =
            productEntity!.productDetail!.specificationMap ?? {};
        if (_variantProducts.isNotEmpty) {
          _variantProducts[0].isActive = true;
          // Set info for the first active variant instead of default product
          setInfo(variantProduct: _variantProducts[0]);
        } else {
          // Only use default product images if no variants
          setInfo(productDetail: productEntity!.productDetail);
        }

        promotions = productEntity!.productDetail!.promotions ?? [];
      });
    });
  }

  Widget _iconStatus(String status) {
    if (status.toLowerCase().trim() == "còn hàng") {
      return const Icon(Icons.check_circle, color: Colors.green);
    }

    return const Icon(Icons.cancel, color: Colors.red);
  }

  void setInfo({
    ProductDetailModel? productDetail,
    VariantProductModel? variantProduct,
  }) {
    if (variantProduct != null) {
      // Create unique key for this variant
      _currentVariantKey =
          "variant-${variantProduct.colorName}-${variantProduct.images.length}";

      // Convert small images to large images for carousel
      final largeImages = variantProduct.images.map((url) {
        // Replace 50x50 with larger size for better quality
        final largeUrl = url
            .replaceAll('/img/50x50/', '/img/600x600/')
            .replaceAll('/img/100x100/', '/img/600x600/')
            .replaceAll('/img/200x200/', '/img/600x600/');

        return largeUrl;
      }).toList();

      _infoProduct.price = variantProduct.price;
      _infoProduct.oldPrice = variantProduct.oldPrice;
      _infoProduct.images = largeImages;
      return;
    }

    _currentVariantKey = "default-product";

    _infoProduct.price = productDetail?.price ?? 0;
    _infoProduct.oldPrice = productDetail?.oldPrice ?? 0;
    _infoProduct.images = List<String>.from(
      productDetail?.thumbNailsURLs ?? [],
    ); // Create new list
  }

  void handleMenuClick(String value) async {
    if (value == KeyMenuAction.backToMain.value) {
      Navigator.of(context).popUntil((route) => route.isFirst);
      return;
    }

    if (value == KeyMenuAction.shareLink.value) {
      SharePlus.instance.share(
        ShareParams(
          text:
              "https://dev-phuong.shopvnb.com:2704/vnbProduct?id=${Uri.parse(productDetailViewModel.getIdProduct).pathSegments.last}",
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;
    productDetailViewModel = context.watch<ProductDetailViewModel>();
    productViewModel = context.watch<ProductViewModel>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.backgroundColor,
        centerTitle: false,
        actions: [
          ValueListenableBuilder<List<CartModel>>(
            valueListenable: CartManager().cartItems,
            builder: (context, cartItems, child) {
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ShowRoomCartScreen(),
                    ),
                  );
                },
                icon: Badge(
                  isLabelVisible: cartItems.isNotEmpty,
                  textStyle: const TextStyle(color: Colors.white, fontSize: 10),
                  label: Text('${CartManager().getTotalQuantity()}'),
                  child: Icon(Icons.shopping_cart, color: colors.themeColor),
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: handleMenuClick,
            position: PopupMenuPosition.under,
            itemBuilder: (BuildContext context) => [
              PopupMenuItem(
                value: KeyMenuAction.backToMain.value,
                child: Text(KeyMenuAction.backToMain.value),
              ),
              PopupMenuItem(
                value: KeyMenuAction.shareLink.value,
                child: Text(KeyMenuAction.shareLink.value),
              ),
            ],
          ),
        ],
      ),
      backgroundColor: Colors.white,
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Các nút hành động
              Row(
                children: [
                  // Nút Thêm vào giỏ
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        showProductBottomSheet(context);
                      },
                      // icon: const Icon(Icons.add_shopping_cart, size: 18),
                      label: const Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          Icon(Icons.add_shopping_cart, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Thêm vào giỏ',
                            style: TextStyle(color: Color(0xFF007BFF)),
                          ),
                        ],
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF007BFF)),
                        foregroundColor: const Color(0xFF007BFF),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 5),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Nút Mua ngay
                  Expanded(
                    flex: 1,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Mở bottom sheet với chế độ thanh toán ngay
                        showProductBottomSheet(context, isDirectPayment: true);
                      },
                      label: const Wrap(
                        alignment: WrapAlignment.center,
                        children: [Text('Mua ngay')],
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.resources.colors.themeColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 2,
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Nút Mua ngay
                  Expanded(
                    flex: 1,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        // Hiển thị popup Trả chậm
                        showDialog(
                          context: context,
                          builder: (context) =>
                              const InstallmentPromotionWidget(),
                        );
                      },
                      label: const Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          Text('Trả chậm'),
                          Icon(Icons.keyboard_arrow_down_sharp),
                        ],
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF007BFF),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 2,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                LandingImagesProduct(
                  key: ValueKey(_currentVariantKey),
                  images: _infoProduct.images,
                ),
                if (_variantProducts.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Phân loại sản phẩm',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          height: 90,
                          child: ListView.builder(
                            itemCount: _variantProducts.length,
                            scrollDirection: Axis.horizontal,
                            itemBuilder: (context, index) {
                              const thumbSize = 45;
                              final dpr = MediaQuery.of(
                                context,
                              ).devicePixelRatio;
                              final cachePx = (thumbSize * dpr).round();
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    // Reset all variants to inactive
                                    _variantProducts
                                        .where((v) => v.isActive == true)
                                        .first
                                        .isActive = false;
                                    _variantProducts[index].isActive = true;
                                    imgList = _variantProducts[index].images;
                                    setInfo(
                                      variantProduct: _variantProducts[index],
                                    );
                                  });
                                },
                                child: Container(
                                  width:
                                      _variantProducts[index].isActive ?? false
                                          ? 130
                                          : 100,
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                    vertical: 6,
                                  ),
                                  // padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: _variantProducts[index].isActive ??
                                              false
                                          ? Colors.orange
                                          : Colors.grey.shade300,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    boxShadow: [
                                      if (_variantProducts[index].isActive ??
                                          false)
                                        BoxShadow(
                                          color: Colors.orange.withOpacity(0.2),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                    ],
                                    color: Colors.white,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(6),
                                        child: Image(
                                          key: ValueKey(
                                            'thumb-${_variantProducts[index].colorName}-$index-${_variantProducts[index].images.isNotEmpty ? _variantProducts[index].images[0] : 'default'}',
                                          ),
                                          image: ResizeImage(
                                            NetworkImage(
                                              convertImageUrl(
                                                _variantProducts[index]
                                                        .images
                                                        .isNotEmpty
                                                    ? _variantProducts[index]
                                                        .images[0]
                                                    : 'https://cdn.shopvnb.com/uploads/gallery/vot-cau-long-victor-tk-ultramantiga-chinh-hang-5_1752431739.webp',
                                                targetSize: '300x300',
                                              ),
                                            ),
                                            width: cachePx,
                                            height: cachePx,
                                          ),
                                          width: thumbSize.toDouble(),
                                          height: thumbSize.toDouble(),
                                          fit: BoxFit.cover,
                                          filterQuality: FilterQuality.high,
                                          gaplessPlayback: true,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Constrain width for text to avoid overflow
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              _variantProducts[index].colorName,
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              // optional
                                              softWrap: true,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.black87,
                                                fontSize: 12,
                                              ),
                                            ),
                                            // ...existing code...
                                            if (_variantProducts[index]
                                                    .isActive ??
                                                false)
                                              const Padding(
                                                padding: EdgeInsets.only(
                                                  left: 4,
                                                ),
                                                child: Icon(
                                                  Icons.check_circle,
                                                  color: Colors.green,
                                                  size: 16,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                            shrinkWrap: true,
                          ),
                        ),
                        const Divider(),
                      ],
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.orange.shade50,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _infoProduct.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Text('Mã sản phẩm: ${productEntity != null ? productEntity.productDetail!.sku : ""}'),
                      const SizedBox(height: 6),
                      Text(
                        convertValueToVND(_infoProduct.price),
                        style: TextStyle(
                          color: context.resources.colors.themeColor,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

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
                              text: convertValueToVND(_infoProduct.oldPrice),
                              style: const TextStyle(
                                decoration: TextDecoration.lineThrough,
                                fontSize: 14,
                                color: Colors.black54,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      // Container(
                      //   padding: const EdgeInsets.symmetric(
                      //       horizontal: 8, vertical: 4),
                      //   decoration: BoxDecoration(
                      //       color: Colors.red,
                      //       borderRadius: BorderRadius.circular(4)),
                      //   child: Text(
                      //       '${(100 - ((_infoProduct.price * 100) / _infoProduct.oldPrice).toInt())}% giảm giá',
                      //       style: const TextStyle(color: Colors.white)),
                      // ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(
                            Icons.store,
                            color: context.resources.colors.themeColor,
                          ),
                          const SizedBox(width: 6),
                          Text('Thương hiệu: ${_infoProduct.brand}'),
                          const SizedBox(width: 12),
                          _iconStatus(_infoProduct.status),
                          const SizedBox(width: 6),
                          Text(_infoProduct.status),
                        ],
                      ),
                    ],
                  ),
                ),
                if (promotions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 6,
                        horizontal: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(width: 6),
                          Text(
                            'ƯU ĐÃI',
                            style: TextStyle(
                              color: context.resources.colors.themeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 6),
                          ...promotions.map(
                            (promo) => Padding(
                              padding: const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                promo,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: colors.itemColor,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Divider(),
                if (_specificationMap.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Thông số kỹ thuật',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                          ),
                          child: Column(
                            children: _specificationMap.entries
                                .map(
                                  (entry) => _buildRow(entry.key, entry.value),
                                )
                                .toList(),
                          ),
                        ),
                        const Divider(),
                      ],
                    ),
                  ),
                if (_descriptionProduct.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: ProductDescription(
                      descriptionProduct: _descriptionProduct,
                    ),
                  ),
                const Divider(),
                if (_productRating != null)
                  // UI đánh giá sản phẩm theo style Figma
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Đánh giá sản phẩm',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber.shade50,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    _productRating?.info?.score ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                      color: Colors.orange,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.star,
                                    color: Colors.orange,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_productRating?.info?.total ?? "0"} đánh giá',
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 12),

                        if (_productRating?.info?.items != null &&
                            _productRating!.info!.items.isNotEmpty)
                          // Slide các review
                          SizedBox(
                            height: 160,
                            child: PageView.builder(
                              itemCount:
                                  _productRating?.info?.items.length ?? 0,
                              controller: PageController(
                                viewportFraction: 0.95,
                              ),
                              itemBuilder: (context, index) {
                                final item = _productRating?.info?.items[index];
                                return Card(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  elevation: 2,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor: Colors.grey.shade200,
                                          child: Text(
                                            item!.name.isNotEmpty
                                                ? item.name[0].toUpperCase()
                                                : '',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 18,
                                              color: Colors.black,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(
                                                    item.name,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    item.date,
                                                    style: const TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: List.generate(
                                                  5,
                                                  (i) => Icon(
                                                    i < item.rating
                                                        ? Icons.star
                                                        : Icons.star_border,
                                                    color: Colors.orange,
                                                    size: 18,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                item.comment,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.black87,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        // Rating summary giống hình mẫu
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: const [
                                BoxShadow(color: Colors.black12, blurRadius: 4),
                              ],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Cột rating bar
                                Expanded(
                                  flex: 2,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: List.generate(5, (i) {
                                      int star = 5 - i;
                                      double percent =
                                          _productRating?.info?.averageRating ??
                                              0.0;
                                      return Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 2,
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              '$star',
                                              style: const TextStyle(
                                                fontSize: 13,
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            const Icon(
                                              Icons.star,
                                              color: Colors.amber,
                                              size: 15,
                                            ),
                                            const SizedBox(width: 4),
                                            Expanded(
                                              child: LinearProgressIndicator(
                                                value: percent,
                                                minHeight: 7,
                                                backgroundColor:
                                                    Colors.grey.shade200,
                                                valueColor:
                                                    const AlwaysStoppedAnimation<
                                                        Color>(Colors.teal),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }),
                                  ),
                                ),
                                const SizedBox(width: 18),
                                // Điểm trung bình và tổng số review
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      _productRating?.info?.score
                                              .split('/')
                                              .first ??
                                          '0.0',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 36,
                                        color: Colors.black,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: List.generate(5, (i) {
                                        double score = double.tryParse(
                                              _productRating?.info?.score
                                                      .split('/')
                                                      .first ??
                                                  '0',
                                            ) ??
                                            0;
                                        return Icon(
                                          i < score.round()
                                              ? Icons.star
                                              : Icons.star_border,
                                          color: Colors.amber,
                                          size: 18,
                                        );
                                      }),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_productRating?.info?.total ?? "0"} Reviews',
                                      style: const TextStyle(
                                        fontSize: 15,
                                        color: Colors.black,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                const Text(
                  "Sản phẩm liên quan",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                _buildProductGrid(),
              ],
            ),
          ),

          // Container(
          //   padding: const EdgeInsets.all(12),
          //   decoration: const BoxDecoration(
          //       color: Colors.white,
          //       boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
          //   child: Row(
          //     children: [
          //       Expanded(
          //         child: ElevatedButton(
          //           style:
          //               ElevatedButton.styleFrom(backgroundColor: Colors.red),
          //           onPressed: () {},
          //           child: const Text('Mua ngay 529.000 ₫'),
          //         ),
          //       ),
          //     ],
          //   ),
          // ),
        ],
      ),
    );
  }

  Widget _buildRow(String title, String value) {
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(value, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }

  void showProductBottomSheet(
    BuildContext context, {
    bool isDirectPayment = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.8,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ProductBottomSheet(
            infoProduct: _infoProduct,
            isDirectPayment: isDirectPayment,
          ),
        );
      },
    );
  }

  void showPromotionPopup(BuildContext context, List<String> promotions) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// Tiêu đề
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Ưu Đãi Khi Mua Hàng",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                /// Danh sách ưu đãi
                Expanded(
                  child: ListView.builder(
                    itemCount: promotions.length,
                    itemBuilder: (context, index) {
                      String item = promotions[index];
                      String icon = '';
                      String content = item;

                      if (item.startsWith("✔") || item.startsWith("✅")) {
                        icon = "✅";
                        content = item.replaceFirst(RegExp(r'[✔✅]\s?'), '');
                      } else if (item.startsWith("🎁")) {
                        icon = "🎁";
                        content = item.replaceFirst(RegExp(r'🎁\s?'), '');
                      }

                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(icon, style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                content,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductGrid() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Colors.white],
        ),
      ),
      child: MasonryGridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        padding: const EdgeInsets.symmetric(vertical: 16),
        itemCount: productViewModel.displayedProducts.take(8).toList().length,
        itemBuilder: (context, index) {
          final p = productViewModel.displayedProducts[index];

          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: Duration(milliseconds: 400 + (index % 6) * 100),
            curve: Curves.easeOutBack,
            builder: (context, double value, Widget? child) {
              // Ensure opacity is within valid range
              final clampedValue = value.clamp(0.0, 1.0);
              return Transform.scale(
                scale: clampedValue,
                child: Opacity(opacity: clampedValue, child: child!),
              );
            },
            child: _buildShopProductCard(p, index),
          );
        },
      ),
    );
  }

  Widget _buildShopProductCard(ProductModel product, int index) {
    final hasDiscount = (product.discount ?? 0) > 0;
    final originalPrice = product.price ?? 0.0;
    final finalPrice = hasDiscount
        ? originalPrice * (1 - (product.discount ?? 0) / 100)
        : originalPrice;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 16,
            offset: const Offset(0, 6),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            final productId = Uri.dataFromString(
              product.link ?? "",
              encoding: Encoding.getByName('utf-8') ?? utf8,
            ).pathSegments.last;
            Navigator.pushNamed(
              context,
              RouteNames.productDetail,
              arguments: {"id": productId},
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image section
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(10),
                      topRight: Radius.circular(10),
                    ),
                    child: Container(
                      height: 190,
                      width: double.infinity,
                      color: Colors.grey.shade50,
                      child: Image.network(
                        product.imageUrl ??
                            "https://cdn.shopvnb.com/img/300x300/uploads/san_pham/vot-cau-long-vnb-v200-xanh-2.webp",
                        fit: BoxFit.cover,
                        // Improve clarity by decoding at display size
                        filterQuality: FilterQuality.high,
                        gaplessPlayback: true,
                        cacheWidth: (MediaQuery.of(context).size.width *
                                MediaQuery.of(context).devicePixelRatio)
                            .round(),
                        cacheHeight:
                            (190 * MediaQuery.of(context).devicePixelRatio)
                                .round(),
                        errorBuilder: (context, error, stackTrace) => Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(10),
                              topRight: Radius.circular(10),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 48,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Ảnh sản phẩm",
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  // Enhanced discount badge
                  if (hasDiscount)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Colors.red.shade400, Colors.red.shade600],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(
                          "-${product.discount}%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  // Hot badge for products with discount or featured products (enhanced)
                  if (hasDiscount || index % 5 == 0)
                    Positioned(
                      top: 12,
                      right: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.orange.shade400,
                              Colors.orange.shade600,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.orange.withOpacity(0.4),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              size: 12,
                              color: Colors.white,
                            ),
                            SizedBox(width: 2),
                            Text(
                              "HOT",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              // Enhanced content section
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name with better typography
                    Text(
                      product.name ?? "Sản phẩm ${index + 1}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Enhanced price section
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (hasDiscount) ...[
                                Text(
                                  convertValueToVND(originalPrice),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade500,
                                    decoration: TextDecoration.lineThrough,
                                    decorationColor: Colors.grey.shade400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                              ],
                              Text(
                                convertValueToVND(finalPrice),
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: hasDiscount
                                      ? Colors.red.shade600
                                      : Colors.orange.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Enhanced rating and sold section
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.star,
                                size: 12,
                                color: Colors.amber.shade600,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                "4.${(index % 9) + 1}",
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.amber.shade700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        Text(
                          "Đã bán ${(index + 1) * 15}",
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LandingImagesProduct extends StatefulWidget {
  final List<String> images;
  const LandingImagesProduct({super.key, required this.images});

  @override
  State<LandingImagesProduct> createState() => _LandingImagesProductState();
}

class _LandingImagesProductState extends State<LandingImagesProduct> {
  final CarouselSliderController _carouselController =
      CarouselSliderController();
  int _currentImg = 0;

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.of(context).devicePixelRatio;
    final screenWidth = MediaQuery.of(context).size.width;
    final cacheWidthPx = (screenWidth * dpr).round();
    final cacheHeightPx = (450 * dpr).round(); // Increased cache height

    return Stack(
      children: [
        CarouselSlider(
          items: widget.images.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            // Convert to high quality image
            final highQualityUrl = convertImageUrl(item, targetSize: '600x600');

            return Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade50,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image(
                    key: ValueKey(
                      'carousel-${widget.images.hashCode}-$index-$highQualityUrl',
                    ),
                    image: ResizeImage(
                      NetworkImage(highQualityUrl),
                      width: cacheWidthPx,
                      height: cacheHeightPx,
                    ),
                    fit: BoxFit.contain, // Maintain natural aspect ratio
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: Colors.grey.shade50,
                        alignment: Alignment.center,
                        child: const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade100,
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.broken_image,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
          carouselController: _carouselController,
          options: CarouselOptions(
            height: 350, // Increased height for better display
            viewportFraction: 1.0,
            enableInfiniteScroll: true,
            initialPage: _currentImg,
            onPageChanged: (index, reason) {
              setState(() {
                _currentImg = index;
              });
            },
          ),
        ),
        Positioned(
          bottom: 10,
          right: 10,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.8),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_currentImg + 1}/${widget.images.length}',
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }
}
