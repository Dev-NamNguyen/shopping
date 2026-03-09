import 'package:flutter/material.dart';

/// Mixin cho các StatefulWidget để listen lifecycle events
mixin LifecycleAwareMixin<T extends StatefulWidget> on State<T> {
  bool _isActive = true;
  LifecycleNotifier? _currentNotifier;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Check if screen is active through InheritedWidget
    final lifecycleNotifier = LifecycleNotifier.of(context);
    if (lifecycleNotifier != null && lifecycleNotifier != _currentNotifier) {
      final wasActive = _isActive;
      _isActive = lifecycleNotifier.isActive;
      _currentNotifier = lifecycleNotifier;

      print(
          '[${runtimeType}] lifecycle changed: active=$_isActive, wasActive=$wasActive');

      if (_isActive && !wasActive) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onScreenResumed();
        });
      } else if (!_isActive && wasActive) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          onScreenPaused();
        });
      }
    }
  }

  /// Override trong screen để handle khi screen becomes active
  void onScreenResumed() {
    print('[${runtimeType}] resumed');
  }

  /// Override trong screen để handle khi screen becomes inactive
  void onScreenPaused() {
    print('[${runtimeType}] paused');
  }

  /// Check if current screen is active
  bool get isScreenActive => _isActive;
}

// InheritedWidget để truyền lifecycle state
class LifecycleNotifier extends InheritedWidget {
  final bool isActive;

  const LifecycleNotifier({
    super.key,
    required this.isActive,
    required Widget child,
  }) : super(child: child);

  static LifecycleNotifier? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<LifecycleNotifier>();
  }

  @override
  bool updateShouldNotify(LifecycleNotifier oldWidget) {
    return oldWidget.isActive != isActive;
  }
}
