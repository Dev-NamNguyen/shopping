import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/mocks/category_list.dart';
import '../view_model/product.viewmodel.dart';
import '../widgets/category_sidebar.dart';
import '../widgets/category_grid_content.dart';

class CategoryScreen extends StatefulWidget {
  final String? initialCategory;

  const CategoryScreen({super.key, this.initialCategory});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  int selectedCategoryIndex = 0;
  late ProductViewModel productViewModel;
  List<dynamic> category_grid = [];
  ValueNotifier<List<CategoryModel>> categoryMap = ValueNotifier([]);

  @override
  void initState() {
    super.initState();

    for (var category in categoryList) {
      category_grid.add(
        CategoryGridContent(subCategories: category.subCategories),
      );
    }

    categoryMap.value = categoryList;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    productViewModel = context.read<ProductViewModel>();

    // Initialize products for the selected category
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadCategoryProducts();
    });
  }

  Future<void> _loadCategoryProducts() async {
    try {
      // await productViewModel.selectCategory(
      //   _mapCategoryToKey(selectedCategory),
      //   context: ProductContext.product,
      // );
    } catch (e) {
      print("Error loading category products: $e");
    }
  }

  String _mapCategoryToKey(String category) {
    switch (category) {
      case "Thể Thao & Du Lịch":
        return "sports";
      case "Bách Hóa Online":
        return "grocery";
      case "Nhà Cửa & Đời Sống":
        return "home";
      case "Sắc Đẹp":
        return "beauty";
      case "Máy tính & Laptop":
        return "tech";
      case "Voucher & Dịch vụ":
        return "voucher";
      case "Máy ảnh - Máy quay phim":
        return "camera";
      case "Thời Trang Nữ":
        return "fashion_women";
      default:
        return "all";
    }
  }

  void _onCategorySelected(int index) {
    setState(() {
      selectedCategoryIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.red.shade600),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Danh mục hàng",
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: ValueListenableBuilder(
        valueListenable: categoryMap,
        builder: (context, categories, child) {
          if (categories == null || categories.isEmpty) {
            return Center(child: CircularProgressIndicator());
          }

          return Row(
            children: [
              // Sidebar Categories
              CategorySidebar(
                selectedCategory: selectedCategoryIndex,
                categories: categories,
                onCategorySelected: _onCategorySelected,
              ),
              // Content Area (KHÔNG bọc Expanded nếu CategoryGridContent có SingleChildScrollView)
              Expanded(
                child: Container(
                  height: double.infinity,
                  child: category_grid[selectedCategoryIndex],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class CategoryModel {
  final String name;
  final String icon;
  final List<String> subCategories;

  CategoryModel({
    required this.name,
    required this.icon,
    required this.subCategories,
  });
}
