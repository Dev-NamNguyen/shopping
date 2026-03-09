import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class ProductDescription extends StatefulWidget {
  final List<String> descriptionProduct;

  const ProductDescription({super.key, required this.descriptionProduct});

  @override
  State<ProductDescription> createState() => _ProductDescriptionState();
}

class _ProductDescriptionState extends State<ProductDescription>
    with AutomaticKeepAliveClientMixin {
  bool _isExpanded = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    final themeColor = context.resources.colors.themeColor;

    Widget buildDescription({required bool expanded}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < widget.descriptionProduct.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              child: Text(
                widget.descriptionProduct[i].trim(),
                textAlign: i == 0
                    ? !RegExp(
                        r'^[0-9]',
                      ).hasMatch(widget.descriptionProduct[i][0])
                        ? TextAlign.center
                        : TextAlign.start
                    : TextAlign.start,
                style: TextStyle(
                  color: i == 0
                      ? !RegExp(
                          r'^[0-9]',
                        ).hasMatch(widget.descriptionProduct[i][0])
                          ? themeColor
                          : themeColor.withOpacity(0.7)
                      : RegExp(
                          r'^[0-9]',
                        ).hasMatch(widget.descriptionProduct[i][0])
                          ? themeColor.withOpacity(0.7)
                          : Colors.black,
                  fontSize: 14,
                  fontWeight: i == 0
                      ? !RegExp(
                          r'^[0-9]',
                        ).hasMatch(widget.descriptionProduct[i][0])
                          ? FontWeight.bold
                          : FontWeight.w600
                      : RegExp(
                          r'^[0-9]',
                        ).hasMatch(widget.descriptionProduct[i][0])
                          ? FontWeight.w600
                          : FontWeight.normal,
                ),
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Mô tả sản phẩm',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            AnimatedCrossFade(
              firstChild: SizedBox(
                height: 300,
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: buildDescription(expanded: false),
                ),
              ),
              secondChild: buildDescription(expanded: true),
              crossFadeState: _isExpanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: const Duration(milliseconds: 500),
              firstCurve: Curves.easeOut,
              secondCurve: Curves.easeIn,
            ),

            /// Lớp mờ đáy chỉ hiển thị khi đang thu gọn
            if (!_isExpanded)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: IgnorePointer(
                  child: Container(
                    height: 100,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white.withOpacity(0), Colors.white],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Text(
            _isExpanded ? "Thu gọn ▲" : "Xem thêm ▼",
            style: TextStyle(color: themeColor, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
