import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/features/payment/data/repositories/geocoding.repository.dart';
import 'package:vnb_ban_hang/features/payment/data/services/geocoding.service.dart';
import 'package:vnb_ban_hang/features/payment/domain/repositories/geocoding.repository.dart';
import 'package:vnb_ban_hang/features/payment/domain/usecases/geocoding.usecase.dart';
import 'package:vnb_ban_hang/features/payment/presentation/view_model/geocoding.viewmodel.dart';

class PaymentProvider {
  static List<dynamic> paymentProviders = [
    Provider<GeocodingService>(
      create: (context) => GeocodingService(context.read<BaseApiServices>()),
      dispose: (context, service) => service.dispose(),
    ),
    Provider<IGeocodingRepository>(
      create: (context) =>
          GeocodingRepository(context.read<GeocodingService>()),
    ),
    Provider<GeocodingUseCase>(
      create: (context) =>
          GeocodingUseCase(context.read<IGeocodingRepository>()),
    ),
    ChangeNotifierProvider<GeocodingViewModel>(
      create: (context) => GeocodingViewModel(context.read<GeocodingUseCase>()),
    ),
  ];
}
