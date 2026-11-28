import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// White page header used by the signed-in content screens (profile,
/// household, categories, history…): a 20px title and an optional faint
/// subtitle, with a bottom divider and 24/16 padding per the Figma set.
class AppPageHeader extends StatelessWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
  });

  final String title;
  final String? subtitle;

  /// Optional control before the title, e.g. the drawer menu on narrow screens.
  final Widget? leading;

  /// Optional action aligned to the right of the header.
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final String? subtitleText = subtitle;
    final Widget? leadingWidget = leading;
    final Widget? trailingWidget = trailing;

    return Container(
      padding: padding,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 0.8),
        ),
      ),
      child: Row(
        children: [
          if (leadingWidget != null) ...[
            leadingWidget,
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heading,
                    height: 28 / 20,
                  ),
                ),
                if (subtitleText != null)
                  Text(
                    subtitleText,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      color: AppColors.faint,
                      height: 20 / 14,
                    ),
                  ),
              ],
            ),
          ),
          if (trailingWidget != null) ...[
            const SizedBox(width: 12),
            trailingWidget,
          ],
        ],
      ),
    );
  }
}
