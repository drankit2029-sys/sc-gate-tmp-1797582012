/// Visibility of the enclosing keep-alive tab, exposed to its subtree.
///
/// The shell keeps every visited tab mounted so its State survives a switch
/// (a review sitting, search text, scroll offsets), but a hidden tab must not
/// keep its timers and stream subscriptions running. Screens that own
/// subscriptions read [TabVisibility.of] - or mix in [TabVisibilityAware] -
/// and pause while the tab is off screen.
library;

import 'package:material_ui/material_ui.dart';

/// Whether the enclosing tab is the one on screen.
class TabVisibility extends InheritedWidget {
  const TabVisibility({super.key, required this.visible, required super.child});

  /// True when this tab is the selected one.
  final bool visible;

  /// Whether the tab around [context] is visible.
  ///
  /// True outside the shell (a pushed screen, a widget test): those hosts
  /// have no hidden sibling to pause for.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabVisibility>()?.visible ??
      true;

  @override
  bool updateShouldNotify(TabVisibility oldWidget) =>
      oldWidget.visible != visible;
}

/// Delivers tab show/hide changes to a [State].
///
/// The state keeps ownership of its subscriptions: [onTabVisibilityChanged]
/// is called when the value flips (and once at mount if the tab starts
/// hidden), so it can cancel on hide and re-subscribe on show.
mixin TabVisibilityAware<T extends StatefulWidget> on State<T> {
  bool _tabVisible = true;

  /// Whether the enclosing tab is currently on screen.
  bool get tabVisible => _tabVisible;

  /// Called with the new value whenever the tab is shown or hidden.
  void onTabVisibilityChanged(bool visible);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TabVisibility.of(context);
    if (visible == _tabVisible) return;
    _tabVisible = visible;
    onTabVisibilityChanged(visible);
  }
}
