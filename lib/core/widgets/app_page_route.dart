import 'package:material_ui/material_ui.dart';

/// Opens the destination instantly — no visible animation, the new screen
/// simply replaces the current one.
///
/// Usage: `Navigator.push(context, AppPageRoute(builder: (_) => SomeScreen()));`
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required WidgetBuilder builder, super.settings})
    : super(
        pageBuilder: (context, animation, secondaryAnimation) =>
            builder(context),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        transitionsBuilder: _instantTransition,
      );

  static Widget _instantTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return child;
  }
}
