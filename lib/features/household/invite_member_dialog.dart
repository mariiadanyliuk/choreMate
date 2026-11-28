import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_dialog_actions.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/custom_text_field.dart';

/// «Запросити учасника» modal (Figma 141:3460): email field plus
/// «Скасувати» / «Надіслати». Pops with the entered email so the caller can
/// show the [AppResultDialog] confirmation.
class InviteMemberDialog extends StatefulWidget {
  const InviteMemberDialog({super.key, required this.householdName});

  final String householdName;

  @override
  State<InviteMemberDialog> createState() => _InviteMemberDialogState();
}

class _InviteMemberDialogState extends State<InviteMemberDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop(_emailController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: 'Запросити учасника',
      width: 384,
      headerPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: () => Navigator.of(context).pop(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Введіть email учасника, якого хочете запросити до '
              '«${widget.householdName}».',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.subtle,
                height: 20 / 14,
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _emailController,
              labelText: 'Email',
              hintText: 'member@email.ua',
              height: 40,
              keyboardType: TextInputType.emailAddress,
              validator: emailValidator,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 16),
            AppDialogActions(
              cancelLabel: 'Скасувати',
              confirmLabel: 'Надіслати',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
