// ignore_for_file: prefer_initializing_formals

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../core/widgets/task_card.dart';
import '../repositories/preferences_repository.dart';
import '../repositories/task_repository.dart';

/// Dashboard state: the full task list plus the active filter, search query,
/// sorting and view mode.
class TasksState extends Equatable {
  const TasksState({
    this.tasks = const <TaskData>[],
    this.filter = TaskFilter.all,
    this.sort = TaskSort.defaultOrder,
    this.viewMode = TaskViewMode.list,
    this.query = '',
    this.loading = false,
    this.error,
  });

  final List<TaskData> tasks;
  final TaskFilter filter;
  final TaskSort sort;
  final TaskViewMode viewMode;
  final String query;
  final bool loading;
  final String? error;

  List<TaskData> get visibleTasks {
    final String search = query.trim().toLowerCase();
    final List<TaskData> filtered = tasks.where((TaskData task) {
      final bool matchesQuery =
          search.isEmpty || task.title.toLowerCase().contains(search);
      final bool matchesFilter = switch (filter) {
        TaskFilter.all => true,
        TaskFilter.todo => task.status == TaskStatus.todo,
        TaskFilter.inProgress => task.status == TaskStatus.inProgress,
        TaskFilter.done => task.status == TaskStatus.done,
      };
      return matchesQuery && matchesFilter;
    }).toList();

    switch (sort) {
      case TaskSort.defaultOrder:
        break;
      case TaskSort.dueDate:
        filtered.sort(_byDueDate);
        break;
      case TaskSort.priority:
        filtered.sort(
          (TaskData a, TaskData b) =>
              a.priority.index.compareTo(b.priority.index),
        );
        break;
      case TaskSort.title:
        filtered.sort(
          (TaskData a, TaskData b) =>
              a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
    }
    return filtered;
  }

  static int _byDueDate(TaskData a, TaskData b) {
    final DateTime? left = _parseDate(a.dueDateText);
    final DateTime? right = _parseDate(b.dueDateText);
    if (left == null && right == null) return 0;
    if (left == null) return 1;
    if (right == null) return -1;
    return left.compareTo(right);
  }

  static DateTime? _parseDate(String value) =>
      DateTime.tryParse(value.replaceFirst(' ', 'T'));

  int get overdueCount =>
      tasks.where((TaskData t) => t.status == TaskStatus.overdue).length;

  int get inProgressCount =>
      tasks.where((TaskData t) => t.status == TaskStatus.inProgress).length;

  int get doneCount =>
      tasks.where((TaskData t) => t.status == TaskStatus.done).length;

  List<String> get todayTitles => tasks
      .where((TaskData t) => t.dueToday)
      .map((TaskData t) => t.title)
      .toList();

  TasksState copyWith({
    List<TaskData>? tasks,
    TaskFilter? filter,
    TaskSort? sort,
    TaskViewMode? viewMode,
    String? query,
    bool? loading,
    String? error,
    bool clearError = false,
  }) {
    return TasksState(
      tasks: tasks ?? this.tasks,
      filter: filter ?? this.filter,
      sort: sort ?? this.sort,
      viewMode: viewMode ?? this.viewMode,
      query: query ?? this.query,
      loading: loading ?? this.loading,
      error: clearError ? null : (error ?? this.error),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    tasks,
    filter,
    sort,
    viewMode,
    query,
    loading,
    error,
  ];
}

/// BLoC/Cubit for the dashboard task list and its CRUD operations.
class TasksCubit extends Cubit<TasksState> {
  TasksCubit({
    required TaskRepository repository,
    required PreferencesRepository preferences,
  }) : _repository = repository,
       _preferences = preferences,
       super(
         TasksState(
           tasks: TaskRepository.demoTasks(),
           filter: _filterFromName(null),
           sort: _sortFromName(null),
           viewMode: _viewFromName(null),
         ),
       );

  final TaskRepository _repository;
  final PreferencesRepository _preferences;

  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));

    final String? savedFilter = await _preferences.getTaskFilter();
    final String? savedSort = await _preferences.getTaskSort();
    final String? savedView = await _preferences.getTaskView();

    try {
      final List<TaskData> tasks = await _repository.fetchTasks();
      emit(
        state.copyWith(
          tasks: tasks,
          loading: true,
          filter: _filterFromName(savedFilter),
          sort: _sortFromName(savedSort),
          viewMode: _viewFromName(savedView),
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          loading: false,
          error: 'Не вдалося завантажити завдання.',
        ),
      );
      return;
    }

    emit(state.copyWith(loading: false));
  }

  void setQuery(String value) {
    emit(state.copyWith(query: value));
  }

  void setFilter(TaskFilter value) {
    emit(state.copyWith(filter: value));
    _preferences.setTaskFilter(value.name);
  }

  void setSort(TaskSort value) {
    emit(state.copyWith(sort: value));
    _preferences.setTaskSort(value.name);
  }

  void setViewMode(TaskViewMode value) {
    emit(state.copyWith(viewMode: value));
    _preferences.setTaskView(value.name);
  }

  Future<void> addTask(TaskData draft) async {
    try {
      final TaskData created = await _repository.createTask(draft);
      emit(state.copyWith(tasks: <TaskData>[created, ...state.tasks]));
    } catch (_) {
      emit(state.copyWith(error: 'Не вдалося створити завдання.'));
    }
  }

  Future<void> updateTask(TaskData task) async {
    try {
      final TaskData updated = await _repository.updateTask(task);
      emit(
        state.copyWith(
          tasks: state.tasks
              .map((TaskData item) => item.id == updated.id ? updated : item)
              .toList(),
        ),
      );
    } catch (_) {
      emit(state.copyWith(error: 'Не вдалося оновити завдання.'));
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _repository.deleteTask(id);
      emit(
        state.copyWith(
          tasks: state.tasks.where((TaskData item) => item.id != id).toList(),
        ),
      );
    } catch (_) {
      emit(state.copyWith(error: 'Не вдалося видалити завдання.'));
    }
  }

  void clearError() => emit(state.copyWith(clearError: true));

  static TaskFilter _filterFromName(String? name) {
    return TaskFilter.values.firstWhere(
      (TaskFilter value) => value.name == name,
      orElse: () => TaskFilter.all,
    );
  }

  static TaskSort _sortFromName(String? name) {
    return TaskSort.values.firstWhere(
      (TaskSort value) => value.name == name,
      orElse: () => TaskSort.defaultOrder,
    );
  }

  static TaskViewMode _viewFromName(String? name) {
    return TaskViewMode.values.firstWhere(
      (TaskViewMode value) => value.name == name,
      orElse: () => TaskViewMode.list,
    );
  }
}
