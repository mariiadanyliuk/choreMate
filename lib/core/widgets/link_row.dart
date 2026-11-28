import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

// Design tokens (Figma, ChoreMate).
const Color _subtleColor = Color(0xFF6E6E7E);
const Color _brandColor = Color(0xFFB33F5B);

/// Gray prompt text with a brand-colored tappable action, e.g.
/// «Вже маєте акаунт? *Увійти*» or «Немає акаунту? *Зареєструватись*».
class LinkRow extends StatelessWidget {
  const LinkRow({
    super.key,
    required this.prefix,
    required this.action,
    required this.onAction,
  });

  final String prefix;
  final String action;

  /// Null disables the action (for example while a request is in flight).
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          prefix,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: _subtleColor,
            height: 20 / 14,
          ),
        ),
        GestureDetector(
          onTap: onAction,
          behavior: HitTestBehavior.opaque,
          child: Text(
            action,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: _brandColor,
              height: 20 / 14,
            ),
          ),
        ),
      ],
    );
  }
}
