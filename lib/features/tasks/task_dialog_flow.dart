import 'package:material_ui/material_ui.dart';

import '../../core/widgets/task_card.dart' as tc;
import 'task_details_dialog.dart';
import 'task_form_dialog.dart';

/// A single modal route that switches between task details and the edit form.
///
/// Previously «Редагувати» popped the details dialog and only opened the form
/// in a post-frame callback. That left one frame with no modal at all, so the
/// blurred scrim flashed and the panel jumped. Keeping both states inside one
/// route lets the panel cross-fade in place, with no background flash.
class TaskDialogFlow extends StatefulWidget {
  const TaskDialogFlow({
    super.key,
    required this.task,
    required this.onStatusChanged,
    required this.onSaved,
    required this.onDeleteRequested,
  });

  final tc.TaskData task;

  /// Quick status change from the details view (persisted silently).
  final ValueChanged<tc.TaskData> onStatusChanged;

  /// Result of the edit form (persisted, then the modal closes).
  final ValueChanged<tc.TaskData> onSaved;

  /// Requested deletion from the details view. The flow closes first and lets
  /// the parent open the confirmation dialog (the same flow as before).
  final ValueChanged<tc.TaskData> onDeleteRequested;

  @override
  State<TaskDialogFlow> createState() => _TaskDialogFlowState();
}

class _TaskDialogFlowState extends State<TaskDialogFlow> {
  late tc.TaskData _current = widget.task;
  bool _editing = false;

  void _openEdit() => setState(() => _editing = true);

  void _cancelEdit() => setState(() => _editing = false);

  void _submit(tc.TaskData updated) {
    _current = updated;
    widget.onSaved(updated);
    if (mounted) Navigator.of(context).pop();
  }

  void _requestDelete() {
    Navigator.of(context).pop();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.onDeleteRequested(_current);
    });
  }

  void _changeStatus(tc.TaskStatus status) {
    final tc.TaskData updated = _current.copyWith(status: status);
    setState(() => _current = updated);
    widget.onStatusChanged(updated);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeIn,
      child: _editing
          ? TaskFormDialog(
              key: const ValueKey<String>('task-form'),
              initialTask: _current,
              title: 'Редагування завдання',
              onSubmit: _submit,
              onCancel: _cancelEdit,
            )
          : TaskDetailsDialog(
              key: const ValueKey<String>('task-details'),
              task: _current,
              popOnAction: false,
              onEdit: _openEdit,
              onDelete: _requestDelete,
              onStatusChanged: _changeStatus,
            ),
    );
  }
}
