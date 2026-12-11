// ignore_for_file: prefer_initializing_formals

import 'dart:async';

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

  /// «На сьогодні» (4.1.15): unfinished chores whose deadline falls on the
  /// current date, earliest first. Uses the same clock as the automatic
  /// «Прострочено» status.
  List<String> get todayTitles {
    final DateTime now = TasksCubit.clock();
    final List<(DateTime, String)> today =
        <(DateTime, String)>[
          for (final TaskData t in tasks)
            if (t.status != TaskStatus.done)
              if (_parseDate(t.dueDateText) case final DateTime due
                  when due.year == now.year &&
                      due.month == now.month &&
                      due.day == now.day)
                (due, t.title),
        ]..sort(
          ((DateTime, String) a, (DateTime, String) b) => a.$1.compareTo(b.$1),
        );
    return <String>[for (final (DateTime, String) item in today) item.$2];
  }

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

  StreamSubscription<List<TaskData>>? _subscription;

  /// Ids whose automatic «Прострочено» update is already being saved.
  final Set<String> _overdueInFlight = <String>{};

  /// Clock used for the automatic «Прострочено» status. Tests pin it to the
  /// Figma demo date so the sample counters stay stable.
  static DateTime Function() clock = DateTime.now;

  /// Per-instance clock override (tests).
  DateTime Function() now = () => clock();

  /// Requirement 4.1.9: a chore whose deadline has passed while it is still
  /// «Нове» or «У процесі» becomes «Прострочено». The changed chores are
  /// returned for display immediately and saved through the repository, so
  /// every household member (and Firestore) sees the same status.
  List<TaskData> _markOverdue(List<TaskData> tasks) {
    final DateTime current = now();
    final List<TaskData> result = <TaskData>[];
    for (final TaskData task in tasks) {
      final DateTime? due = DateTime.tryParse(
        task.dueDateText.replaceFirst(' ', 'T'),
      );
      final bool active =
          task.status == TaskStatus.todo ||
          task.status == TaskStatus.inProgress;
      if (due != null && active && due.isBefore(current)) {
        final TaskData overdue = task.copyWith(status: TaskStatus.overdue);
        result.add(overdue);
        if (task.id.isNotEmpty && _overdueInFlight.add(task.id)) {
          _repository
              .updateTask(overdue)
              .catchError((Object _) => overdue)
              .whenComplete(() => _overdueInFlight.remove(task.id));
        }
      } else {
        result.add(task);
      }
    }
    return result;
  }

  /// Shared with the create/update state managers so they write through the
  /// same repository (and therefore the same Firestore stream).
  TaskRepository get repository => _repository;

  /// True once [load] subscribed to the task list.
  bool get isLoaded => _subscription != null;

  /// Restores the saved filters and subscribes to the live task list from
  /// [TaskRepository.watchTasks] (Firestore snapshots or the local cache).
  /// Completes after the first list arrives.
  Future<void> load() async {
    emit(state.copyWith(loading: true, clearError: true));

    final String? savedFilter = await _preferences.getTaskFilter();
    final String? savedSort = await _preferences.getTaskSort();
    final String? savedView = await _preferences.getTaskView();
    if (isClosed) return;
    emit(
      state.copyWith(
        filter: _filterFromName(savedFilter),
        sort: _sortFromName(savedSort),
        viewMode: _viewFromName(savedView),
      ),
    );

    // Not awaited: cancelling an async* stream waits for its pending await,
    // which must not block a fresh subscription (or a test tear-down).
    unawaited(_subscription?.cancel());
    final Completer<void> firstList = Completer<void>();
    void done() {
      if (!firstList.isCompleted) firstList.complete();
    }

    _subscription = _repository.watchTasks().listen(
      (List<TaskData> tasks) {
        if (isClosed) return;
        emit(
          state.copyWith(
            tasks: _markOverdue(tasks),
            loading: false,
            clearError: true,
          ),
        );
        done();
      },
      onError: (Object _) {
        if (isClosed) return;
        emit(
          state.copyWith(
            loading: false,
            error: 'Не вдалося завантажити завдання.',
          ),
        );
        done();
      },
      onDone: done,
    );
    await firstList.future;
  }

  /// Puts a task returned by a create/update state manager into the list
  /// right away, before the next stream event arrives.
  void applySaved(TaskData saved) {
    final TaskData task = _markOverdue(<TaskData>[saved]).first;
    final bool exists = state.tasks.any((TaskData item) => item.id == task.id);
    emit(
      state.copyWith(
        tasks: exists
            ? state.tasks
                  .map((TaskData item) => item.id == task.id ? task : item)
                  .toList()
            : <TaskData>[task, ...state.tasks],
      ),
    );
  }

  @override
  Future<void> close() {
    unawaited(_subscription?.cancel());
    _subscription = null;
    return super.close();
  }

  void setQuery(String value) {
    emit(state.copyWith(query: value));
  }

  void setFilter(TaskFilter value) {
    emit(state.copyWith(filter: value));
    _preferences.setTaskFilter(value.name);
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
