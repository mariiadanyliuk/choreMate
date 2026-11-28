import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'app_panel_card.dart';

/// Destructive settings card with a red heading, a short explanation and one
/// or more outlined/danger actions. Reused by the profile and, later, by the
/// household settings (leave household, remove member…).
class AppDangerZoneCard extends StatelessWidget {
  const AppDangerZoneCard({
    super.key,
    required this.description,
    required this.actions,
    this.title = 'Небезпечна зона',
  });

  final String title;
  final String description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return AppPanelCard(
      title: title,
      titleColor: AppColors.dangerHeading,
      borderColor: AppColors.dangerBorder,
      contentSpacing: 8,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            description,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.subtle,
              height: 20 / 14,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }
}
