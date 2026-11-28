import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// Bordered section card with a small uppercase eyebrow, a title, an optional
/// description and arbitrary content. Matches the two onboarding sections and
/// is reused by the household / invitation dialogs.
class AppSectionCard extends StatelessWidget {
  const AppSectionCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.child,
    this.description,
    this.eyebrowColor = AppColors.primary,
    this.padding = const EdgeInsets.all(20),
  });

  final String eyebrow;
  final String title;
  final String? description;
  final Widget child;
  final Color eyebrowColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final String? descriptionText = description;
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft, width: 0.8),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: eyebrowColor,
              height: 16.5 / 11,
              letterSpacing: 0.55,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.heading,
                height: 24 / 16,
              ),
            ),
          ),
          if (descriptionText != null) ...[
            const SizedBox(height: 4),
            Text(
              descriptionText,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.subtle,
                height: 20 / 14,
              ),
            ),
          ],
          Padding(padding: const EdgeInsets.only(top: 20), child: child),
        ],
      ),
    );
  }
}
