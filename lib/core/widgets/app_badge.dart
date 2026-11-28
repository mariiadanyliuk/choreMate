import 'package:material_ui/material_ui.dart';

/// Soft rounded pill with optional leading dot — priority and status
/// badges on task cards, plus any future count/label pills.
class AppBadge extends StatelessWidget {
  const AppBadge({
    super.key,
    required this.text,
    required this.foreground,
    this.background,
    this.dotColor,
    this.fontSize = 11,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
  });

  final String text;
  final Color foreground;
  final Color? background;
  final Color? dotColor;
  final double fontSize;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final List<Widget> children = [
      if (dotColor != null) ...[
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
      ],
      Text(
        text,
        style: TextStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: foreground,
        ),
      ),
    ];
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
