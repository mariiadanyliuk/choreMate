import 'package:flutter_test/flutter_test.dart';

import 'package:chores_organizer/bloc/task_editor_cubits.dart';
import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/repositories/preferences_repository.dart';
import 'package:chores_organizer/repositories/task_repository.dart';

void main() {
  late TaskRepository repository;

  setUp(() {
    repository = TaskRepository(preferences: PreferencesRepository());
  });

  test(
    'CreateTaskCubit emits creating → success and stores the task',
    () async {
      final CreateTaskCubit cubit = CreateTaskCubit(repository: repository);
      final List<CreateTaskState> states = <CreateTaskState>[];
      final sub = cubit.stream.listen(states.add);

      final TaskData draft = TaskRepository.demoTasks().first.copyWith(
        id: '',
        title: 'Полити квіти',
      );
      await cubit.create(draft);
      await Future<void>.delayed(Duration.zero);

      expect(states.first, isA<TaskCreating>());
      expect(states.last, isA<TaskCreateSuccess>());
      final TaskData created = (states.last as TaskCreateSuccess).task;
      expect(created.id, isNotEmpty);
      final List<TaskData> stored = await repository.fetchTasks();
      expect(stored.map((TaskData t) => t.title), contains('Полити квіти'));

      await sub.cancel();
      await cubit.close();
    },
  );

  test('CreateTaskCubit rejects an empty title', () async {
    final CreateTaskCubit cubit = CreateTaskCubit(repository: repository);
    await cubit.create(
      TaskRepository.demoTasks().first.copyWith(id: '', title: '  '),
    );
    expect(cubit.state, isA<TaskCreateError>());
    await cubit.close();
  });

  test('UpdateTaskCubit emits updating → success with the new data', () async {
    await repository.fetchTasks();
    final UpdateTaskCubit cubit = UpdateTaskCubit(repository: repository);
    final List<UpdateTaskState> states = <UpdateTaskState>[];
    final sub = cubit.stream.listen(states.add);

    final TaskData task = TaskRepository.demoTasks().first.copyWith(
      status: TaskStatus.done,
    );
    await cubit.update(task);
    await Future<void>.delayed(Duration.zero);

    expect(states.first, isA<TaskUpdating>());
    expect(states.last, isA<TaskUpdateSuccess>());
    final List<TaskData> stored = await repository.fetchTasks();
    expect(
      stored.firstWhere((TaskData t) => t.id == task.id).status,
      TaskStatus.done,
    );

    await sub.cancel();
    await cubit.close();
  });
}
