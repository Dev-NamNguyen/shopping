import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';

class SearchResultsScreen extends StatefulWidget {
  final String searchQuery;

  const SearchResultsScreen({super.key, required this.searchQuery});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<ProductModel> searchResults = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _searchController.text = widget.searchQuery;
    // Delay search để đảm bảo context đã sẵn sàng
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _performSearch(widget.searchQuery);
    });
  }

  void _performSearch(String query) {
    setState(() {
      isLoading = true;
    });

    final productViewModel = context.read<ProductViewModel>();

    // Nếu chưa có products, thử load data trước
    if (productViewModel.displayedProducts.isEmpty &&
        !productViewModel.isLoading) {
      productViewModel.initialize().then((_) {
        _performSearchInternal(query, productViewModel.displayedProducts);
      });
    } else {
      _performSearchInternal(query, productViewModel.displayedProducts);
    }
  }

  void _performSearchInternal(String query, List<ProductModel> allProducts) {
    print('🔍 Debug Search:');
    print('  - Query: "$query"');
    print('  - Total products available: ${allProducts.length}');

    if (allProducts.isEmpty) {
      print('  ❌ No products available for search!');
      setState(() {
        searchResults = [];
        isLoading = false;
      });
      return;
    }

    print(
      '  - First few products: ${allProducts.take(3).map((p) => '"${p.name}"').toList()}',
    );
    print('  - Search query lowercase: "${query.toLowerCase()}"');

    // Tìm kiếm sản phẩm dựa trên query
    final filteredProducts = allProducts.where((product) {
      final productName = product.name?.toLowerCase() ?? '';
      final searchQuery = query.toLowerCase();
      final matches = productName.contains(searchQuery);

      // Debug mỗi sản phẩm
      print(
        '    - Checking: "${product.name}" -> "${productName}" contains "${searchQuery}" = $matches',
      );

      return matches;
    }).toList();

    print('  - Filtered results: ${filteredProducts.length}');
    if (filteredProducts.isNotEmpty) {
      print('  - Results: ${filteredProducts.map((p) => p.name).toList()}');
    }

    setState(() {
      searchResults = filteredProducts;
      isLoading = false;
    });

    print(
      '✅ Search completed: "$query" - Found ${filteredProducts.length} products',
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;

    // Watch ProductViewModel để tự động update khi data thay đổi
    final productViewModel = context.watch<ProductViewModel>();

    // Nếu products vừa được load và chưa có search results, thực hiện search lại
    if (!isLoading &&
        searchResults.isEmpty &&
        productViewModel.displayedProducts.isNotEmpty &&
        widget.searchQuery.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _performSearchInternal(
          widget.searchQuery,
          productViewModel.displayedProducts,
        );
      });
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: SafeArea(
        child: Column(
          children: [
            // Search Bar Section
            _buildSearchBar(colors),

            // Results Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Search By Header with Filter
                    _buildSearchHeader(colors),

                    const SizedBox(height: 16),

                    // Results List
                    if (isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (searchResults.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(32),
                          child: Column(
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'Không tìm thấy sản phẩm nào',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: searchResults.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final product = searchResults[index];
                          return _buildProductCard(product, colors);
                        },
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(ColorsBase colors) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          // Back Button
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back_ios, size: 18),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),

          const SizedBox(width: 12),

          // Search TextField
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search items',
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (value) {
                  if (value.isNotEmpty) {
                    _performNewSearch(value);
                  }
                },
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Search Button
          Container(
            decoration: BoxDecoration(
              color: colors.themeColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.search, color: Colors.white),
              onPressed: () {
                if (_searchController.text.isNotEmpty) {
                  _performNewSearch(_searchController.text);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchHeader(ColorsBase colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Tìm kiếm theo'.toUpperCase(),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        TextButton.icon(
          onPressed: () {
            _showFilterDialog();
          },
          icon: Icon(Icons.tune, size: 18, color: colors.themeColor),
          label: Text(
            'Lọc',
            style: TextStyle(
              color: colors.themeColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildProductCard(ProductModel product, ColorsBase colors) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          print('🔗 Navigating to product detail: ${product.name}');
          print('   - Product link: ${product.link}');

          if (product.link != null && product.link!.isNotEmpty) {
            Navigator.pushNamed(
              context,
              RouteNames.productDetail,
              arguments: {'id': Uri.parse(product.link!).pathSegments.last},
            );
          } else {
            print('❌ Product link is null or empty for: ${product.name}');
            // Fallback: show dialog
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Lỗi'),
                content: const Text(
                  'Không thể mở chi tiết sản phẩm. Vui lòng thử lại sau.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('OK'),
                  ),
                ],
              ),
            );
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade100,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    product.imageUrl ?? '',
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: Colors.grey.shade200,
                        child: Icon(
                          Icons.image_not_supported,
                          color: Colors.grey.shade400,
                          size: 40,
                        ),
                      );
                    },
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Product Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Product Name
                    Text(
                      product.name ?? 'Tên sản phẩm',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),

                    const SizedBox(height: 8),

                    // Brand
                    if (product.brands != null && product.brands!.isNotEmpty)
                      Text(
                        product.brands!.first,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),

                    const SizedBox(height: 8),

                    // Rating (mock data for now)
                    Row(
                      children: [
                        ...List.generate(5, (index) {
                          return Icon(
                            Icons.star,
                            size: 16,
                            color: index < 4 // Mock 4-star rating
                                ? colors.themeColor
                                : Colors.grey.shade300,
                          );
                        }),
                        const SizedBox(width: 8),
                        Text(
                          '(${(product.price ?? 0) > 1000000 ? '50+' : '100+'})', // Mock reviews
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    // Price
                    Text(
                      convertValueToVND(product.price ?? 0),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.themeColor,
                      ),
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

  void _performNewSearch(String query) {
    // Update search results based on new query
    setState(() {
      _searchController.text = query;
    });

    // Perform actual search
    _performSearch(query);
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 50,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Bộ lọc tìm kiếm',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            // Add filter options here
            const Text('Các tùy chọn bộ lọc sẽ được thêm ở đây'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Áp dụng'),
            ),
          ],
        ),
      ),
    );
  }
}
