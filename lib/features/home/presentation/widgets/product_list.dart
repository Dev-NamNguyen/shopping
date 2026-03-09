import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/home/domain/entities/product.entity.dart';
import 'package:vnb_ban_hang/features/home/presentation/widgets/product_list_item.dart';

class ProductList extends StatelessWidget {
  final List<ProductEntity> products;
  const ProductList({super.key, required this.products});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      itemCount: products.length,
      shrinkWrap: true, // BẮT BUỘC khi nằm trong SingleChildScrollView
      physics: const NeverScrollableScrollPhysics(), // Tránh xung đột scroll
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 0.6,
      ),
      itemBuilder: (context, index) {
        final product = products[index];
        return ProductListItem(product: product);
      },
    );
  }
}
