import 'package:flutter_test/flutter_test.dart';

import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/repositories/preferences_repository.dart';
import 'package:chores_organizer/repositories/task_repository.dart';

void main() {
  test('an empty stored list restores the sample chores', () async {
    final PreferencesRepository preferences = PreferencesRepository();
    await preferences.saveTasksCache(<Map<String, dynamic>>[]);

    final TaskRepository repository = TaskRepository(preferences: preferences);
    final List<TaskData> tasks = await repository.fetchTasks();

    expect(tasks.length, TaskRepository.demoTasks().length);
    expect(tasks.map((TaskData task) => task.id), contains('demo-1'));
  });

  test('editing before the first load keeps the other sample chores', () async {
    final PreferencesRepository preferences = PreferencesRepository();
    await preferences.saveTasksCache(<Map<String, dynamic>>[]);

    final TaskRepository repository = TaskRepository(preferences: preferences);
    final TaskData kitchen = TaskRepository.demoTasks().first;
    await repository.updateTask(kitchen.copyWith(title: 'Прибрати на кухні 2'));

    final List<Map<String, dynamic>>? cached = await preferences
        .getTasksCache();
    expect(cached, isNotNull);
    expect(cached!.length, TaskRepository.demoTasks().length);
    expect(
      cached.any(
        (Map<String, dynamic> item) => item['title'] == 'Прибрати на кухні 2',
      ),
      isTrue,
    );
    expect(
      cached.any((Map<String, dynamic> item) => item['id'] == 'demo-2'),
      isTrue,
    );
  });

  test('a deleted hardcoded chore comes back on the next launch', () async {
    final PreferencesRepository preferences = PreferencesRepository();
    await preferences.saveTasksCache(<Map<String, dynamic>>[]);

    final TaskRepository first = TaskRepository(preferences: preferences);
    await first.fetchTasks();
    await first.deleteTask('demo-1');
    expect(
      (await preferences.getTasksCache())!.any(
        (Map<String, dynamic> item) => item['id'] == 'demo-1',
      ),
      isFalse,
    );

    // A fresh repository (new app launch) restores the hardcoded list again.
    final TaskRepository second = TaskRepository(preferences: preferences);
    final List<TaskData> tasks = await second.fetchTasks();
    expect(tasks.map((TaskData task) => task.id), contains('demo-1'));
    expect(tasks.length, TaskRepository.demoTasks().length);
  });

  test(
    'user-created chores stay persisted alongside the hardcoded ones',
    () async {
      final PreferencesRepository preferences = PreferencesRepository();
      await preferences.saveTasksCache(<Map<String, dynamic>>[]);

      final TaskRepository first = TaskRepository(preferences: preferences);
      await first.fetchTasks();
      await first.createTask(
        TaskRepository.demoTasks().first.copyWith(
          id: '',
          title: 'Моє завдання',
        ),
      );

      final TaskRepository second = TaskRepository(preferences: preferences);
      final List<TaskData> tasks = await second.fetchTasks();
      expect(
        tasks.map((TaskData task) => task.title),
        contains('Моє завдання'),
      );
      expect(tasks.length, greaterThan(TaskRepository.demoTasks().length));
    },
  );
}
