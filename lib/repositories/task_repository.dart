import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/task_card.dart';
import 'auth_repository.dart';
import 'preferences_repository.dart';

/// Repository for the main data object of the app — chores.
///
/// It keeps Cloud Firestore as the remote source of truth for a signed-in
/// user, caches the latest snapshot on the device through
/// [PreferencesRepository] and falls back to an in-memory demo list when
/// Firebase is unavailable (widget tests, first offline launch).
class TaskRepository {
  TaskRepository({
    AuthRepository? authRepository,
    PreferencesRepository? preferences,
  }) : _authRepository = authRepository ?? AuthRepository(),
       _preferences = preferences ?? PreferencesRepository();

  final AuthRepository _authRepository;
  final PreferencesRepository _preferences;

  List<TaskData> _cache = <TaskData>[];
  bool _cacheLoaded = false;
  Future<List<TaskData>>? _pendingLoad;

  static const List<TaskCategory> _categories = <TaskCategory>[
    TaskCategory(emoji: '🍳', name: 'Кухня', color: AppColors.coral),
    TaskCategory(emoji: '🛒', name: 'Покупки', color: AppColors.categoryRust),
    TaskCategory(emoji: '🛋️', name: 'Вітальня', color: AppColors.categoryGold),
    TaskCategory(emoji: '🛁', name: 'Ванна кімната', color: AppColors.primary),
    TaskCategory(emoji: '🌿', name: 'Двір', color: AppColors.olive),
    TaskCategory(emoji: '🛏️', name: 'Спальня', color: AppColors.categoryMauve),
  ];

  /// Demo data used by the dashboard before the first Firestore response.
  static List<TaskData> demoTasks() {
    TaskCategory category(String name) =>
        _categories.firstWhere((TaskCategory c) => c.name == name);

    return <TaskData>[
      TaskData(
        id: 'demo-1',
        title: 'Прибрати на кухні',
        category: category('Кухня'),
        dueDateText: '2026-09-25 18:00',
        priority: TaskPriority.high,
        status: TaskStatus.todo,
        assigneeInitials: 'МД',
        description: 'Помити посуд, протерти поверхні, почистити плиту',
        dueToday: true,
      ),
      TaskData(
        id: 'demo-2',
        title: 'Купити продукти',
        category: category('Покупки'),
        dueDateText: '2026-09-25 19:30',
        priority: TaskPriority.high,
        status: TaskStatus.overdue,
        assigneeInitials: 'ПД',
        dueToday: true,
      ),
      TaskData(
        id: 'demo-3',
        title: 'Пропилосос у вітальні',
        category: category('Вітальня'),
        dueDateText: '2026-09-26 12:00',
        priority: TaskPriority.medium,
        status: TaskStatus.done,
        assigneeInitials: 'ОД',
      ),
      TaskData(
        id: 'demo-4',
        title: 'Замінити лампочку у ванній',
        category: category('Ванна кімната'),
        dueDateText: '2026-09-23 17:00',
        priority: TaskPriority.medium,
        status: TaskStatus.todo,
        assigneeInitials: 'ПД',
      ),
      TaskData(
        id: 'demo-5',
        title: 'Скосити газон',
        category: category('Двір'),
        dueDateText: '2026-09-28 10:00',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        assigneeInitials: 'ПД',
      ),
      TaskData(
        id: 'demo-6',
        title: 'Випрати постільну білизну',
        category: category('Спальня'),
        dueDateText: '2026-09-27 10:00',
        priority: TaskPriority.medium,
        status: TaskStatus.inProgress,
        assigneeInitials: 'МД',
      ),
      TaskData(
        id: 'demo-7',
        title: 'Купити миючий засіб',
        category: category('Покупки'),
        dueDateText: '2026-09-25 14:00',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        assigneeInitials: 'ОД',
      ),
      TaskData(
        id: 'demo-8',
        title: 'Протерти дзеркала у ванній',
        category: category('Ванна кімната'),
        dueDateText: '2026-09-29 16:00',
        priority: TaskPriority.low,
        status: TaskStatus.overdue,
        assigneeInitials: 'МД',
      ),
      TaskData(
        id: 'demo-9',
        title: 'Розібрати холодильник',
        category: category('Кухня'),
        dueDateText: '2026-09-22 18:00',
        priority: TaskPriority.high,
        status: TaskStatus.overdue,
        assigneeInitials: 'МД',
      ),
      TaskData(
        id: 'demo-10',
        title: 'Купити новий килим у вітальню',
        category: category('Покупки'),
        dueDateText: '2026-10-05 15:00',
        priority: TaskPriority.low,
        status: TaskStatus.overdue,
        assigneeInitials: 'МД',
      ),
    ];
  }

  CollectionReference<Map<String, dynamic>>? _collection() {
    try {
      if (Firebase.apps.isEmpty) return null;
      final String? uid = _authRepository.currentUser?.uid;
      if (uid == null || uid.isEmpty) return null;
      return FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('tasks');
    } catch (_) {
      return null;
    }
  }

  /// Loads the task list once per repository instance. Concurrent callers share
  /// the same request so a screen mount and an early edit cannot race.
  Future<List<TaskData>> fetchTasks() {
    return _pendingLoad ??= _loadTasks().whenComplete(() {
      _pendingLoad = null;
    });
  }

  Future<List<TaskData>> _loadTasks() async {
    List<TaskData> stored = <TaskData>[];

    final CollectionReference<Map<String, dynamic>>? collection = _collection();
    if (collection != null) {
      try {
        final QuerySnapshot<Map<String, dynamic>> snapshot = await collection
            .get();
        if (snapshot.docs.isNotEmpty) {
          stored = snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    _fromMap(doc.id, doc.data()),
              )
              .toList();
        }
      } catch (_) {
        // Offline or Firestore not configured — use the local cache below.
      }
    }

    if (stored.isEmpty) {
      final List<Map<String, dynamic>>? cached = await _preferences
          .getTasksCache();
      if (cached != null) {
        stored = cached
            .map(
              (Map<String, dynamic> item) =>
                  _fromMap((item['id'] as String?) ?? '', item),
            )
            .toList();
      }
    }

    // Restore the original behaviour: the hardcoded Figma tasks are the base
    // list and are always present. Anything the user created or edited is kept
    // on top, but deleting a demo task can never make it disappear for good —
    // the next load brings it back, exactly like the old in-memory dashboard.
    _cache = _withDemoTasks(stored);
    await _saveCache();
    _cacheLoaded = true;
    return List<TaskData>.unmodifiable(_cache);
  }

  /// Adds every hardcoded demo task that is missing from [tasks], keeping
  /// user-created and already-edited tasks intact.
  List<TaskData> _withDemoTasks(List<TaskData> tasks) {
    final Set<String> ids = tasks.map((TaskData task) => task.id).toSet();
    final List<TaskData> merged = List<TaskData>.from(tasks);
    for (final TaskData demo in demoTasks()) {
      if (!ids.contains(demo.id)) merged.add(demo);
    }
    return merged;
  }

  /// CRUD must never operate on the empty initial `_cache`: saving after such
  /// an edit would overwrite the stored list with a single task (or nothing)
  /// and make the rest of the chores disappear.
  Future<void> _ensureLoaded() async {
    if (_cacheLoaded) return;
    await fetchTasks();
  }

  Future<TaskData> createTask(TaskData draft) async {
    await _ensureLoaded();
    final String id = _newId();
    final TaskData task = draft.copyWith(id: id);
    _cache = <TaskData>[task, ..._cache];
    await _persist(task);
    return task;
  }

  Future<TaskData> updateTask(TaskData task) async {
    await _ensureLoaded();
    final int index = _cache.indexWhere((TaskData item) => item.id == task.id);
    if (index >= 0) {
      _cache[index] = task;
    } else {
      _cache = <TaskData>[task, ..._cache];
    }
    await _persist(task);
    return task;
  }

  Future<void> deleteTask(String id) async {
    await _ensureLoaded();
    _cache = _cache.where((TaskData item) => item.id != id).toList();
    await _saveCache();

    final CollectionReference<Map<String, dynamic>>? collection = _collection();
    if (collection == null) return;
    try {
      await collection.doc(id).delete();
    } catch (_) {
      // The local cache is already updated.
    }
  }

  Future<void> _persist(TaskData task) async {
    await _saveCache();

    final CollectionReference<Map<String, dynamic>>? collection = _collection();
    if (collection == null) return;
    try {
      await collection.doc(task.id).set(_toMap(task));
    } catch (_) {
      // The local cache is already updated.
    }
  }

  Future<void> _saveCache() async {
    await _preferences.saveTasksCache(_cache.map(_toMap).toList());
  }

  String _newId() {
    return 'task-${DateTime.now().microsecondsSinceEpoch}';
  }

  Map<String, dynamic> _toMap(TaskData task) {
    return <String, dynamic>{
      'id': task.id,
      'title': task.title,
      'categoryName': task.category.name,
      'categoryEmoji': task.category.emoji,
      'categoryColor': task.category.color.toARGB32(),
      'dueDateText': task.dueDateText,
      'priority': task.priority.name,
      'status': task.status.name,
      'assigneeInitials': task.assigneeInitials,
      'description': task.description,
      'author': task.author,
      'createdAt': task.createdAt,
      'reminder': task.reminder,
      'dueToday': task.dueToday,
    };
  }

  TaskData _fromMap(String id, Map<String, dynamic> map) {
    final TaskCategory fallback = _categories.first;
    final int colorValue =
        (map['categoryColor'] as num?)?.toInt() ?? fallback.color.toARGB32();

    return TaskData(
      id: (map['id'] as String?) ?? id,
      title: (map['title'] as String?) ?? '',
      category: TaskCategory(
        emoji: (map['categoryEmoji'] as String?) ?? fallback.emoji,
        name: (map['categoryName'] as String?) ?? fallback.name,
        color: Color(colorValue),
      ),
      dueDateText: (map['dueDateText'] as String?) ?? '',
      priority: _priorityFromName(map['priority'] as String?),
      status: _statusFromName(map['status'] as String?),
      assigneeInitials: (map['assigneeInitials'] as String?) ?? 'МД',
      description: (map['description'] as String?) ?? '',
      author: (map['author'] as String?) ?? 'Марія Данилюк',
      createdAt: (map['createdAt'] as String?) ?? '2026-09-20',
      reminder: (map['reminder'] as String?) ?? '✓ 09:00',
      dueToday: (map['dueToday'] as bool?) ?? false,
    );
  }

  TaskPriority _priorityFromName(String? name) {
    return TaskPriority.values.firstWhere(
      (TaskPriority value) => value.name == name,
      orElse: () => TaskPriority.medium,
    );
  }

  TaskStatus _statusFromName(String? name) {
    return TaskStatus.values.firstWhere(
      (TaskStatus value) => value.name == name,
      orElse: () => TaskStatus.todo,
    );
  }
}
