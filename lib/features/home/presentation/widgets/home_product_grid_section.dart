import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product.viewmodel.dart';
import 'package:vnb_ban_hang/features/product/data/models/product.model.dart';
import 'package:vnb_ban_hang/features/home/presentation/widgets/product_card_widget.dart';

class HomeProductGridSection extends StatefulWidget {
  final ProductViewModel productViewModel;

  const HomeProductGridSection({super.key, required this.productViewModel});

  @override
  State<HomeProductGridSection> createState() => _HomeProductGridSectionState();
}

class _HomeProductGridSectionState extends State<HomeProductGridSection> {
  @override
  Widget build(BuildContext context) {
    final products = widget.productViewModel.product.products;

    if (widget.productViewModel.isLoading && products.isEmpty) {
      return const SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    if (products.isEmpty) {
      return const SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: Center(child: Text('Không có sản phẩm nào')),
        ),
      );
    }

    // Arrange products like in BrandDetailScreen: sale products in left column, regular in right
    final List<ProductModel> arrangedProducts = [];
    final saleProducts = products.where((p) => (p.discount ?? 0) > 0).toList();
    final regularProducts =
        products.where((p) => (p.discount ?? 0) == 0).toList();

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
          return ProductCardWidget(product: product, index: index);
        },
      ),
    );
  }
}
