import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

/// Compact brand button (40px high) used in toolbars, e.g.
/// «+ Додати завдання». Pass [expand] to stretch it full width.
///
/// Disabled buttons fade to 40% (the Figma treatment for the onboarding
/// «Створити» / «Приєднатися» actions).
class AppButton extends StatefulWidget {
  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.height = 40,
    this.expand = false,
    this.fontSize = 14,
    this.background = AppColors.primary,
    this.foreground = Colors.white,
    this.borderColor,
    this.horizontalPadding = 16,
    this.hoverColor,
    this.hoverForeground,
  });

  final String label;
  final VoidCallback? onPressed;
  final double height;
  final bool expand;
  final double fontSize;
  final Color background;
  final Color foreground;

  /// Optional outline, e.g. the grey «Приєднатися» button.
  final Color? borderColor;

  /// Horizontal inner padding. The compact 32px actions use 12 per Figma.
  final double horizontalPadding;

  /// Hover color for the button background
  final Color? hoverColor;

  /// Hover color for the label. Defaults to [foreground].
  final Color? hoverForeground;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final Color? border = widget.borderColor;
    final bool disabled = widget.onPressed == null;

    // Determine background color based on hover state
    final Color backgroundColor = widget.hoverColor != null
        ? (_isHovered ? widget.hoverColor! : widget.background)
        : widget.background;

    final Color effectiveBackground = disabled
        ? widget.background.withValues(alpha: 0.4)
        : backgroundColor;

    // Determine foreground color based on hover state
    final Color baseForeground = _isHovered
        ? (widget.hoverForeground ?? widget.foreground)
        : widget.foreground;
    final Color effectiveForeground = disabled
        ? widget.foreground.withValues(alpha: 0.4)
        : baseForeground;

    // onHover callback for ElevatedButton
    void onHover(bool hovered) {
      setState(() => _isHovered = hovered);
    }

    final Widget button = SizedBox(
      height: widget.height,
      child: ElevatedButton(
        onPressed: widget.onPressed,
        onHover: onHover,
        style: ElevatedButton.styleFrom(
          backgroundColor: effectiveBackground,
          foregroundColor: effectiveForeground,
          disabledBackgroundColor: widget.background.withValues(alpha: 0.4),
          disabledForegroundColor: widget.foreground.withValues(alpha: 0.4),
          elevation: 0,
          minimumSize: Size.zero,
          padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          side: border == null
              ? BorderSide.none
              : BorderSide(
                  color: disabled ? border.withValues(alpha: 0.4) : border,
                ),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            widget.label,
            style: GoogleFonts.inter(
              fontSize: widget.fontSize,
              fontWeight: FontWeight.w600,
              color: effectiveForeground,
              height: 20 / widget.fontSize,
            ),
          ),
        ),
      ),
    );

    // No shadow, no pressed state lift - plain button
    return button;
  }
}
