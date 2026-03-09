import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/extensions/no_swipe_route_material.extension.dart';
import 'package:vnb_ban_hang/core/routes/fade_route.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/widgets/auth_guard.dart';
import 'package:vnb_ban_hang/core/widgets/layouts/base.scafford.dart';
import 'package:vnb_ban_hang/features/auth/presentation/screens/user_info.screen.dart';
import 'package:vnb_ban_hang/features/order/data/models/order.model.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/order_detail.screen.dart';
import 'package:vnb_ban_hang/features/product/presentation/screens/filter_product.screen.dart';
import 'package:vnb_ban_hang/features/product/presentation/view_model/product_detail.viewmodel.dart';
import 'package:vnb_ban_hang/features/search/presentation/screens/search.screen.dart';
import 'package:vnb_ban_hang/features/auth/presentation/screens/auth.screen.dart';
import 'package:vnb_ban_hang/features/home/presentation/screens/conpany_info.screen.dart';
import 'package:vnb_ban_hang/features/home/presentation/screens/home.screen.dart';
import 'package:vnb_ban_hang/features/home/presentation/screens/main.screen.dart';
import 'package:vnb_ban_hang/features/news/presentation/screens/news.screen.dart';
import 'package:vnb_ban_hang/features/news/presentation/screens/news_detail.screen.dart';
import 'package:vnb_ban_hang/features/notification/presentation/screens/notification.screen.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/add_new_address.screen.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/address_selection.screen.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/summary_order.screen.dart';
import 'package:vnb_ban_hang/features/product/presentation/screens/brand_collection.screen.dart';
import 'package:vnb_ban_hang/features/product/presentation/screens/product_detail.screen.dart';
import 'package:vnb_ban_hang/features/cart/presentation/screens/cart.screen.dart';
import 'package:vnb_ban_hang/features/product/presentation/screens/flash_sale_screen.dart';
import 'package:vnb_ban_hang/features/product/presentation/screens/category.screen.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart';
import 'package:vnb_ban_hang/features/video/presentation/screens/video.screen.dart';

// Import new screens
import 'package:vnb_ban_hang/features/transaction/presentation/screens/transaction_history.screen.dart';
import 'package:vnb_ban_hang/features/rating/presentation/screens/rating.screen.dart';
import 'package:vnb_ban_hang/features/voucher/presentation/screens/my_voucher.screen.dart';
import 'package:vnb_ban_hang/features/chat/presentation/screens/chat_cskh.screen.dart';
import 'package:vnb_ban_hang/features/auth/presentation/screens/edit_profile.screen.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/order_history.screen.dart';
import 'package:vnb_ban_hang/features/auth/presentation/screens/user_profile.screen.dart';
import 'package:vnb_ban_hang/features/order/presentation/screens/lookup.screen.dart';

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteNames.main:
        return NoSwipeMaterialPageRoute(builder: (_) => const MainScreen());

      case RouteNames.home:
        return MaterialPageRoute(builder: (context) => const HomeScreen());

      case RouteNames.news:
        return MaterialPageRoute(
          builder: (context) =>
              const NewsScreen(), // Replace with actual NewsScreen
        );

      case RouteNames.newsDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => BaseScafford(
            title: "Bài Viết",
            child: NewsDetailScreen(newsId: args['id']),
          ), // Replace with actual NewsDetailScreen
        );

      case RouteNames.companyInfo:
        return MaterialPageRoute(
          builder: (context) => const BaseScafford(
            title: "Thông tin công ty",
            backgroundColor: Colors.black,
            child: CompanyInfoScreen(),
          ), // Replace with actual CompanyInfoScreen
        );

      case RouteNames.productDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) {
            context.read<ProductDetailViewModel>().init(args['id'] ?? '');
            return const ProductDetailScreen();
          },
        );

      case RouteNames.shoppingCart:
        return MaterialPageRoute(
          builder: (context) => const CartScreen().withAuthGuard(),
        );

      case RouteNames.search:
        return FadeRoute(
          routeName: RouteNames.search,
          page: const SearchScreen(),
        );

      case RouteNames.auth:
        return MaterialPageRoute(
          builder: (context) =>
              const AuthScreen().withAuthGuard(requireAuth: false),
        );

      case RouteNames.userInfo:
        return MaterialPageRoute(
          builder: (context) => const UserInfoScreen().withAuthGuard(),
        );

      case RouteNames.summaryOrder:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) =>
              SummaryOrderScreen(summaryOrder: args['summaryOrder']),
        );

      case RouteNames.addressSelection:
        return MaterialPageRoute(
          builder: (context) => const BaseScafford(
            title: "Chọn địa chỉ nhận hàng",
            child: AddressSelectionScreen(),
          ).withAuthGuard(),
        );

      case RouteNames.addNewAddress:
        return MaterialPageRoute(
          builder: (context) => const BaseScafford(
            title: "Thêm địa chỉ mới",
            child: AddNewAddressScreen(),
          ).withAuthGuard(),
        );

      case RouteNames.notification:
        return NoSwipeMaterialPageRoute(
          builder: (_) => const NotificationScreen().withAuthGuard(),
        );

      case RouteNames.brandCollection:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => BrandCollectionScreen(
            brandName: args['brandName'],
            logoUrl: args['logoUrl'],
          ),
        );

      // case RouteNames.imageRecognition:
      //   return MaterialPageRoute(
      //       builder: (context) => const BaseScafford(
      //             title: "AI Nhận dạng sản phẩm",
      //             child: ImageRecognitionScreen(),
      //           ));

      case RouteNames.flashSale:
        return MaterialPageRoute(builder: (context) => const FlashSaleScreen());

      case RouteNames.category:
        return MaterialPageRoute(builder: (context) => const CategoryScreen());

      case RouteNames.video:
        return MaterialPageRoute(builder: (context) => const VideoScreen());

      case RouteNames.filterProduct:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) =>
              FilterProductScreen(groupProduct: args['categoryType'] ?? ''),
        );

      // New routes for PerformanceUserProfile functionality
      case RouteNames.transactionHistory:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) {
            final transactionViewModel = Provider.of<TransactionViewModel>(
              context,
              listen: false,
            );
            transactionViewModel.currentTab =
                args['tab'] ?? OrderStatus.baokim.value;
            return const TransactionHistoryScreen().withAuthGuard();
          },
        );

      // case RouteNames.wishlist:
      //   return MaterialPageRoute(
      //     builder: (context) => const WishlistScreen(),
      //   );

      case RouteNames.rating:
        return MaterialPageRoute(
          builder: (context) => const RatingScreen().withAuthGuard(),
        );

      case RouteNames.myVoucher:
        return MaterialPageRoute(
          builder: (context) => const MyVoucherScreen().withAuthGuard(),
        );

      case RouteNames.chatCSKH:
        return MaterialPageRoute(
          builder: (context) => const ChatCSKHScreen().withAuthGuard(),
        );

      case RouteNames.userProfile:
        return MaterialPageRoute(
          builder: (context) => const UserProfileScreen().withAuthGuard(),
        );

      case RouteNames.editProfile:
        return MaterialPageRoute(
          builder: (context) => const EditProfileScreen().withAuthGuard(),
        );

      case RouteNames.orderHistory:
        return MaterialPageRoute(
          builder: (context) => const OrderHistoryScreen().withAuthGuard(),
        );

      case RouteNames.orderDetail:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (context) => OrderDetailScreen(
            order: args['order'] as OrderModel,
          ).withAuthGuard(),
        );

      case RouteNames.guestOrderLookup:
        return MaterialPageRoute(builder: (context) => const LookupScreen());

      default:
        return MaterialPageRoute(
          builder: (context) => const BaseScafford(child: null),
        );
    }
  }
}
