import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class SegmentedOption<T> {
  const SegmentedOption(this.value, this.label);
  final T value;
  final String label;
}

enum SegmentedControlVariant { filter, view }

class SegmentedControl<T> extends StatelessWidget {
  const SegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.variant = SegmentedControlVariant.filter,
  });
  final List<SegmentedOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final SegmentedControlVariant variant;

  @override
  Widget build(BuildContext context) {
    final bool isFilter = variant == SegmentedControlVariant.filter;
    return Container(
      padding: isFilter ? const EdgeInsets.all(4) : EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isFilter ? AppColors.background : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: isFilter
            ? Border.all(color: AppColors.borderSoft, width: 0.8)
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < options.length; i++) ...[
            if (isFilter && i > 0) const SizedBox(width: 4),
            _SegmentButton<T>(
              label: options[i].label,
              selected: options[i].value == value,
              isFilter: isFilter,
              onChanged: () => onChanged(options[i].value),
            ),
          ],
        ],
      ),
    );
  }
}

class _SegmentButton<T> extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.isFilter,
    required this.onChanged,
  });
  final String label;
  final bool selected;
  final bool isFilter;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final Color textColor;
    if (isFilter) {
      textColor = selected ? AppColors.heading : AppColors.subtle;
    } else {
      textColor = selected ? Colors.white : AppColors.subtle;
    }

    // Filter: selected is a white pill with a soft shadow (no border);
    // unselected is plain transparent.
    // View: selected is a filled brand pill; unselected is transparent.
    final Color fillColor;
    if (isFilter) {
      fillColor = selected ? Colors.white : Colors.transparent;
    } else {
      fillColor = selected ? AppColors.primary : Colors.transparent;
    }

    final List<BoxShadow>? shadow = isFilter && selected
        ? const [
            BoxShadow(
              color: Color(0x14000000),
              offset: Offset(0, 1),
              blurRadius: 3,
            ),
            BoxShadow(
              color: Color(0x0A000000),
              offset: Offset(0, 1),
              blurRadius: 2,
            ),
          ]
        : null;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onChanged,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          height: isFilter ? 28 : 36,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(8),
            boxShadow: shadow,
          ),
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: isFilter ? 13 : 14,
              fontWeight: FontWeight.w500,
              color: textColor,
              height: isFilter ? 19.5 / 13 : 20 / 14,
            ),
          ),
        ),
      ),
    );
  }
}
