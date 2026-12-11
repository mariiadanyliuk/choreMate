// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/constants/app_colors.dart';
import '../core/widgets/task_card.dart';
import '../models/task_firestore.dart';
import 'auth_repository.dart';
import 'household_repository.dart';
import 'preferences_repository.dart';
import '../core/config/app_config.dart';

/// Repository for the main data object of the app — chores.
///
/// Cloud Firestore (`households/{householdId}/tasks`) is the source of truth
/// for a signed-in user. The latest list is also cached on the device through
/// [PreferencesRepository], which is what the app falls back to when Firebase
/// is unavailable (widget tests, offline first launch).
class TaskRepository {
  TaskRepository({
    AuthRepository? authRepository,
    PreferencesRepository? preferences,
    HouseholdRepository? households,
  }) : _authRepository = authRepository ?? AuthRepository(),
       _preferences = preferences ?? PreferencesRepository(),
       _households = households;

  /// Writes resolve once the server acknowledges them. Offline the SDK keeps
  /// them queued locally, so the UI must not wait forever.
  static const Duration _writeTimeout = Duration(seconds: 8);

  final AuthRepository _authRepository;
  final PreferencesRepository _preferences;
  HouseholdRepository? _households;

  HouseholdRepository get _householdRepository => _households ??=
      FirestoreHouseholdRepository(authRepository: _authRepository);

  List<TaskData> _cache = <TaskData>[];
  bool _cacheLoaded = false;
  Future<List<TaskData>>? _pendingLoad;

  /// Local-mode change feed used by [watchTasks] when Firestore is unavailable.
  final StreamController<List<TaskData>> _changes =
      StreamController<List<TaskData>>.broadcast();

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

  bool get _firebaseReady {
    try {
      return Firebase.apps.isNotEmpty && _authRepository.currentUser != null;
    } catch (_) {
      return false;
    }
  }

  Future<CollectionReference<Map<String, dynamic>>?> _collection() async {
    if (!_firebaseReady) return null;
    try {
      final String? householdId = await _householdRepository
          .currentHouseholdId();
      if (householdId == null) return null;
      return FirebaseFirestore.instance
          .collection('households')
          .doc(householdId)
          .collection('tasks');
    } catch (_) {
      return null;
    }
  }

  /// Live task list.
  ///
  /// Signed in: Firestore snapshots, so a change made in another tab or on
  /// another device shows up immediately. The first time the household has no
  /// chores, the locally cached list (plus the sample chores) is uploaded.
  /// Otherwise: the local cache, re-emitted after every create/update/delete.
  Stream<List<TaskData>> watchTasks() async* {
    final CollectionReference<Map<String, dynamic>>? collection =
        await _collection();
    if (collection != null) {
      bool seeded = false;
      try {
        await for (final QuerySnapshot<Map<String, dynamic>> snapshot
            in collection.snapshots()) {
          if (snapshot.docs.isEmpty) {
            // An empty answer from the offline cache says nothing about the
            // server, so wait for the real one before seeding.
            if (snapshot.metadata.isFromCache) continue;
            if (!seeded) {
              seeded = true;
              appLog('Firestore: empty household, uploading local tasks');
              await _seed(collection);
              continue;
            }
          }
          _cache = _ordered(
            snapshot.docs
                .map(
                  (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                      taskFromMap(doc.id, doc.data()),
                )
                .toList(),
          );
          _cacheLoaded = true;
          await _saveCache();
          appLog(
            'Firestore: ${_cache.length} tasks '
            '(fromCache=${snapshot.metadata.isFromCache})',
          );
          yield List<TaskData>.unmodifiable(_cache);
        }
        return;
      } catch (error) {
        // Permission denied / unavailable — continue with the local cache.
        appLog('Firestore stream failed, using local cache: $error');
      }
    }
    appLog('Tasks: local mode (Firebase unavailable or signed out)');
    yield await fetchTasks();
    yield* _changes.stream;
  }

  /// Firestore returns documents by id. Restore the dashboard order: newest
  /// user chores first, then the sample chores in their Figma order.
  static List<TaskData> _ordered(List<TaskData> tasks) {
    int rank(TaskData task) {
      final int? n = int.tryParse(task.id.split('-').last);
      if (task.id.startsWith('demo-')) return n ?? 0;
      return -(n ?? 0);
    }

    bool isDemo(TaskData task) => task.id.startsWith('demo-');
    return List<TaskData>.of(tasks)..sort((TaskData a, TaskData b) {
      if (isDemo(a) != isDemo(b)) return isDemo(a) ? 1 : -1;
      return rank(a).compareTo(rank(b));
    });
  }

  /// Uploads the local list (or the sample chores) into an empty household.
  Future<void> _seed(CollectionReference<Map<String, dynamic>> collection) {
    return _guardRemote(() async {
      final List<TaskData> initial = await _localTasks();
      final WriteBatch batch = FirebaseFirestore.instance.batch();
      final String? uid = _authRepository.currentUser?.uid;
      for (final TaskData task in initial) {
        batch.set(collection.doc(task.id), task.toFirestore(authorUid: uid));
      }
      await batch.commit();
    });
  }

  /// Loads the task list once per repository instance. Concurrent callers share
  /// the same request so a screen mount and an early edit cannot race.
  Future<List<TaskData>> fetchTasks() {
    return _pendingLoad ??= _loadTasks().whenComplete(() {
      _pendingLoad = null;
    });
  }

  Future<List<TaskData>> _loadTasks() async {
    final CollectionReference<Map<String, dynamic>>? collection =
        await _collection();
    if (collection != null) {
      try {
        final QuerySnapshot<Map<String, dynamic>> snapshot = await collection
            .get()
            .timeout(_writeTimeout);
        if (snapshot.docs.isNotEmpty) {
          _cache = _ordered(
            snapshot.docs
                .map(
                  (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                      taskFromMap(doc.id, doc.data()),
                )
                .toList(),
          );
          await _saveCache();
          _cacheLoaded = true;
          return List<TaskData>.unmodifiable(_cache);
        }
      } catch (_) {
        // Offline or Firestore not configured — use the local cache below.
      }
    }

    _cache = await _localTasks();
    await _saveCache();
    _cacheLoaded = true;
    return List<TaskData>.unmodifiable(_cache);
  }

  /// Local cache with the hardcoded Figma chores always present: anything the
  /// user created or edited is kept, and a deleted sample chore comes back on
  /// the next launch, like the original in-memory dashboard.
  Future<List<TaskData>> _localTasks() async {
    final List<Map<String, dynamic>>? cached = await _preferences
        .getTasksCache();
    final List<TaskData> stored = cached == null
        ? <TaskData>[]
        : cached
              .map(
                (Map<String, dynamic> item) =>
                    taskFromMap((item['id'] as String?) ?? '', item),
              )
              .toList();
    return _withDemoTasks(stored);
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
    final TaskData task = draft.copyWith(id: _newId());
    await _remoteSet(task);
    _cache = <TaskData>[task, ..._cache];
    await _commitLocal();
    return task;
  }

  Future<TaskData> updateTask(TaskData task) async {
    await _ensureLoaded();
    await _remoteSet(task);
    final int index = _cache.indexWhere((TaskData item) => item.id == task.id);
    if (index >= 0) {
      _cache[index] = task;
    } else {
      _cache = <TaskData>[task, ..._cache];
    }
    await _commitLocal();
    return task;
  }

  Future<void> deleteTask(String id) async {
    await _ensureLoaded();
    final CollectionReference<Map<String, dynamic>>? collection =
        await _collection();
    if (collection != null) {
      await _guardRemote(() => collection.doc(id).delete());
    }
    _cache = _cache.where((TaskData item) => item.id != id).toList();
    await _commitLocal();
  }

  /// Writes the chore to Firestore first; a rejected write (e.g. security
  /// rules) is rethrown so the state manager can show an error and the local
  /// list is left untouched.
  Future<void> _remoteSet(TaskData task) async {
    final CollectionReference<Map<String, dynamic>>? collection =
        await _collection();
    if (collection == null) return;
    await _guardRemote(
      () => collection
          .doc(task.id)
          .set(task.toFirestore(authorUid: _authRepository.currentUser?.uid)),
    );
  }

  Future<void> _guardRemote(Future<void> Function() write) async {
    try {
      await write().timeout(_writeTimeout);
    } on TimeoutException {
      // Offline: Firestore keeps the write queued and syncs it later.
    }
  }

  Future<void> _commitLocal() async {
    await _saveCache();
    _changes.add(List<TaskData>.unmodifiable(_cache));
  }

  Future<void> _saveCache() async {
    await _preferences.saveTasksCache(_cache.map(_toCacheMap).toList());
  }

  String _newId() {
    return 'task-${DateTime.now().microsecondsSinceEpoch}';
  }

  /// JSON-safe copy for the local cache (no Firestore types).
  Map<String, dynamic> _toCacheMap(TaskData task) {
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
}
