import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/task_editor_cubits.dart';
import '../../core/widgets/task_card.dart' as tc;
import '../../repositories/task_repository.dart';
import 'task_form_dialog.dart';

/// «Нове завдання» modal driven by [CreateTaskCubit].
///
/// The form only collects data; the cubit writes the chore to the repository
/// and the modal closes with the created task on [TaskCreateSuccess].
class CreateTaskFlow extends StatelessWidget {
  const CreateTaskFlow({super.key, required this.repository});

  final TaskRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CreateTaskCubit>(
      create: (_) => CreateTaskCubit(repository: repository),
      child: BlocConsumer<CreateTaskCubit, CreateTaskState>(
        listener: (BuildContext context, CreateTaskState state) {
          if (state is TaskCreateSuccess) {
            Navigator.of(context).pop(state.task);
          }
        },
        builder: (BuildContext context, CreateTaskState state) {
          return TaskFormDialog(
            title: 'Нове завдання',
            busy: state is TaskCreating,
            errorText: state is TaskCreateError ? state.message : null,
            onSubmit: (tc.TaskData draft) =>
                context.read<CreateTaskCubit>().create(draft),
          );
        },
      ),
    );
  }
}
