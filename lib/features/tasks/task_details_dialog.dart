import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/task_assignees.dart';
import '../../core/constants/task_categories.dart';
import '../../core/widgets/app_dialog_actions.dart';
import '../../core/widgets/app_info_tile.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/app_option_buttons.dart';
import '../../core/widgets/task_card.dart' as tc;

/// Open task modal (Figma 45:2387). Shows details, quick status change and
/// edit/delete actions.
class TaskDetailsDialog extends StatefulWidget {
  const TaskDetailsDialog({
    super.key,
    required this.task,
    this.onEdit,
    this.onDelete,
    this.onStatusChanged,
    this.popOnAction = true,
  });

  final tc.TaskData task;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final ValueChanged<tc.TaskStatus>? onStatusChanged;

  /// When false the edit/delete buttons only invoke their callbacks and leave
  /// navigation to the parent. [TaskDialogFlow] uses this to swap the panel
  /// content without closing and reopening a modal route.
  final bool popOnAction;

  @override
  State<TaskDetailsDialog> createState() => _TaskDetailsDialogState();
}

class _TaskDetailsDialogState extends State<TaskDetailsDialog> {
  late tc.TaskData _task;

  @override
  void initState() {
    super.initState();
    _task = widget.task;
  }

  void _changeStatus(tc.TaskStatus status) {
    setState(
      () => _task = tc.TaskData(
        title: _task.title,
        category: _task.category,
        dueDateText: _task.dueDateText,
        priority: _task.priority,
        status: status,
        assigneeInitials: _task.assigneeInitials,
        description: _task.description,
        author: _task.author,
        createdAt: _task.createdAt,
        reminder: _task.reminder,
        dueToday: _task.dueToday,
      ),
    );
    widget.onStatusChanged?.call(status);
  }

  @override
  Widget build(BuildContext context) {
    final tc.TaskData task = _task;
    final String assigneeName = assigneeByInitials(task.assigneeInitials).name;

    return AppModal(
      title: 'Деталі завдання',
      width: 512,
      headerPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            task.title,
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: AppColors.heading,
              height: 28 / 18,
            ),
          ),
          const SizedBox(height: 4),
          if (task.description.isNotEmpty)
            Text(
              task.description,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.subtle,
                height: 22.75 / 14,
              ),
            ),
          const SizedBox(height: 20),
          AppInfoGrid(
            fullWidthLast: true,
            children: [
              AppInfoTile(label: 'Категорія', value: task.category.label),
              AppInfoTile(label: 'Виконавець', value: assigneeName),
              AppInfoTile(
                label: 'Дедлайн',
                value: task.dueDateText.split(' ').first,
              ),
              AppInfoTile(label: 'Автор', value: task.author),
              AppInfoTile(label: 'Створено', value: task.createdAt),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Змінити статус',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: AppColors.label,
              height: 20 / 14,
            ),
          ),
          const SizedBox(height: 8),
          AppOptionButtons<tc.TaskStatus>(
            value: task.status,
            onChanged: _changeStatus,
            options: [
              AppOptionButtonOption(
                tc.TaskStatus.todo,
                tc.TaskStatus.todo.label,
                accent: tc.TaskStatus.todo.accent,
                selectedBackground: tc.TaskStatus.todo.tint,
              ),
              AppOptionButtonOption(
                tc.TaskStatus.inProgress,
                tc.TaskStatus.inProgress.label,
                accent: tc.TaskStatus.inProgress.accent,
                selectedBackground: tc.TaskStatus.inProgress.tint,
              ),
              AppOptionButtonOption(
                tc.TaskStatus.done,
                tc.TaskStatus.done.label,
                accent: tc.TaskStatus.done.accent,
                selectedBackground: tc.TaskStatus.done.tint,
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppDialogActions(
            cancelLabel: 'Редагувати',
            confirmLabel: 'Видалити',
            onCancel: () {
              if (!widget.popOnAction) {
                widget.onEdit?.call();
                return;
              }
              Navigator.of(context).pop();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.onEdit?.call();
              });
            },
            onConfirm: () {
              if (!widget.popOnAction) {
                widget.onDelete?.call();
                return;
              }
              Navigator.of(context).pop();
              WidgetsBinding.instance.addPostFrameCallback((_) {
                widget.onDelete?.call();
              });
            },
            cancelBackground: const Color(0xFFF7F7F8),
            cancelForeground: AppColors.heading,
            confirmBackground: AppColors.dangerStrong,
            confirmForeground: Colors.white,
          ),
        ],
      ),
    );
  }
}
