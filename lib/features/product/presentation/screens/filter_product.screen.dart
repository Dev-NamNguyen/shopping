import 'package:flutter/material.dart';
import 'package:line_awesome_flutter/line_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/widgets/molecules/icon_des.dart';
import 'package:vnb_ban_hang/core/widgets/organisms/custom_search_bar.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/filter.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/presentation/widgets/filter_product_widget.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';

class FilterProductScreen extends StatefulWidget {
  final String? groupProduct;

  const FilterProductScreen({super.key, this.groupProduct});

  @override
  State<FilterProductScreen> createState() => _FilterProductScreenState();
}

class _FilterProductScreenState extends State<FilterProductScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late FilterViewModel filterViewModel;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      filterViewModel.fetchFilters(widget.groupProduct ?? '');
    });
  }

  @override
  void dispose() {
    // Clear filter state khi rời khỏi trang filter
    filterViewModel.clearSelectedFilters(mounted);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    filterViewModel = context.watch<FilterViewModel>();
    final colors = context.resources.colors;
    final Size size = MediaQuery.of(context).size;
    return Scaffold(
      key: _scaffoldKey,
      endDrawer: Drawer(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(left: Radius.circular(0)),
        ),
        width: size.width * 0.9,
        child: FilterProductWidget(
          filters: filterViewModel.filters,
          initialSelected: filterViewModel.selectedFilters,
          onApply: (selected) {
            filterViewModel.setSelectedFilters(selected);
          },
        ),
      ),
      appBar: AppBar(
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back, color: colors.themeColor),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SimpleSearchDisplay(borderColor: colors.themeColor),
            ),
          ],
        ),
        actions: [
          IconDescription(
            description: 'Lọc',
            icon: LineAwesomeIcons.filter_solid,
            color: colors.itemColor2,
            onPressed: () {
              // Handle filter action
              _scaffoldKey.currentState?.openEndDrawer();
              print('Filter button pressed');
            },
          ),
          const SizedBox(width: 8),
        ],
        backgroundColor: colors.backgroundColor,
      ),
      body: Consumer2<ProductViewModel, FilterViewModel>(
        builder: (context, productViewModel, filterViewModel, _) {
          List products = productViewModel.displayedProducts;
          // Lọc theo giá đã chọn
          final selectedPrice =
              filterViewModel.selectedFilters['Chọn mức giá'] ?? [];
          if (selectedPrice.isNotEmpty) {
            products = products.where((product) {
              final price = product.price ?? 0.0;
              // Xử lý từng option giá
              for (final priceTag in selectedPrice) {
                if (priceTag.contains('dưới') && price < 1000000) return true;
                if (priceTag.contains('1 triệu') &&
                    price >= 1000000 &&
                    price <= 3000000) return true;
                if (priceTag.contains('3 triệu') &&
                    price >= 3000000 &&
                    price <= 5000000) return true;
                if (priceTag.contains('5 triệu') &&
                    price >= 5000000 &&
                    price <= 10000000) return true;
                if (priceTag.contains('trên') && price > 10000000) return true;
              }
              return false;
            }).toList();
          }
          if (productViewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (products.isEmpty) {
            return const Center(child: Text('Không có sản phẩm nào.'));
          }
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                leading: product.imageUrl != null
                    ? Image.network(
                        product.imageUrl!,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      )
                    : const Icon(Icons.image, size: 50),
                title: Text(product.name ?? ''),
                subtitle: Text('${product.price ?? ''} đ'),
                onTap: () {
                  // TODO: Navigate to product detail
                },
              );
            },
          );
        },
      ),
    );
  }
}
