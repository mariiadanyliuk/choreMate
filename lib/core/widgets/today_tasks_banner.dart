import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// Peach «⚡ На сьогодні» summary banner with the due-today task chips.
/// Reused on the dashboard and on the categories screen.
class TodayTasksBanner extends StatelessWidget {
  const TodayTasksBanner({super.key, required this.tasks, this.onTaskTap});

  final List<String> tasks;
  final ValueChanged<String>? onTaskTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.doneTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.doneTint, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '⚡ На сьогодні — ${tasks.length} завдань',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.categoryRust,
              height: 20 / 14,
            ),
          ),
          if (tasks.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final String title in tasks)
                  Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: onTaskTap == null ? null : () => onTaskTap!(title),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.borderSoft,
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          title,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.heading,
                            height: 20 / 14,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
