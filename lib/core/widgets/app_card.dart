import 'package:material_ui/material_ui.dart';

/// White rounded card used by stat cards, task cards, kanban cards and
/// future category/profile blocks.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.background,
    this.borderColor,
    this.borderRadius = 12,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? background;
  final Color? borderColor;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final Color? border = borderColor;
    return Material(
      color: background ?? Colors.white,
      borderRadius: BorderRadius.circular(borderRadius),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: border == null ? null : Border.all(color: border, width: 1),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}
