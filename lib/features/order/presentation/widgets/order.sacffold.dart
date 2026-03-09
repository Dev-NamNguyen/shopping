import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';

class OrderScaffold extends StatelessWidget {
  final String? title;
  final Widget? child;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar;
  const OrderScaffold({
    super.key,
    this.title,
    this.child,
    this.backgroundColor,
    this.bottomNavigationBar,
  });

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = context.resources.colors;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.backgroundColor,
        title: Text(
          title ?? 'Shop VNB',
          style: TextStyle(
            color: colors.themeColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: Icon(Icons.arrow_back_ios, color: colors.themeColor),
        ),
      ),
      body: child != null
          ? Container(
              color: backgroundColor ?? colors.backgroundColor,
              child: SafeArea(child: child ?? Container()),
            )
          : Container(
              color: colors.backgroundColor,
              alignment: Alignment.center,
              child: const Text(
                'No content available',
                style: TextStyle(color: Colors.black, fontSize: 16),
              ),
            ),
      bottomNavigationBar: bottomNavigationBar,
      backgroundColor: backgroundColor ?? colors.backgroundColor,
    );
  }
}
