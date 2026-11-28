import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// White settings/content card from the profile and household screens: a
/// 14px semibold title, 16px gap, then arbitrary content inside a 16px-radius
/// bordered panel. Reused by every later settings-style section.
class AppPanelCard extends StatelessWidget {
  const AppPanelCard({
    super.key,
    required this.title,
    required this.child,
    this.titleColor = AppColors.heading,
    this.borderColor = AppColors.borderSoft,
    this.background = Colors.white,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 16,
    this.contentSpacing = 16,
  });

  final String title;
  final Widget child;
  final Color titleColor;
  final Color borderColor;
  final Color background;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  /// Gap between the card title and the content (16 in most cards, 8 in the
  /// compact danger zone).
  final double contentSpacing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: titleColor,
              height: 20 / 14,
            ),
          ),
          SizedBox(height: contentSpacing),
          child,
        ],
      ),
    );
  }
}
