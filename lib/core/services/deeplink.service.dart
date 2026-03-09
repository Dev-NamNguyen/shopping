import 'package:uni_links/uni_links.dart';
import 'dart:async';

import 'package:vnb_ban_hang/core/routes/route_names.dart';
import 'package:vnb_ban_hang/main.dart';

class DeepLinkService {
  static StreamSubscription? _sub;
  static bool _isInitialized = false;

  static void initialize() async {
    if (_isInitialized) return;

    try {
      // Deeplink khi app đã chạy
      _sub = uriLinkStream.listen(
        (Uri? uri) {
          _handleUri(uri);
        },
        onError: (err) {
          print('DeepLink error: $err');
        },
      );

      // Deeplink khi app mở từ trạng thái đóng
      final initialUri = await getInitialUri();
      if (initialUri != null) {
        _handleUri(initialUri);
      }

      _isInitialized = true;
    } catch (e) {
      print('Error initializing DeepLinkService: $e');
    }
  }

  static void _handleUri(Uri? uri) {
    if (uri == null) return;

    print('Received deeplink: $uri');
    print('Navigating to product detail with URL: ${uri.pathSegments.last}');
    final id = uri.pathSegments.last;
    navigatorKey.currentState?.pushNamed(
      RouteNames.productDetail,
      arguments: {'id': id},
    );
  }

  static void dispose() {
    try {
      _sub?.cancel();
      _sub = null;
      _isInitialized = false;
      print('DeepLinkService disposed successfully');
    } catch (e) {
      print('Error disposing DeepLinkService: $e');
    }
  }
}
