import 'package:flutter/widgets.dart';

/// Lets content inside a tab request another primary tab without duplicating
/// navigation stacks.
class AppTabSwitcher extends InheritedWidget {
  const AppTabSwitcher({
    super.key,
    required this.index,
    required this.onSelect,
    required super.child,
  });

  final int index;
  final ValueChanged<int> onSelect;

  static void select(BuildContext context, int index) {
    final switcher =
        context.dependOnInheritedWidgetOfExactType<AppTabSwitcher>();
    switcher?.onSelect(index);
  }

  @override
  bool updateShouldNotify(AppTabSwitcher oldWidget) {
    return index != oldWidget.index;
  }
}
