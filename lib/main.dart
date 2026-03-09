import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
import 'package:vnb_ban_hang/core/data/network/base_api_services.dart';
import 'package:vnb_ban_hang/core/data/network/network_api_services.dart';
import 'package:vnb_ban_hang/core/environment/environment.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';
import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/core/routes/routes.dart';
import 'package:vnb_ban_hang/core/services/deeplink.service.dart';
import 'package:vnb_ban_hang/core/services/firebase.service.dart';
import 'package:vnb_ban_hang/core/services/firebase_messaging.service.dart';
import 'package:vnb_ban_hang/core/services/notification.service.dart';
import 'package:vnb_ban_hang/core/services/session_manager.dart';
import 'package:vnb_ban_hang/features/home/presentation/provider/home.provider.dart';
import 'package:vnb_ban_hang/features/home/presentation/screens/main.screen.dart';
import 'package:vnb_ban_hang/features/order/presentation/providers/order.provider.dart';
import 'package:vnb_ban_hang/features/payment/presentation/provider/payment.provider.dart';
import 'package:vnb_ban_hang/features/product/presentation/provider/filter.provider.dart';
import 'package:vnb_ban_hang/features/product/presentation/provider/product.provider.dart';
import 'package:vnb_ban_hang/features/search/presentation/provider/search.provider.dart';
import 'package:vnb_ban_hang/features/auth/presentation/provider/auth.provider.dart';
import 'package:vnb_ban_hang/features/transaction/presentation/providers/transaction.provider.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  // Initialize Flutter widgets binding before async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Setup global error handler
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.dumpErrorToConsole(details);
  };

  // Setup firebase
  await FirebaseService.initialize();

  // Load environment and initialize services
  await dotenv.load(fileName: Environment.fileName);

  // Initialize Firebase Messaging with API service
  final BaseApiServices apiService = NetworkApiServices();
  await FirebaseMessagingService.initialize(apiService: apiService);

  await NotificationService.initialize();
  await SessionManager.initialize();

  runApp(
    MultiProvider(
      providers: [
        ...CoreProvider.coreProviders,
        ...AuthProvider.authProviders,
        ...ProductProvider.productProviders,
        ...HomeProvider.homeProviders,
        ...SearchProvider.searchProviders,
        ...FilterProvider.filterProviders,
        ...PaymentProvider.paymentProviders,
        ...TransactionProvider.providers,
        ...OrderProvicder.orderProviders,
      ],
      child: const MyApp(),
    ),
  );
}

class CoreProvider {
  static List<dynamic> coreProviders = [
    Provider<BaseApiServices>(create: (context) => NetworkApiServices()),
  ];
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      DeepLinkService.initialize(); // Không truyền context nữa
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    DeepLinkService.dispose();
    NotificationService.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    switch (state) {
      case AppLifecycleState.resumed:
        // App resumed - user opened app
        break;
      case AppLifecycleState.paused:
        // App paused - user switched away
        break;
      case AppLifecycleState.inactive:
        // App inactive
        break;
      case AppLifecycleState.detached:
        // App detached
        break;
      case AppLifecycleState.hidden:
        // App hidden
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return MaterialApp(
      navigatorKey: navigatorKey,
      title: 'Shop VNB - Cầu Lông',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: colors.primaryColor,
        scaffoldBackgroundColor: Colors.white,
        cardColor: Colors.white,
        fontFamily: "Roboto",
        appBarTheme: AppBarTheme(
          backgroundColor: colors.backgroundColor,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
      ),
      onGenerateRoute: Routes.generateRoute,
      initialRoute: RouteNames.main,
      home: const Scaffold(body: MainScreen()),
    );
  }
}
