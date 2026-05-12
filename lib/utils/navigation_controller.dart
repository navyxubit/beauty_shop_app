import 'package:flutter/material.dart';

class NavigationController extends InheritedWidget {
  final void Function(String action)? onCustomerAction;
  final void Function(int status)? onOrderStatus;

  const NavigationController({
    super.key,
    required super.child,
    this.onCustomerAction,
    this.onOrderStatus,
  });

  static NavigationController? of(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<NavigationController>();
  }

  @override
  bool updateShouldNotify(NavigationController oldWidget) {
    return onCustomerAction != oldWidget.onCustomerAction ||
        onOrderStatus != oldWidget.onOrderStatus;
  }
}
