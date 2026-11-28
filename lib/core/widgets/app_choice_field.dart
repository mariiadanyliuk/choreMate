import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// App-styled read-only choice field used by the task form for category,
/// assignee, deadline and status.
///
/// It mirrors the text inputs (40px white surface, 8px radius, 0.8px border)
/// and adds a leading visual plus a chevron so every selectable field reads as
/// a single interaction pattern.
class AppChoiceField extends StatelessWidget {
  const AppChoiceField({
    super.key,
    this.label,
    required this.value,
    this.leading,
    this.onTap,
    this.height = 40,
    this.labelSpacing = 6,
  });

  final String? label;
  final String value;
  final Widget? leading;
  final VoidCallback? onTap;
  final double height;
  final double labelSpacing;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null && label!.isNotEmpty) ...[
          Text(
            label!,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.label,
              height: 20 / 14,
            ),
          ),
          SizedBox(height: labelSpacing),
        ],
        SizedBox(
          height: height,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderSoft, width: 0.8),
                ),
                child: Row(
                  children: [
                    if (leading != null) ...[
                      leading!,
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: Text(
                        value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.heading,
                          height: 20 / 14,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.subtle,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
