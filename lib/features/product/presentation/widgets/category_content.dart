import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/mocks/category_list.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/utils/utils.dart';

class CategoryContent extends StatelessWidget {
  const CategoryContent({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    final categories = categoryList.take(8).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Danh mục',
              style: TextStyle(
                color: colors.itemColor,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, RouteNames.category);
              },
              child: Text(
                'Xem tất cả ->',
                style: TextStyle(
                  color: colors.itemColor.withOpacity(0.7),
                  fontSize: 12,
                ),
              ),
            ),
          ],
        ),
        SizedBox(
          height: 120,
          child: ListView.builder(
            shrinkWrap: true,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              return GestureDetector(
                onTap: () {
                  print('Category tapped: ${category.name}');
                  // Handle category tap
                  final type = removeVietnameseDiacritics(
                    category.name,
                  ).toLowerCase().trim().replaceAll(' ', '-');

                  print('Navigating to filter with type: $type');
                  Navigator.pushNamed(
                    context,
                    RouteNames.filterProduct,
                    arguments: {'categoryType': type},
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: SizedBox(
                    width: 70,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              left: 2,
                              right: 2,
                              top: 2,
                              bottom: 2,
                              child: Container(
                                width: 50,
                                height: 50,
                                decoration: BoxDecoration(
                                  color: colors.primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(50),
                                ),
                              ),
                            ),
                            Image.asset(category.icon, width: 45, height: 45),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category.name,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: colors.itemColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
