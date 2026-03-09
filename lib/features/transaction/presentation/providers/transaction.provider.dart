import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/viewmodel/transaction.viewmodel.dart';

class TransactionProvider {
  static List<dynamic> providers = [
    ChangeNotifierProvider<TransactionViewModel>(
      create: (_) => TransactionViewModel(),
    ),
  ];
}
