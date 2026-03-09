import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/features/product/presentation/screens/category.screen.dart';

class CategorySidebar extends StatelessWidget {
  final int selectedCategory;
  final List<CategoryModel>? categories;
  final Function(int) onCategorySelected;

  const CategorySidebar({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    final categories = this.categories;

    return Container(
      width: 90,
      color: Colors.white,
      child: Column(
        children: [
          // Header
          // Container(
          //   padding: const EdgeInsets.symmetric(vertical: 16),
          //   decoration: BoxDecoration(
          //     border: Border(
          //       bottom: BorderSide(
          //         color: Colors.grey.shade200,
          //         width: 1,
          //       ),
          //     ),
          //   ),
          //   child: Text(
          //     "Danh mục",
          //     style: TextStyle(
          //       fontSize: 14,
          //       fontWeight: FontWeight.w600,
          //       color: Colors.grey.shade700,
          //     ),
          //   ),
          // ),
          // Category List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: categories?.length ?? 0,
              itemBuilder: (context, index) {
                final category = categories?.elementAt(index);
                final isSelected = selectedCategory == index;

                return _buildCategoryItem(
                  category?.name ?? "",
                  index,
                  category?.icon ?? "",
                  Colors.grey,
                  isSelected,
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem(
    String name,
    int key,
    String imageAsset,
    Color color,
    bool isSelected,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: isSelected
            ? Border.all(color: color.withOpacity(0.3), width: 1)
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => onCategorySelected(key), // Use key instead of name
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            child: Column(
              children: [
                Image.asset(
                  imageAsset,
                  width: 25,
                  height: 25,
                  // color: isSelected ? color : Colors.grey.shade600,
                ),
                const SizedBox(height: 6),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? color : Colors.grey.shade700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
