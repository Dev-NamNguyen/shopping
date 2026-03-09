import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/product/domain/entities/product.entity.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/category_header.dart';

class BrandCollectionScreen extends StatefulWidget {
  final String brandName;
  final String logoUrl;

  const BrandCollectionScreen({
    super.key,
    required this.brandName,
    required this.logoUrl,
  });

  @override
  State<BrandCollectionScreen> createState() => _BrandCollectionScreenState();
}

class _BrandCollectionScreenState extends State<BrandCollectionScreen> {
  final ScrollController _scrollController = ScrollController();
  ProductEntity productEntity = ProductEntity(products: []);
  late ProductViewModel productViewModel;
  bool _centerTitle = true;
  bool _isFollowing = false;
  bool _isInitialized = false;
  bool _isLoading = false;
  late String _bannerImage;
  String _selectedCategory = "all";

  // Cache products by type for better performance
  final Map<String, List<ProductModel>> _productCache = {};
  final Map<String, double> _scrollPositionCache = {}; // Cache scroll positions
  List<ProductModel> _currentProducts = [];

  @override
  void initState() {
    super.initState();

    switch (widget.brandName.toLowerCase().trim()) {
      case "yonex":
        _bannerImage =
            "https://sieuthicaulong.vn/images/product-category/1683375307-Viktor_ax100_top.jpg";
        break;
      case "victor":
        _bannerImage =
            "https://cdn-5c84bc36-b681cbc1.mysagestore.com/a674d2192d65bfe4ff4891ff547adcbb/contents/carousel/1689126740-victor_ars100x_banner1.jpg";
        break;
      case "lining":
        _bannerImage =
            "https://cdn.media.amplience.net/i/frasersdev/LI-NING_BANNER_1920x960px?fmt=auto&upscale=false&w=991&h=496&sm=c&\$h-ttl\$";
        break;
      default:
        _bannerImage =
            "https://sieuthicaulong.vn/images/product-category/1683375307-Viktor_ax100_top.jpg";
        break;
    }

    _scrollController.addListener(() {
      if (_scrollController.position.pixels <= 0) {
        setState(() {
          _centerTitle = true;
        });
      } else {
        setState(() {
          _centerTitle = false;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (!_isInitialized && productEntity.products.isEmpty) {
      _isInitialized = true;
      productViewModel = context.read<ProductViewModel>();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadBrandData();
      });
    }
  }

  void _loadBrandData() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Load initial data for "all" category
      await _loadProductsByCategory(_selectedCategory);

      if (mounted) {
        setState(() {
          productEntity = ProductEntity(products: _currentProducts);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading brand data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadProductsByCategory(String category) async {
    // Create cache key combining category and brand
    final cacheKey = "${category}_${widget.brandName}";

    // If already cached, don't reload
    if (_productCache.containsKey(cacheKey)) {
      _currentProducts = _productCache[cacheKey] ?? [];
      return;
    }

    if (category == "all") {
      // Load all brand products
      await productViewModel.loadBrandProducts(widget.brandName);
      _productCache[cacheKey] =
          productViewModel.brandProduct.products.cast<ProductModel>();
    } else {
      // Load products by specific type and brand using fetchTypeProducts
      final result = await productViewModel.fetchTypeProducts(
        type: category,
        brand: widget.brandName,
      );
      _productCache[cacheKey] = result.products.cast<ProductModel>();
    }

    _currentProducts = _productCache[cacheKey] ?? [];
  }

  Future<void> _refreshBrandData() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      // Clear cache for current category and reload
      final cacheKey = "${_selectedCategory}_${widget.brandName}";
      _productCache.remove(cacheKey);
      await _loadProductsByCategory(_selectedCategory);

      if (mounted) {
        setState(() {
          productEntity = ProductEntity(products: _currentProducts);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error refreshing brand data: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _onCategorySelected(String category) async {
    if (_selectedCategory == category || _isLoading) return;

    // Save the current scroll position before changing the category
    _saveScrollPosition();

    // Check if the category already has data cached
    final cacheKey = "${category}_${widget.brandName}";
    final isNewCategory = !_productCache.containsKey(cacheKey);

    setState(() {
      _selectedCategory = category;
      _isLoading = true;
    });

    try {
      // Load products for the selected category
      await _loadProductsByCategory(category);

      if (mounted) {
        setState(() {
          productEntity = ProductEntity(products: _currentProducts);
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading category products: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }

    // Handle scroll position based on whether category is new or cached
    if (isNewCategory) {
      // New category: scroll to top
      _scrollToTop();
    } else {
      // Cached category: restore saved position
      _restoreScrollPosition(category);
    }
  }

  void _saveScrollPosition() {
    if (_scrollController.hasClients) {
      _scrollPositionCache[_selectedCategory] = _scrollController.offset;
    }
  }

  void _restoreScrollPosition(String category) {
    if (_scrollPositionCache.containsKey(category) &&
        _scrollController.hasClients) {
      final savedPosition = _scrollPositionCache[category]!;
      _scrollController.animateTo(
        savedPosition,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  void _scrollToTop() {
    if (_scrollController.hasClients) {
      // Scroll to the beginning of the product list, not the very top
      // This position is after the expanded app bar and headers
      const targetPosition = 230.0; // Approximate position after headers
      _scrollController.animateTo(
        targetPosition,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  String _getCategoryDisplayText() {
    final categoryNames = {
      'all': 'Tất cả sản phẩm',
      'racket': 'Vợt cầu lông',
      'shoes': 'Giày thể thao',
      'tee-shirt': 'Áo thể thao',
      'accessory': 'Phụ kiện',
    };

    final categoryName = categoryNames[_selectedCategory] ?? 'Sản phẩm';
    final productCount = productEntity.products.length;

    return '$categoryName ($productCount) • Sale ở cột trái';
  }

  @override
  Widget build(BuildContext context) {
    productViewModel = context.watch<ProductViewModel>();
    return Scaffold(
      body: Stack(
        children: [
          RefreshIndicator(
            onRefresh: _refreshBrandData,
            color: Colors.orange,
            backgroundColor: Colors.white,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverAppBar(
                  expandedHeight: 200,
                  floating: false,
                  pinned: true,
                  backgroundColor: Colors.white,
                  flexibleSpace: FlexibleSpaceBar(
                    centerTitle: _centerTitle,
                    title: Row(
                      children: [
                        SizedBox(
                          width: 25,
                          height: 25,
                          child: CircleAvatar(
                            backgroundImage: NetworkImage(widget.logoUrl),
                            radius: 40,
                            backgroundColor: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          "Sản Phẩm ${widget.brandName}",
                          style: TextStyle(
                            color: !_centerTitle ? Colors.black : Colors.white,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          _bannerImage,
                          fit: BoxFit.cover,
                          alignment:
                              widget.brandName.toLowerCase().trim() == "victor"
                                  ? Alignment.center
                                  : Alignment.topLeft,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(color: Colors.grey),
                        ),
                        Container(color: Colors.black.withOpacity(0.4)),
                      ],
                    ),
                  ),
                ),
                SliverList(
                  delegate: SliverChildListDelegate([
                    Container(
                      padding: const EdgeInsets.all(5),
                      color: Colors.orange.shade50,
                      child: Row(
                        children: [
                          Icon(
                            Icons.star,
                            color: context.resources.colors.themeColor,
                          ),
                          const SizedBox(width: 4),
                          const Text("4.9/5.0  |  421k Người theo dõi"),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                setState(() {
                                  _isFollowing = !_isFollowing;
                                });
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:
                                    _isFollowing ? Colors.white : Colors.orange,
                                foregroundColor:
                                    _isFollowing ? Colors.black : Colors.white,
                              ),
                              child: Text(
                                _isFollowing ? "Đã theo dõi" : "Theo dõi",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ]),
                ),
                // Add category filter as sticky header
                SliverPersistentHeader(
                  pinned: true,
                  delegate: CategoryHeader(child: _buildBrandCategoryFilter()),
                ),
                // Add sorting info header if there are products
                if (productEntity.products.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Container(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.local_offer_outlined,
                            size: 16,
                            color: Colors.orange.shade700,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _getCategoryDisplayText(),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.orange.shade700,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                _buildBrandProductsContent(),
              ],
            ),
          ),
          // Loading overlay when refreshing data
          if (_isLoading && productEntity.products.isNotEmpty)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 4,
                child: const LinearProgressIndicator(),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _isLoading ? null : _refreshBrandData,
        backgroundColor: Colors.orange,
        child: _isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Icon(Icons.refresh, color: Colors.white),
        tooltip: 'Làm mới dữ liệu',
      ),
    );
  }

  Widget _buildBrandCategoryFilter() {
    final categories = [
      {'key': 'all', 'label': 'Tất cả', 'icon': Icons.grid_view},
      {'key': 'racket', 'label': 'Vợt', 'icon': Icons.sports_tennis},
      {'key': 'shoes', 'label': 'Giày', 'icon': Icons.directions_run},
      {'key': 'tee-shirt', 'label': 'Áo', 'icon': Icons.checkroom},
      {'key': 'accessory', 'label': 'Phụ kiện', 'icon': Icons.shopping_bag},
    ];

    return Container(
      color: Colors.white,
      child: Container(
        height: 60,
        margin: const EdgeInsets.symmetric(vertical: 8),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: categories.length,
          separatorBuilder: (_, __) => const SizedBox(width: 12),
          itemBuilder: (context, index) {
            final category = categories[index];
            final isSelected = _selectedCategory == category['key'];
            final isLoadingThis = _isLoading && isSelected;

            return GestureDetector(
              onTap: isLoadingThis
                  ? null
                  : () => _onCategorySelected(category['key'] as String),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.orange : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? Colors.orange : Colors.grey.shade300,
                    width: 1,
                  ),
                  boxShadow: [
                    if (isSelected)
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoadingThis)
                      SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    else
                      Icon(
                        category['icon'] as IconData,
                        size: 18,
                        color: isSelected ? Colors.white : Colors.grey.shade600,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      category['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey.shade700,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildBrandProductsContent() {
    if (_isLoading && productEntity.products.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(
                'Đang tải sản phẩm ${widget.brandName}...',
                style: const TextStyle(fontSize: 16),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isLoading && productEntity.products.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 16),
              Text(
                'Không có sản phẩm nào từ ${widget.brandName}',
                style: TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    // Simple arrangement: ALL sale products in left column (even indices), regular products in right column (odd indices)
    final List<dynamic> arrangedProducts = [];
    final saleProducts =
        productEntity.products.where((p) => (p.discount ?? 0) > 0).toList();
    final regularProducts =
        productEntity.products.where((p) => (p.discount ?? 0) == 0).toList();

    // Sort sale products by discount percentage (highest first)
    saleProducts.sort((a, b) => (b.discount ?? 0).compareTo(a.discount ?? 0));

    // Determine the maximum number of items to arrange
    int maxItems = saleProducts.length + regularProducts.length;
    int saleIndex = 0;
    int regularIndex = 0;

    // Fill positions: even (0,2,4...) = sale, odd (1,3,5...) = regular
    for (int i = 0; i < maxItems; i++) {
      if (i % 2 == 0) {
        // Even position (left column) - add sale product if available
        if (saleIndex < saleProducts.length) {
          arrangedProducts.add(saleProducts[saleIndex]);
          saleIndex++;
        } else {
          // No more sale products, use regular product
          if (regularIndex < regularProducts.length) {
            arrangedProducts.add(regularProducts[regularIndex]);
            regularIndex++;
          }
        }
      } else {
        // Odd position (right column) - add regular product if available
        if (regularIndex < regularProducts.length) {
          arrangedProducts.add(regularProducts[regularIndex]);
          regularIndex++;
        } else {
          // No more regular products, use sale product
          if (saleIndex < saleProducts.length) {
            arrangedProducts.add(saleProducts[saleIndex]);
            saleIndex++;
          }
        }
      }
    }

    return SliverPadding(
      padding: const EdgeInsets.all(8.0),
      sliver: SliverMasonryGrid.count(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childCount: arrangedProducts.length,
        itemBuilder: (context, index) {
          final product = arrangedProducts[index];
          return _buildProductCard(product, index);
        },
      ),
    );
  }

  Widget _buildProductCard(ProductModel product, int index) {
    final hasDiscount = (product.discount ?? 0) > 0;
    final originalPrice = product.price ?? 0.0;
    final finalPrice = hasDiscount
        ? originalPrice * (1 - (product.discount ?? 0) / 100)
        : originalPrice;

    return Container(
      margin: const EdgeInsets.only(bottom: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.pushNamed(
              context,
              RouteNames.productDetail,
              arguments: {"url": product.link ?? ""},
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
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                    child: Container(
                      height: 180,
                      width: double.infinity,
                      color: Colors.grey.shade50,
                      child: Image.network(
                        product.imageUrl ??
                            "https://cdn.shopvnb.com/img/300x300/uploads/san_pham/vot-cau-long-vnb-v200-xanh-2.webp",
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) => Container(
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              topRight: Radius.circular(16),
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
                  // Hot badge for sale products in left column (enhanced)
                  if (index % 2 == 0 && hasDiscount)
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
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.local_fire_department,
                              size: 12,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 2),
                            const Text(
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
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product name with better typography
                    Text(
                      product.name ?? "Sản phẩm ${index + 1}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.3,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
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
                                  fontSize: 16,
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
                          "Đã bán ${(index + 1) * 12}",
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
