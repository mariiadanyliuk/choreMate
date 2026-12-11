import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/task_editor_cubits.dart';
import '../../core/widgets/task_card.dart' as tc;
import '../../repositories/task_repository.dart';
import 'task_details_dialog.dart';
import 'task_form_dialog.dart';

/// A single modal route that switches between task details and the edit form.
///
/// Previously «Редагувати» popped the details dialog and only opened the form
/// in a post-frame callback. That left one frame with no modal at all, so the
/// blurred scrim flashed and the panel jumped. Keeping both states inside one
/// route lets the panel cross-fade in place, with no background flash.
///
/// Saving the edit form is handled by [UpdateTaskCubit].
class TaskDialogFlow extends StatefulWidget {
  const TaskDialogFlow({
    super.key,
    required this.task,
    required this.repository,
    required this.onStatusChanged,
    required this.onSaved,
    required this.onDeleteRequested,
  });

  final tc.TaskData task;

  /// Repository the edit form writes through (via [UpdateTaskCubit]).
  final TaskRepository repository;

  /// Quick status change from the details view (persisted silently).
  final ValueChanged<tc.TaskData> onStatusChanged;

  /// Called with the stored task after [TaskUpdateSuccess]; the modal closes.
  final ValueChanged<tc.TaskData> onSaved;

  /// Requested deletion from the details view. The flow closes first and lets
  /// the parent open the confirmation dialog (the same flow as before).
  final ValueChanged<tc.TaskData> onDeleteRequested;

  @override
  State<TaskDialogFlow> createState() => _TaskDialogFlowState();
}

class _TaskDialogFlowState extends State<TaskDialogFlow> {
  late tc.TaskData _current = widget.task;
  late final UpdateTaskCubit _updateCubit = UpdateTaskCubit(
    repository: widget.repository,
  );
  bool _editing = false;

  @override
  void dispose() {
    _updateCubit.close();
    super.dispose();
  }

  void _openEdit() => setState(() => _editing = true);

  void _cancelEdit() => setState(() => _editing = false);

  void _onUpdateState(BuildContext context, UpdateTaskState state) {
    if (state is! TaskUpdateSuccess) return;
    _current = state.task;
    widget.onSaved(state.task);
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
    return BlocProvider<UpdateTaskCubit>.value(
      value: _updateCubit,
      child: BlocConsumer<UpdateTaskCubit, UpdateTaskState>(
        listener: _onUpdateState,
        builder: (BuildContext context, UpdateTaskState state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: _editing
                ? TaskFormDialog(
                    key: const ValueKey<String>('task-form'),
                    initialTask: _current,
                    title: 'Редагування завдання',
                    busy: state is TaskUpdating,
                    errorText: state is TaskUpdateError ? state.message : null,
                    onSubmit: _updateCubit.update,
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
        },
      ),
    );
  }
}
