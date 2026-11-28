import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import 'icon_badge.dart';

// Design tokens (Figma, ChoreMate).
const Color _headingColor = Color(0xFF111114);

/// choreMate logo row. Two variants from the Figma set:
/// - [onBrand] `true` — white video badge + white text on the brand panel
///   (login screen).
/// - [onBrand] `false` — plain house glyph + dark text on light screens
///   (create account, and later household onboarding etc.).
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.onBrand = false});

  final bool onBrand;

  Widget _wordmark({required Color color}) {
    return Text(
      'choreMate',
      style: GoogleFonts.inter(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: color,
        height: 28 / 20,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (onBrand) {
      return Row(
        children: [
          IconBadge(
            size: 36,
            background: Colors.white.withValues(alpha: 0.2),
            cornerRadius: 8,
            child: const Text('🏠', style: TextStyle(fontSize: 18)),
          ),
          const SizedBox(width: 12),
          _wordmark(color: Colors.white),
        ],
      );
    }

    return Row(
      children: [
        Text(
          '🏠',
          style: GoogleFonts.inter(
            fontSize: 24,
            color: _headingColor,
            height: 32 / 24,
          ),
        ),
        const SizedBox(width: 8),
        _wordmark(color: _headingColor),
      ],
    );
  }
}
