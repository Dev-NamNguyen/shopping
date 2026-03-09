import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/features/home/presentation/view_model/home.viewmodel.dart';

class HomeProvider {
  static List<dynamic> homeProviders = [
    ChangeNotifierProvider<HomeViewModel>(create: (context) => HomeViewModel()),
  ];
}
