import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/features/auth/data/services/auth.service.dart';
import 'package:vnb_ban_hang/features/order/data/repositories/order.repository.dart';
import 'package:vnb_ban_hang/features/order/data/services/order.service.dart';
import 'package:vnb_ban_hang/features/order/domain/repositories/order.repository.dart';
import 'package:vnb_ban_hang/features/order/domain/usecases/order.usecase.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/lookup.viewmodel.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order.viewmodel.dart';
import 'package:vnb_ban_hang/features/order/presentation/viewmodels/order_rating.viewmodel.dart';

class OrderProvicder {
  static List<dynamic> orderProviders = [
    Provider<OrderService>(
      create: (context) => OrderService(context.read<BaseApiServices>()),
    ),
    Provider<IOrderRepository>(
      create: (context) => OrderRepository(
        context.read<OrderService>(),
        context.read<AuthService>(),
      ),
    ),
    Provider<OrderUseCase>(
      create: (context) => OrderUseCase(context.read<IOrderRepository>()),
    ),
    ChangeNotifierProvider<OrderViewModel>(
      create: (context) => OrderViewModel(context.read<OrderUseCase>()),
    ),
    ChangeNotifierProvider<OrderRatingViewModel>(
      create: (context) => OrderRatingViewModel(context.read<OrderService>()),
    ),
    ChangeNotifierProvider<LookupViewModel>(
      create: (context) => LookupViewModel(),
    ),
  ];
}
