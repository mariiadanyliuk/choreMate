import 'package:material_ui/material_ui.dart';

/// Centered, scrollable page body shared by the signed-in screens.
///
/// Matches the household layout: 24px page padding and a 672px content column
/// centred inside the area next to the sidebar. Reuse it for every settings or
/// content screen so the column stays identical while navigating.
class AppPageContent extends StatelessWidget {
  const AppPageContent({
    super.key,
    required this.child,
    this.maxWidth = 672,
    this.padding = const EdgeInsets.all(24),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: padding,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}
