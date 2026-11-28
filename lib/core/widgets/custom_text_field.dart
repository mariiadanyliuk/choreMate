import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.labelText,
    this.obscureText = false,
    this.prefixIcon,
    this.suffixIcon,
    this.keyboardType,
    this.height,
    this.labelColor,
    this.textColor,
    this.hintColor,
    this.borderColor,
    this.borderWidth = 1,
    this.labelSpacing = 6,
    this.onChanged,
    this.maxLines = 1,
    this.readOnly = false,
    this.onTap,
    this.verticalPadding,
    this.enabled = true,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  final TextEditingController controller;
  final String? hintText;
  final String? labelText;
  final bool obscureText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final TextInputType? keyboardType;

  /// Exact field height (e.g. 40 per the Figma design). Null keeps the previous auto-height behaviour.
  final double? height;
  final Color? labelColor;
  final Color? textColor;
  final Color? hintColor;
  final Color? borderColor;

  /// Input outline width (0.8 in the Figma forms).
  final double borderWidth;

  /// Gap between the label and the input
  final double labelSpacing;
  final ValueChanged<String>? onChanged;
  final int maxLines;
  final bool readOnly;
  final VoidCallback? onTap;
  final double? verticalPadding;

  /// Set to false while an async request is running to block input.
  final bool enabled;

  /// Optional `Form` validator. When set, the field registers itself with the
  /// nearest [Form] and renders the returned message under the input.
  final FormFieldValidator<String>? validator;

  /// When [validator] is set, controls when the error appears.
  final AutovalidateMode autovalidateMode;

  @override
  Widget build(BuildContext context) {
    if (validator == null) return _field();

    return FormField<String>(
      initialValue: controller.text,
      autovalidateMode: autovalidateMode,
      validator: (String? value) => validator!(controller.text),
      builder: (FormFieldState<String> state) {
        return _field(
          errorText: state.errorText,
          onChangedOverride: (String value) {
            onChanged?.call(value);
            state.didChange(value);
          },
        );
      },
    );
  }

  Widget _field({String? errorText, ValueChanged<String>? onChangedOverride}) {
    final Color border = borderColor ?? AppColors.border;
    final bool fixedHeight = height != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (labelText != null && labelText!.isNotEmpty) ...[
          Text(
            labelText!,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: labelColor ?? AppColors.textPrimary,
              height: 20 / 14,
            ),
          ),
          SizedBox(height: labelSpacing),
        ],
        SizedBox(
          height: height,
          child: TextField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            maxLines: maxLines,
            readOnly: readOnly,
            enabled: enabled,
            onTap: onTap,
            onChanged: onChangedOverride ?? onChanged,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: textColor ?? AppColors.textPrimary,
              height: 20 / 14,
            ),
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: GoogleFonts.inter(
                fontSize: 14,
                color: hintColor ?? AppColors.textSecondary,
                height: 20 / 14,
              ),
              prefixIcon: prefixIcon,
              suffixIcon: suffixIcon,
              filled: true,
              fillColor: Colors.white,
              isCollapsed: fixedHeight,
              contentPadding: fixedHeight
                  ? EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: verticalPadding ?? 10,
                    )
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: errorText != null ? AppColors.dangerStrong : border,
                  width: borderWidth,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: errorText != null ? AppColors.dangerStrong : border,
                  width: borderWidth,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: errorText != null
                      ? AppColors.dangerStrong
                      : AppColors.primary,
                ),
              ),
            ),
          ),
        ),
        if (errorText != null && errorText.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.dangerStrong,
              height: 16 / 12,
            ),
          ),
        ],
      ],
    );
  }
}
