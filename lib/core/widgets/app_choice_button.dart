import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';

/// Selectable 40px option button used for the interface language and other
/// binary choices (list/kanban style alternatives, settings toggles…).
///
/// Selected: rose fill, brand 1.6px border and brand semibold text.
/// Unselected: white fill, soft border and muted text.
class AppChoiceButton extends StatefulWidget {
  const AppChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.height = 40,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final double height;

  @override
  State<AppChoiceButton> createState() => _AppChoiceButtonState();
}

class _AppChoiceButtonState extends State<AppChoiceButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: widget.selected ? AppColors.primarySoft : Colors.white,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: (value) => setState(() => _pressed = value),
        borderRadius: BorderRadius.circular(8),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          height: widget.height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: widget.selected ? AppColors.primary : AppColors.borderSoft,
              width: 1.7,
            ),
            boxShadow: _pressed ? AppShadows.raised : null,
          ),
          child: Text(
            widget.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: widget.selected ? AppColors.primary : AppColors.subtle,
              height: 20 / 14,
            ),
          ),
        ),
      ),
    );
  }
}
