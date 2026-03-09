import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';

class ShoppingCartScaffold extends StatefulWidget {
  final Widget? child;
  final String? title;
  final int? itemCount;
  final Color? backgroundColor;
  final Widget? bottomBar;
  const ShoppingCartScaffold({
    super.key,
    required this.child,
    this.title = 'Giỏ hàng',
    this.backgroundColor,
    this.itemCount = 0,
    this.bottomBar,
  });

  @override
  State<ShoppingCartScaffold> createState() => _ShoppingCartScaffoldState();
}

class _ShoppingCartScaffoldState extends State<ShoppingCartScaffold> {
  bool isEditing = false;
  setEditing(bool value) {
    setState(() {
      isEditing = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.backgroundColor,
        title: Column(
          children: [
            Text(
              '${widget.title} (${widget.itemCount})',
              style: TextStyle(
                color: colors.themeColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            const Text(
              "Hồ Chí Minh",
              style: TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: colors.themeColor),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: widget.child != null
          ? Container(
              color: widget.backgroundColor ?? colors.backgroundColor,
              child: SafeArea(child: widget.child ?? Container()),
            )
          : Container(
              color: colors.backgroundColor,
              alignment: Alignment.center,
              child: const Text(
                'No content available',
                style: TextStyle(color: Colors.black, fontSize: 16),
              ),
            ),
      bottomNavigationBar: widget.bottomBar,
    );
  }
}
