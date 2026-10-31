import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'app_button.dart';
import 'app_modal.dart';

/// Centered confirmation notification (Figma 141:3652): a rose icon badge,
/// a short success title, an explanatory line and one full-width action.
///
/// Reusable for every «… надіслано / збережено / видалено» notification; the
/// modal header keeps the name of the flow that triggered it.
class AppResultDialog extends StatelessWidget {
  const AppResultDialog({
    super.key,
    required this.headerTitle,
    required this.icon,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.onAction,
    this.width = 384,
  });

  /// Modal header, e.g. «Запросити учасника».
  final String headerTitle;

  /// Glyph displayed inside the 48px badge, e.g. `✉`.
  final String icon;
  final String title;
  final String description;
  final String actionLabel;
  final VoidCallback onAction;
  final double width;

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: headerTitle,
      width: width,
      headerPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      bodyPadding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: onAction,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Text(
                icon,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  color: AppColors.primary,
                  height: 32 / 24,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.heading,
              height: 20 / 16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.subtle,
              height: 20 / 14,
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: actionLabel,
            onPressed: onAction,
            expand: true,
          ),
        ],
      ),
    );
  }
}
