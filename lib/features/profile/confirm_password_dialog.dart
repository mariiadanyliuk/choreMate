import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_dialog_actions.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/custom_text_field.dart';

/// Asks for the current password before a sensitive change (email update).
///
/// Returns the entered password, or null when the dialog is dismissed.
Future<String?> showConfirmPasswordDialog(BuildContext context) {
  return showDialog<String>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.4),
    builder: (BuildContext dialogContext) {
      return const _ConfirmPasswordDialog();
    },
  );
}

class _ConfirmPasswordDialog extends StatefulWidget {
  const _ConfirmPasswordDialog();

  @override
  State<_ConfirmPasswordDialog> createState() => _ConfirmPasswordDialogState();
}

class _ConfirmPasswordDialogState extends State<_ConfirmPasswordDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _confirm() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(_controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.all(16),
      child: AppModal(
        title: 'Підтвердіть зміну email',
        subtitle: 'Введіть поточний пароль, щоб зберегти нову пошту.',
        width: 420,
        onClose: () => Navigator.of(context).pop(),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomTextField(
                controller: _controller,
                labelText: 'Поточний пароль',
                hintText: '••••••••',
                obscureText: true,
                height: 40,
                labelColor: AppColors.label,
                hintColor: AppColors.faint,
                borderColor: AppColors.borderSoft,
                validator: (value) => (value == null || value.isEmpty)
                    ? 'Введіть поточний пароль'
                    : null,
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
              const SizedBox(height: 20),
              AppDialogActions(
                cancelLabel: 'Скасувати',
                confirmLabel: 'Підтвердити',
                onCancel: () => Navigator.of(context).pop(),
                onConfirm: _confirm,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
