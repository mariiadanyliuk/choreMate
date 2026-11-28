import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import '../constants/app_shadows.dart';

/// A single choice in an [AppOptionButtons] row.
class AppOptionButtonOption<T> {
  const AppOptionButtonOption(
    this.value,
    this.label, {
    this.accent,
    this.selectedBackground,
  });

  final T value;
  final String label;

  /// Accent used for the selected border and label (status/priority colours).
  final Color? accent;

  /// Tinted fill used when this option is selected.
  final Color? selectedBackground;
}

/// A row of equal-width 36px outlined option buttons, used for the task
/// status (quick change) and priority selectors.
///
/// Matches the Figma buttons: white surface, 1.7px soft border and 8px radius
/// when unselected; a tinted fill with the accent border and label when
/// selected. Pressing any option adds the two-layer Figma shadow.
class AppOptionButtons<T> extends StatelessWidget {
  const AppOptionButtons({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.height = 36,
    this.gap = 8,
  });

  final List<AppOptionButtonOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < options.length; i++) ...[
          if (i > 0) SizedBox(width: gap),
          Expanded(
            child: _OptionButton<T>(
              option: options[i],
              selected: options[i].value == value,
              height: height,
              onTap: () => onChanged(options[i].value),
            ),
          ),
        ],
      ],
    );
  }
}

class _OptionButton<T> extends StatefulWidget {
  const _OptionButton({
    required this.option,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final AppOptionButtonOption<T> option;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  State<_OptionButton<T>> createState() => _OptionButtonState<T>();
}

class _OptionButtonState<T> extends State<_OptionButton<T>> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final Color accent = widget.option.accent ?? AppColors.primary;
    final Color foreground = widget.selected ? accent : AppColors.subtle;

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: widget.onTap,
        onHighlightChanged: (value) {
          setState(() => _pressed = value);
        },
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: widget.height,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: widget.selected
                ? (widget.option.selectedBackground ?? Colors.white)
                : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: widget.selected ? accent : AppColors.borderSoft,
              width: 1.7,
            ),
            boxShadow: _pressed ? AppShadows.raised : null,
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              widget.option.label,
              maxLines: 1,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: foreground,
                height: 20 / 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
