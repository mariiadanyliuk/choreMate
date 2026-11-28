import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'app_card.dart';

/// Compact dashboard counter card (Всього / Процес / Виконано / Прострочено).
/// Also reused by the categories and history screens.
class AppStatCard extends StatelessWidget {
  const AppStatCard({
    super.key,
    required this.value,
    required this.label,
    required this.accent,
  });

  final String value;
  final String label;

  /// Colour for the number, e.g. the brand rose for «Всього».
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(16),
      borderColor: AppColors.borderSoft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: accent,
              height: 32 / 24,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.subtle,
              height: 15 / 12,
            ),
          ),
        ],
      ),
    );
  }
}
