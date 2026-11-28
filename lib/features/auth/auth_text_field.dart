import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/custom_text_field.dart';

/// Vertical gap between consecutive auth field blocks on the login, signup and
/// password-restore forms.
const double authFieldGap = 8;

/// Single text field style used by every auth screen (Figma 97:6 / 97:86 /
/// 101:6): 14px medium label, 6px gap, 40px white input with an 8px radius,
/// 0.8px soft border and 12px inner padding.
///
/// Reuse it for any new auth form (reset password, check email…) so the
/// login, signup and restore screens can never drift apart.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText,
    this.obscureText = false,
    this.keyboardType,
    this.hintColor,
    this.enabled = true,
    this.validator,
    this.autovalidateMode = AutovalidateMode.disabled,
  });

  final TextEditingController controller;
  final String labelText;
  final String? hintText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final bool enabled;

  /// Optional `Form` validator, forwarded to [CustomTextField].
  final FormFieldValidator<String>? validator;
  final AutovalidateMode autovalidateMode;

  /// Defaults to the Figma placeholder grey; pass [AppColors.heading] when the
  /// design shows an entered value instead of a placeholder.
  final Color? hintColor;

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: controller,
      labelText: labelText,
      hintText: hintText,
      obscureText: obscureText,
      keyboardType: keyboardType,
      height: 40,
      labelSpacing: 6,
      labelColor: AppColors.label,
      textColor: AppColors.heading,
      hintColor: hintColor ?? AppColors.faint,
      borderColor: AppColors.borderSoft,
      borderWidth: 0.8,
      enabled: enabled,
      validator: validator,
      autovalidateMode: autovalidateMode,
    );
  }
}
