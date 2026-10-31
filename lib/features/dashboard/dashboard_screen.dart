import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_sidebar.dart';
import '../../core/widgets/app_stat_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/task_board.dart';
import '../../core/widgets/task_card.dart' as tc;
import '../../core/widgets/task_toolbar.dart';
import '../../core/widgets/today_tasks_banner.dart';
import '../household/household_screen.dart';
import '../profile/profile_screen.dart';
import '../tasks/delete_task_dialog.dart';
import '../tasks/task_details_dialog.dart';
import '../tasks/task_form_dialog.dart';

// Category tokens 
const tc.TaskCategory _kitchen = tc.TaskCategory(
  emoji: '🍳',
  name: 'Кухня',
  color: AppColors.coral,
);
const tc.TaskCategory _shopping = tc.TaskCategory(
  emoji: '🛒',
  name: 'Покупки',
  color: AppColors.categoryRust,
);
const tc.TaskCategory _livingRoom = tc.TaskCategory(
  emoji: '🛋️',
  name: 'Вітальня',
  color: AppColors.categoryGold,
);
const tc.TaskCategory _bathroom = tc.TaskCategory(
  emoji: '🛁',
  name: 'Ванна кімната',
  color: AppColors.primary,
);
const tc.TaskCategory _yard = tc.TaskCategory(
  emoji: '🌿',
  name: 'Двір',
  color: AppColors.olive,
);
const tc.TaskCategory _bedroom = tc.TaskCategory(
  emoji: '🛏️',
  name: 'Спальня',
  color: AppColors.categoryMauve,
);

/// The dashboard app screen (list and kanban views from the Figma design).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, this.householdName = 'household name'});

  /// Shown under the logo in the sidebar and updated after household onboarding creates or joins a space.
  final String householdName;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();

  tc.TaskViewMode _viewMode = tc.TaskViewMode.list;
  tc.TaskFilter _filter = tc.TaskFilter.all;
  String _query = '';

  /// One canonical task list in the Figma order. The kanban columns and the stat cards are derived from these statuses.
  final List<tc.TaskData> _tasks = [
    tc.TaskData(
      title: 'Прибрати на кухні',
      category: _kitchen,
      dueDateText: '2026-09-25 18:00',
      priority: tc.TaskPriority.high,
      status: tc.TaskStatus.todo,
      assigneeInitials: 'МД',
      description: 'Помити посуд, протерти поверхні, почистити плиту',
      dueToday: true,
    ),
    tc.TaskData(
      title: 'Купити продукти',
      category: _shopping,
      dueDateText: '2026-09-25 19:30',
      priority: tc.TaskPriority.high,
      status: tc.TaskStatus.overdue,
      assigneeInitials: 'ПД',
      dueToday: true,
    ),
    tc.TaskData(
      title: 'Пропилосос у вітальні',
      category: _livingRoom,
      dueDateText: '2026-09-26 12:00',
      priority: tc.TaskPriority.medium,
      status: tc.TaskStatus.done,
      assigneeInitials: 'ОД',
    ),
    tc.TaskData(
      title: 'Замінити лампочку у ванній',
      category: _bathroom,
      dueDateText: '2026-09-23 17:00',
      priority: tc.TaskPriority.medium,
      status: tc.TaskStatus.todo,
      assigneeInitials: 'ПД',
    ),
    tc.TaskData(
      title: 'Скосити газон',
      category: _yard,
      dueDateText: '2026-09-28 10:00',
      priority: tc.TaskPriority.low,
      status: tc.TaskStatus.done,
      assigneeInitials: 'ПД',
    ),
    tc.TaskData(
      title: 'Випрати постільну білизну',
      category: _bedroom,
      dueDateText: '2026-09-27 10:00',
      priority: tc.TaskPriority.medium,
      status: tc.TaskStatus.inProgress,
      assigneeInitials: 'МД',
    ),
    tc.TaskData(
      title: 'Купити миючий засіб',
      category: _shopping,
      dueDateText: '2026-09-25 14:00',
      priority: tc.TaskPriority.low,
      status: tc.TaskStatus.done,
      assigneeInitials: 'ОД',
    ),
    tc.TaskData(
      title: 'Протерти дзеркала у ванній',
      category: _bathroom,
      dueDateText: '2026-09-29 16:00',
      priority: tc.TaskPriority.low,
      status: tc.TaskStatus.overdue,
      assigneeInitials: 'МД',
    ),
    tc.TaskData(
      title: 'Розібрати холодильник',
      category: _kitchen,
      dueDateText: '2026-09-22 18:00',
      priority: tc.TaskPriority.high,
      status: tc.TaskStatus.overdue,
      assigneeInitials: 'МД',
    ),
    tc.TaskData(
      title: 'Купити новий килим у вітальню',
      category: _shopping,
      dueDateText: '2026-10-05 15:00',
      priority: tc.TaskPriority.low,
      status: tc.TaskStatus.overdue,
      assigneeInitials: 'МД',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _overdueCount =>
      _tasks.where((t) => t.status == tc.TaskStatus.overdue).length;

  int get _inProgressCount =>
      _tasks.where((t) => t.status == tc.TaskStatus.inProgress).length;

  int get _doneCount =>
      _tasks.where((t) => t.status == tc.TaskStatus.done).length;

  List<String> get _todayTitles =>
      _tasks.where((t) => t.dueToday).map((t) => t.title).toList();

  List<tc.TaskData> get _visibleTasks {
    final String query = _query.trim().toLowerCase();
    return _tasks.where((task) {
      final bool matchesQuery =
          query.isEmpty || task.title.toLowerCase().contains(query);
      final bool matchesFilter = switch (_filter) {
        tc.TaskFilter.all => true,
        tc.TaskFilter.todo => task.status == tc.TaskStatus.todo,
        tc.TaskFilter.inProgress => task.status == tc.TaskStatus.inProgress,
        tc.TaskFilter.done => task.status == tc.TaskStatus.done,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  List<SidebarDestination> get _destinations =>
      appSidebarDestinations(overdueCount: _overdueCount);

  void _closeDrawerAndRun(VoidCallback action) {
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.of(context).pop();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) action();
      });
    } else {
      action();
    }
  }

  void _openProfile() {
    _closeDrawerAndRun(() {
      Navigator.of(context).pushReplacement(
        AppPageRoute(
          builder: (_) => ProfileScreen(householdName: widget.householdName),
        ),
      );
    });
  }

  void _onDestinationSelected(int index) {
    if (index == AppDestination.profile) {
      _openProfile();
    } else if (index == AppDestination.household) {
      _closeDrawerAndRun(() {
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) =>
                HouseholdScreen(householdName: widget.householdName),
          ),
        );
      });
    }
  }

  Future<void> _onAddTask() async {
    final tc.TaskData? created = await showAppModal<tc.TaskData>(
      context,
      child: TaskFormDialog(title: 'Нове завдання'),
    );
    if (created == null || !mounted) return;
    setState(() => _tasks.insert(0, created));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Завдання створено'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openTask(tc.TaskData task) async {
    tc.TaskData current = task;
    await showAppModal<void>(
      context,
      child: TaskDetailsDialog(
        task: task,
        onEdit: () => _editTask(current),
        onDelete: () => _deleteTask(current),
        onStatusChanged: (status) {
          final int index = _tasks.indexWhere(
            (t) =>
                t.title == current.title &&
                t.dueDateText == current.dueDateText &&
                t.category == current.category,
          );
          if (index < 0) return;
          final tc.TaskData updated = tc.TaskData(
            title: current.title,
            category: current.category,
            dueDateText: current.dueDateText,
            priority: current.priority,
            status: status,
            assigneeInitials: current.assigneeInitials,
            description: current.description,
            author: current.author,
            createdAt: current.createdAt,
            reminder: current.reminder,
            dueToday: current.dueToday,
          );
          setState(() => _tasks[index] = updated);
          current = updated;
        },
      ),
    );
  }

  Future<void> _editTask(tc.TaskData task) async {
    final tc.TaskData? updated = await showAppModal<tc.TaskData>(
      context,
      child: TaskFormDialog(initialTask: task, title: 'Редагування завдання'),
    );
    if (updated == null || !mounted) return;
    final int index = _tasks.indexOf(task);
    if (index < 0) return;
    setState(() => _tasks[index] = updated);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Завдання оновлено'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _deleteTask(tc.TaskData task) async {
    final bool? confirmed = await showAppModal<bool>(
      context,
      child: DeleteTaskDialog(task: task),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _tasks.remove(task));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text('Завдання видалено'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= 1000;
        final Widget sidebar = AppSidebar(
          destinations: _destinations,
          selectedIndex: 0,
          householdName: widget.householdName,
          onDestinationSelected: _onDestinationSelected,
          onUserTap: _openProfile,
          brandHeaderHeight: 60.8,
        );

        return Scaffold(
          key: _scaffoldKey,
          backgroundColor: AppColors.background,
          drawer: isWide
              ? null
              : Drawer(
                  width: 260,
                  backgroundColor: Colors.white,
                  shape: const RoundedRectangleBorder(),
                  child: sidebar,
                ),
          body: SafeArea(
            top: true,
            bottom: false,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (isWide) sidebar,
                Expanded(
                  child: Column(
                    children: [
                      AppTopBar(
                        searchController: _searchController,
                        onSearchChanged: (value) =>
                            setState(() => _query = value),
                        onAvatarTap: _openProfile,
                        leading: isWide
                            ? null
                            : IconButton(
                                onPressed: () =>
                                    _scaffoldKey.currentState?.openDrawer(),
                                icon: const Icon(Icons.menu_rounded),
                                color: AppColors.label,
                                tooltip: 'Меню',
                              ),
                      ),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _StatGrid(
                                total: _tasks.length,
                                inProgress: _inProgressCount,
                                done: _doneCount,
                                overdue: _overdueCount,
                              ),
                              if (_todayTitles.isNotEmpty) ...[
                                const SizedBox(height: 24),
                                TodayTasksBanner(
                                  tasks: _todayTitles,
                                  onTaskTap: (title) {
                                    tc.TaskData? task;
                                    for (final tc.TaskData candidate
                                        in _tasks) {
                                      if (candidate.title == title) {
                                        task = candidate;
                                        break;
                                      }
                                    }
                                    if (task != null) _openTask(task);
                                  },
                                ),
                              ],
                              const SizedBox(height: 24),
                              TaskToolbar(
                                filter: _filter,
                                onFilterChanged: (value) =>
                                    setState(() => _filter = value),
                                viewMode: _viewMode,
                                onViewModeChanged: (value) =>
                                    setState(() => _viewMode = value),
                                onAddTask: _onAddTask,
                              ),
                              const SizedBox(height: 24),
                              if (_viewMode == tc.TaskViewMode.list)
                                _TaskList(
                                  tasks: _visibleTasks,
                                  onTaskTap: _openTask,
                                )
                              else
                                _KanbanView(
                                  tasks: _visibleTasks,
                                  onTaskTap: _openTask,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Four-up stat cards from the Figma top of the dashboard
class _StatGrid extends StatelessWidget {
  const _StatGrid({
    required this.total,
    required this.inProgress,
    required this.done,
    required this.overdue,
  });

  final int total;
  final int inProgress;
  final int done;
  final int overdue;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final int columns = width >= 1000 ? 4 : (width >= 620 ? 2 : 1);
        const double gap = 16;
        final double cardWidth = (width - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(
              width: cardWidth,
              child: AppStatCard(
                value: '$total',
                label: 'Всього',
                accent: AppColors.primary,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: AppStatCard(
                value: '$inProgress',
                label: 'Процес',
                accent: AppColors.categoryRust,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: AppStatCard(
                value: '$done',
                label: 'Виконано',
                accent: AppColors.olive,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: AppStatCard(
                value: '$overdue',
                label: 'Прострочено',
                accent: AppColors.primarySoftened,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Vertical list of task cards with the 8px Figma gap.
class _TaskList extends StatelessWidget {
  const _TaskList({required this.tasks, this.onTaskTap});

  final List<tc.TaskData> tasks;
  final void Function(tc.TaskData task)? onTaskTap;

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const _EmptyTasks();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < tasks.length; i++)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
            child: tc.TaskCard(
              task: tasks[i],
              onTap: onTaskTap == null ? null : () => onTaskTap!(tasks[i]),
            ),
          ),
      ],
    );
  }
}

/// Kanban view grouped by the four Figma statuses.
class _KanbanView extends StatelessWidget {
  const _KanbanView({required this.tasks, this.onTaskTap});

  final List<tc.TaskData> tasks;
  final void Function(tc.TaskData task)? onTaskTap;

  @override
  Widget build(BuildContext context) {
    List<tc.TaskData> byStatus(tc.TaskStatus status) =>
        tasks.where((task) => task.status == status).toList();

    return TaskBoard(
      onTaskTap: onTaskTap,
      columns: [
        TaskBoardColumn(
          title: 'Нові',
          accent: AppColors.primary,
          tasks: byStatus(tc.TaskStatus.todo),
        ),
        TaskBoardColumn(
          title: 'У процесі',
          accent: AppColors.categoryRust,
          tasks: byStatus(tc.TaskStatus.inProgress),
        ),
        TaskBoardColumn(
          title: 'Прострочені',
          accent: AppColors.primarySoftened,
          tasks: byStatus(tc.TaskStatus.overdue),
        ),
        TaskBoardColumn(
          title: 'Виконані',
          accent: AppColors.olive,
          tasks: byStatus(tc.TaskStatus.done),
        ),
      ],
    );
  }
}

class _EmptyTasks extends StatelessWidget {
  const _EmptyTasks();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.borderSoft, width: 1),
      ),
      child: Text(
        'Завдань не знайдено',
        style: TextStyle(fontSize: 14, color: AppColors.faint),
      ),
    );
  }
}