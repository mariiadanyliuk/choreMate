import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// A single row inside [showAppDropdown].
class AppDropdownOption<T> {
  const AppDropdownOption({
    required this.value,
    required this.label,
    this.leading,
    this.trailing,
  });

  final T value;
  final String label;
  final Widget? leading;
  final Widget? trailing;
}

/// Opens an app-styled dropdown list anchored below the field that owns
/// [context]. Used by the task form selects and the date choice field.
Future<T?> showAppDropdown<T>(
  BuildContext context, {
  required List<AppDropdownOption<T>> options,
  T? selected,
  double width = 0,
}) {
  final RenderBox box = context.findRenderObject() as RenderBox;
  final Offset offset = box.localToGlobal(Offset.zero);
  final Size size = box.size;
  final double menuWidth = width > 0 ? width : size.width;

  final RenderBox overlay =
      Overlay.of(context).context.findRenderObject() as RenderBox;
  final double top = offset.dy + size.height + 4;
  final double spaceBelow = overlay.size.height - top - 16;
  final double spaceAbove = offset.dy - 16;

  return showMenu<T>(
    context: context,
    position: RelativeRect.fromLTRB(
      offset.dx,
      top,
      overlay.size.width - offset.dx - menuWidth,
      overlay.size.height - top,
    ),
    constraints: BoxConstraints(
      minWidth: menuWidth,
      maxWidth: menuWidth,
      maxHeight: spaceBelow >= 200
          ? spaceBelow.clamp(200, 360)
          : spaceAbove.clamp(120, 360),
    ),
    color: Colors.white,
    elevation: 10,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: AppColors.borderSoft, width: 0.8),
    ),
    items: [
      for (final AppDropdownOption<T> option in options)
        PopupMenuItem<T>(
          value: option.value,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: SizedBox(
            width: menuWidth - 12,
            child: Container(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: option.value == selected
                    ? AppColors.primarySoft
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  if (option.leading != null) ...[
                    option.leading!,
                    const SizedBox(width: 10),
                  ],
                  Expanded(
                    child: Text(
                      option.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: option.value == selected
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: option.value == selected
                            ? AppColors.primary
                            : AppColors.heading,
                        height: 20 / 14,
                      ),
                    ),
                  ),
                  if (option.trailing != null) ...[
                    const SizedBox(width: 8),
                    option.trailing!,
                  ],
                  if (option.value == selected)
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Icon(
                        Icons.check_rounded,
                        size: 16,
                        color: AppColors.primary,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}
