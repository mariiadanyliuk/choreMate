import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/task_assignees.dart';
import '../../core/constants/task_categories.dart';
import '../../core/session/current_user.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_dialog_actions.dart';
import '../../core/widgets/app_date_choice_field.dart';
import '../../core/widgets/app_date_time_picker_dialog.dart';
import '../../core/widgets/app_field_row.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/app_option_buttons.dart';
import '../../core/widgets/app_select_field.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/task_card.dart' as tc;
import '../../core/widgets/user_avatar.dart';

/// Create/edit task modal (Figma 127:1180 / 139:1652). Returns the resulting
/// [tc.TaskData] via Navigator.pop when saved.
class TaskFormDialog extends StatefulWidget {
  const TaskFormDialog({
    super.key,
    this.initialTask,
    this.title = 'Нове завдання',
    this.onSubmit,
    this.onCancel,
    this.busy = false,
    this.errorText,
  });

  final tc.TaskData? initialTask;
  final String title;

  /// True while a state manager is saving the task: the save button shows
  /// progress and ignores further taps.
  final bool busy;

  /// Error from the state manager (e.g. a rejected Firestore write).
  final String? errorText;

  /// When provided, the dialog hands the result to this callback instead of
  /// popping the route. Used by [TaskDialogFlow] so editing can happen inside
  /// the already-open details modal.
  final ValueChanged<tc.TaskData>? onSubmit;

  /// When provided, «Скасувати» / ✕ call this instead of popping the route.
  final VoidCallback? onCancel;

  @override
  State<TaskFormDialog> createState() => _TaskFormDialogState();
}

class _TaskFormDialogState extends State<TaskFormDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _deadlineController;

  late tc.TaskCategory _category;
  late TaskAssignee _assignee;
  late tc.TaskStatus _status;
  late tc.TaskPriority _priority;

  @override
  void initState() {
    super.initState();
    final tc.TaskData? task = widget.initialTask;
    _titleController = TextEditingController(text: task?.title ?? '');
    _descriptionController = TextEditingController(
      text: task?.description ?? '',
    );
    _deadlineController = TextEditingController(
      text: task?.dueDateText ?? _defaultDeadline(),
    );
    _category = task?.category ?? taskCategories.first;
    // New chores default to the signed-in member, otherwise the admin.
    _assignee = task != null
        ? assigneeByInitials(task.assigneeInitials)
        : taskAssignees.firstWhere(
            (TaskAssignee a) => a.initials == currentUserInitials,
            orElse: () => taskAssignees.first,
          );
    _status = task?.status ?? tc.TaskStatus.todo;
    _priority = task?.priority ?? tc.TaskPriority.medium;
  }

  String _defaultDeadline() {
    final DateTime now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')} 09:00';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _deadlineController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final DateTime initial =
        AppDateChoiceField.parseDateTime(_deadlineController.text) ??
        DateTime.now();
    final DateTime? picked = await showAppDateTimePicker(
      context,
      initialValue: initial,
    );
    if (picked == null || !mounted) return;
    _deadlineController.text = AppDateChoiceField.formatDateTime(
      picked,
      picked.hour,
      picked.minute,
    );
    setState(() {});
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final String title = _titleController.text.trim();
    final tc.TaskData? initial = widget.initialTask;
    final tc.TaskData result = tc.TaskData(
      id: initial?.id ?? '',
      title: title,
      category: _category,
      dueDateText: _deadlineController.text.trim().isEmpty
          ? _defaultDeadline()
          : _deadlineController.text.trim(),
      priority: _priority,
      status: _status,
      assigneeInitials: _assignee.initials,
      description: _descriptionController.text.trim(),
      author: initial?.author ?? 'Марія Данилюк',
      createdAt: initial?.createdAt ?? '2026-09-20',
      reminder: initial?.reminder ?? '✓ 09:00',
      dueToday: initial?.dueToday ?? false,
    );
    if (widget.onSubmit != null) {
      widget.onSubmit!(result);
      return;
    }
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: widget.title,
      width: 576,
      headerPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: widget.onCancel ?? () => Navigator.of(context).pop(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomTextField(
              controller: _titleController,
              labelText: 'Назва завдання',
              hintText: 'Прибрати на кухні',
              height: 40,
              validator: requiredValidator,
              autovalidateMode: AutovalidateMode.onUserInteraction,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _descriptionController,
              labelText: "Опис (необов'язково)",
              hintText: 'Деталі завдання...',
              height: 78,
              maxLines: 3,
              verticalPadding: 8,
            ),
            const SizedBox(height: 16),
            AppFieldRow(
              children: [
                AppSelectField<tc.TaskCategory>(
                  label: 'Категорія / Зона',
                  value: _category,
                  items: taskCategories,
                  itemLabel: (c) => c.name,
                  itemLeading: (c) =>
                      Text(c.emoji, style: const TextStyle(fontSize: 16)),
                  onChanged: (v) => setState(() => _category = v),
                ),
                AppSelectField<TaskAssignee>(
                  label: 'Виконавець',
                  value: _assignee,
                  items: taskAssignees,
                  itemLabel: (a) => a.name,
                  itemLeading: (a) => UserAvatar(
                    initials: a.initials,
                    size: 22,
                    imageUrl: currentUserPhotoFor(a.initials),
                  ),
                  onChanged: (v) => setState(() => _assignee = v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppFieldRow(
              children: [
                AppDateChoiceField(
                  label: 'Кінцевий термін',
                  value: _deadlineController.text,
                  onChanged: (value) =>
                      setState(() => _deadlineController.text = value),
                  onPickCustom: _pickDeadline,
                ),
                AppSelectField<tc.TaskStatus>(
                  label: 'Статус',
                  value: _status,
                  items: const [
                    tc.TaskStatus.todo,
                    tc.TaskStatus.inProgress,
                    tc.TaskStatus.done,
                  ],
                  itemLabel: (s) => s.label,
                  itemLeading: (s) => _ChoiceDot(color: s.accent),
                  onChanged: (v) => setState(() => _status = v),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Text(
              'Пріоритет',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColors.label,
              ),
            ),
            const SizedBox(height: 8),
            AppOptionButtons<tc.TaskPriority>(
              value: _priority,
              onChanged: (v) => setState(() => _priority = v),
              options: [
                AppOptionButtonOption(
                  tc.TaskPriority.low,
                  tc.TaskPriority.low.label,
                  accent: tc.TaskPriority.low.foreground,
                  selectedBackground: tc.TaskPriority.low.background,
                ),
                AppOptionButtonOption(
                  tc.TaskPriority.medium,
                  tc.TaskPriority.medium.label,
                  accent: tc.TaskPriority.medium.foreground,
                  selectedBackground: tc.TaskPriority.medium.background,
                ),
                AppOptionButtonOption(
                  tc.TaskPriority.high,
                  tc.TaskPriority.high.label,
                  accent: tc.TaskPriority.high.foreground,
                  selectedBackground: tc.TaskPriority.high.background,
                ),
              ],
            ),
            if (widget.errorText != null) ...[
              const SizedBox(height: 16),
              Text(
                widget.errorText!,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.dangerStrong,
                ),
              ),
            ],
            const SizedBox(height: 24),
            AppDialogActions(
              cancelLabel: 'Скасувати',
              confirmLabel: widget.busy ? 'Збереження…' : 'Зберегти завдання',
              onCancel: widget.onCancel ?? () => Navigator.of(context).pop(),
              onConfirm: widget.busy ? () {} : _save,
            ),
          ],
        ),
      ),
    );
  }
}

class _ChoiceDot extends StatelessWidget {
  const _ChoiceDot({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
