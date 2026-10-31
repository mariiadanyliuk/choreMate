import 'package:flutter/material.dart';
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

  @override
  Widget build(BuildContext context) {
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
            onTap: onTap,
            onChanged: onChanged,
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
                  ? EdgeInsets.symmetric(horizontal: 12, vertical: verticalPadding ?? 10)
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: border, width: borderWidth),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: border, width: borderWidth),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.primary),
              ),
            ),
          ),
        ),
      ],
    );
  }
}