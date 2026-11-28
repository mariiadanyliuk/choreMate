import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

// Design tokens (Figma, ChoreMate).
const Color _headingColor = Color(0xFF111114);
const Color _subtleColor = Color(0xFF6E6E7E);

/// Section heading with an optional secondary line, reusable on the content
/// screens ("Перевірте пошту", "Категорії", "Профіль", …).
class ScreenHeading extends StatelessWidget {
  const ScreenHeading({
    super.key,
    required this.title,
    this.subtitle,
    this.align = TextAlign.start,
    this.spacing = 12,
  });

  final String title;
  final String? subtitle;
  final TextAlign align;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final subtitleText = subtitle;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: align == TextAlign.center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          textAlign: align,
          style: GoogleFonts.inter(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: _headingColor,
            height: 32 / 24,
          ),
        ),
        if (subtitleText != null) ...[
          SizedBox(height: spacing),
          Text(
            subtitleText,
            textAlign: align,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: _subtleColor,
              height: 22.75 / 14,
            ),
          ),
        ],
      ],
    );
  }
}
