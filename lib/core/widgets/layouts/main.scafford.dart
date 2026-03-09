import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:vnb_ban_hang/core/constants/constants.app.dart';
import 'package:vnb_ban_hang/core/res/colors/colors.base.dart';
import 'package:vnb_ban_hang/core/res/resources.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/features/cart/presentation/providers/cart_manager.dart';
import 'package:vnb_ban_hang/features/payment/data/models/cart.model.dart';

class MainScafford extends StatefulWidget {
  final Widget? child;
  final Resources? resources;
  final Color? backgroundColor;
  final Widget? bottomNavigationBar; // Create a key
  const MainScafford({
    super.key,
    required this.child,
    required this.resources,
    this.backgroundColor,
    this.bottomNavigationBar,
  });

  @override
  State<MainScafford> createState() => _MainScaffordState();
}

class _MainScaffordState extends State<MainScafford> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    ColorsBase colors = widget.resources!.colors;
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: colors.backgroundColor,
      //drawer: const MainDrawer(),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colors.backgroundColor,
        automaticallyImplyLeading: false, // Tắt nút back tự động
        title: SvgPicture.network(ConstantsApp.logoUrl, width: 50, height: 50),
        actions: [
          IconButton(
            icon: Icon(Icons.search, color: colors.themeColor),
            onPressed: () {
              Navigator.pushNamed(context, RouteNames.search);
            },
          ),
          // IconButton(
          //     onPressed: () {
          //       Navigator.pushNamed(context, RouteNames.notification);
          //     },
          //     icon: Badge.count(
          //       count: 10,
          //       child: Icon(
          //         Icons.notifications,
          //         color: colors.themeColor,
          //       ),
          //     )),
          ValueListenableBuilder<List<CartModel>>(
            valueListenable: CartManager().cartItems,
            builder: (context, cartItems, child) {
              return IconButton(
                onPressed: () {
                  Navigator.pushNamed(context, RouteNames.shoppingCart);
                },
                icon: Badge.count(
                  count: CartManager().getTotalQuantity(),
                  largeSize: 14,
                  backgroundColor: colors.secondThemeColor,
                  textStyle: TextStyle(
                    color: colors.backgroundColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                  child: Icon(Icons.shopping_cart, color: colors.themeColor),
                ),
              );
            },
          ),
        ],
        centerTitle: true,
      ),
      bottomNavigationBar: widget.bottomNavigationBar,
      body: widget.child ??
          Container(
            color: widget.backgroundColor ?? colors.backgroundColor,
            width: double.infinity,
            height: double.infinity,
            child: SafeArea(
              child: widget.child ??
                  Container(
                    color: Colors.white,
                    child: const Text("No content provided"),
                  ),
            ),
          ),
    );
  }
}
