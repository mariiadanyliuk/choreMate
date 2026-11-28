import 'package:material_ui/material_ui.dart';

// Design tokens used by icon badges across the app (Figma, ChoreMate).
const Color badgeCreamBackground = Color(0xFFFBF3D9);
const Color badgeCreamForeground = Color(0xFF765B14);

/// Colored container with a centered icon/glyph, e.g. the ✉ badge on the
/// "Перевірте пошту" screen or the 🏠 logo badge of the auth screens.
///
/// [cornerRadius] `null` renders a full circle; pass an explicit radius
/// (e.g. 8) to get a rounded-square badge.
class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.child,
    this.size = 64,
    this.background = badgeCreamBackground,
    this.cornerRadius,
  });

  final Widget child;
  final double size;
  final Color background;
  final double? cornerRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background,
        shape: cornerRadius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: cornerRadius == null
            ? null
            : BorderRadius.circular(cornerRadius!),
      ),
      child: child,
    );
  }
}
