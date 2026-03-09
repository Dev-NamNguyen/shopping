import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/features/auth/data/repositories/auth.repository.impl.dart';
import 'package:vnb_ban_hang/features/auth/data/services/auth.service.dart';
import 'package:vnb_ban_hang/features/auth/domain/repositories/auth.repository.dart';
import 'package:vnb_ban_hang/features/auth/domain/usecases/auth.usecase.dart';
import 'package:vnb_ban_hang/features/auth/presentation/view_model/auth.viewmodel.dart';

class AuthProvider {
  static List<dynamic> authProviders = [
    // Services
    Provider<AuthService>(create: (context) => AuthService()),

    // Repositories
    Provider<AuthRepository>(
      create: (context) =>
          AuthRepositoryImpl(authService: context.read<AuthService>()),
    ),

    // Use Cases
    Provider<AuthUseCase>(
      create: (context) =>
          AuthUseCase(repository: context.read<AuthRepository>()),
    ),

    // ViewModels
    ChangeNotifierProvider<AuthViewModel>(
      create: (context) =>
          AuthViewModel(authUseCase: context.read<AuthUseCase>()),
    ),
  ];
}
