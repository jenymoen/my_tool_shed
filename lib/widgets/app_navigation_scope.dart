import 'package:flutter/material.dart';

enum AppSection {
  dashboard,
  tools,
  community,
  profile,
}

class AppNavigationScope extends InheritedWidget {
  final AppSection currentSection;
  final ValueChanged<AppSection> onSelectSection;

  const AppNavigationScope({
    super.key,
    required this.currentSection,
    required this.onSelectSection,
    required super.child,
  });

  static AppNavigationScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<AppNavigationScope>();
  }

  @override
  bool updateShouldNotify(AppNavigationScope oldWidget) {
    return currentSection != oldWidget.currentSection;
  }
}
