// ignore_for_file: prefer_initializing_formals

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../core/widgets/task_card.dart';
import '../repositories/task_repository.dart';

// ---------------------------------------------------------------------------
// Create
// ---------------------------------------------------------------------------

sealed class CreateTaskState extends Equatable {
  const CreateTaskState();

  @override
  List<Object?> get props => <Object?>[];
}

class CreateTaskInitial extends CreateTaskState {
  const CreateTaskInitial();
}

class TaskCreating extends CreateTaskState {
  const TaskCreating();
}

class TaskCreateSuccess extends CreateTaskState {
  const TaskCreateSuccess(this.task);

  final TaskData task;

  @override
  List<Object?> get props => <Object?>[task.id];
}

class TaskCreateError extends CreateTaskState {
  const TaskCreateError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// Manages creating a chore: validates, writes it through [TaskRepository]
/// (Firestore + local cache) and reports progress to the form.
class CreateTaskCubit extends Cubit<CreateTaskState> {
  CreateTaskCubit({required TaskRepository repository})
    : _repository = repository,
      super(const CreateTaskInitial());

  final TaskRepository _repository;

  Future<void> create(TaskData draft) async {
    if (state is TaskCreating) return;
    if (draft.title.trim().isEmpty) {
      emit(const TaskCreateError('Вкажіть назву завдання.'));
      return;
    }
    emit(const TaskCreating());
    try {
      final TaskData created = await _repository.createTask(draft);
      emit(TaskCreateSuccess(created));
    } catch (_) {
      emit(const TaskCreateError('Не вдалося створити завдання.'));
    }
  }
}

// ---------------------------------------------------------------------------
// Update
// ---------------------------------------------------------------------------

sealed class UpdateTaskState extends Equatable {
  const UpdateTaskState();

  @override
  List<Object?> get props => <Object?>[];
}

class UpdateTaskInitial extends UpdateTaskState {
  const UpdateTaskInitial();
}

class TaskUpdating extends UpdateTaskState {
  const TaskUpdating();
}

class TaskUpdateSuccess extends UpdateTaskState {
  const TaskUpdateSuccess(this.task);

  final TaskData task;

  @override
  List<Object?> get props => <Object?>[task.id];
}

class TaskUpdateError extends UpdateTaskState {
  const TaskUpdateError(this.message);

  final String message;

  @override
  List<Object?> get props => <Object?>[message];
}

/// Manages editing an existing chore through [TaskRepository].
class UpdateTaskCubit extends Cubit<UpdateTaskState> {
  UpdateTaskCubit({required TaskRepository repository})
    : _repository = repository,
      super(const UpdateTaskInitial());

  final TaskRepository _repository;

  Future<void> update(TaskData task) async {
    if (state is TaskUpdating) return;
    if (task.id.isEmpty) {
      emit(const TaskUpdateError('Завдання не знайдено.'));
      return;
    }
    if (task.title.trim().isEmpty) {
      emit(const TaskUpdateError('Вкажіть назву завдання.'));
      return;
    }
    emit(const TaskUpdating());
    try {
      final TaskData updated = await _repository.updateTask(task);
      emit(TaskUpdateSuccess(updated));
    } catch (_) {
      emit(const TaskUpdateError('Не вдалося зберегти зміни.'));
    }
  }
}
