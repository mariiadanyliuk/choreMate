import 'package:flutter/material.dart';

import '../../core/widgets/app_result_dialog.dart';

/// «Запрошення надіслано!» notification (Figma 141:3652). Shown after the
/// admin submits [InviteMemberDialog]; reused for any invite confirmation.
class InvitationSentDialog extends StatelessWidget {
  const InvitationSentDialog({
    super.key,
    required this.email,
  });

  final String email;

  @override
  Widget build(BuildContext context) {
    return AppResultDialog(
      headerTitle: 'Запросити учасника',
      icon: '✉',
      title: 'Запрошення надіслано!',
      description: 'Інструкції надіслано на $email',
      actionLabel: 'Готово',
      onAction: () => Navigator.of(context).pop(),
    );
  }
}
