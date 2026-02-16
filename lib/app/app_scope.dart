import 'package:flutter/widgets.dart';

import 'app_controller.dart';

class NovaStoreScope extends InheritedNotifier<NovaStoreController> {
  const NovaStoreScope({
    super.key,
    required NovaStoreController controller,
    required super.child,
  }) : super(notifier: controller);

  static NovaStoreController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<NovaStoreScope>();
    if (scope == null || scope.notifier == null) {
      throw FlutterError('NovaStoreScope is not found in widget tree.');
    }
    return scope.notifier!;
  }
}
