import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/widgets/app_dialog_actions.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/task_card.dart' as tc;

/// Delete confirmation modal (Figma 141:3995).
class DeleteTaskDialog extends StatelessWidget {
  const DeleteTaskDialog({super.key, required this.task});

  final tc.TaskData task;

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: 'Підтвердження видалення',
      width: 384,
      headerPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: () => Navigator.of(context).pop(false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F0),
              shape: BoxShape.circle,
            ),
            child: Text(
              '!',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.dangerHeading,
                height: 28 / 20,
              ),
            ),
          ),
          const SizedBox(height: 20),
          RichText(
            text: TextSpan(
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.label,
                height: 22.75 / 14,
              ),
              children: [
                const TextSpan(
                  text: 'Ви впевнені, що хочете видалити завдання ',
                ),
                TextSpan(
                  text: '«${task.title}»',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heading,
                    height: 22.75 / 14,
                  ),
                ),
                const TextSpan(text: '? Цю дію неможливо скасувати.'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppDialogActions(
            cancelLabel: 'Скасувати',
            confirmLabel: 'Видалити',
            onCancel: () => Navigator.of(context).pop(false),
            onConfirm: () => Navigator.of(context).pop(true),
            confirmBackground: AppColors.dangerStrong,
            confirmForeground: Colors.white,
          ),
        ],
      ),
    );
  }
}
