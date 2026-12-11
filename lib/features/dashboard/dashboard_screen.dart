import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/tasks_cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/session/current_user.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_sidebar.dart';
import '../../core/widgets/app_stat_card.dart';
import '../../core/widgets/app_top_bar.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/task_board.dart';
import '../../core/widgets/task_card.dart' as tc;
import '../../core/widgets/task_toolbar.dart';
import '../../core/widgets/today_tasks_banner.dart';
import '../../repositories/preferences_repository.dart';
import '../../repositories/task_repository.dart';
import '../categories/categories_screen.dart';
import '../history/history_screen.dart';
import '../household/household_screen.dart';
import '../profile/profile_screen.dart';
import '../tasks/delete_task_dialog.dart';
import '../tasks/task_dialog_flow.dart';
import '../tasks/create_task_flow.dart';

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

  TasksCubit? _localTasksCubit;
  bool _tasksInitialized = false;

  @override
  void initState() {
    super.initState();
    _refreshUser();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_tasksInitialized) return;
    _tasksInitialized = true;
    _resolveCubit().load();
  }

  TasksCubit _resolveCubit() {
    try {
      return context.read<TasksCubit>();
    } catch (_) {
      return _localTasksCubit ??= TasksCubit(
        repository: TaskRepository(),
        preferences: PreferencesRepository(),
      );
    }
  }

  /// Pulls the latest photo/name saved on the profile screen.
  Future<void> _refreshUser() async {
    await refreshCurrentUser();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _searchController.dispose();
    _localTasksCubit?.close();
    super.dispose();
  }

  List<SidebarDestination> _destinationsFor(int overdueCount) =>
      appSidebarDestinations(overdueCount: overdueCount);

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
    } else if (index == AppDestination.categories) {
      _closeDrawerAndRun(() {
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) =>
                CategoriesScreen(householdName: widget.householdName),
          ),
        );
      });
    } else if (index == AppDestination.history) {
      _closeDrawerAndRun(() {
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) => HistoryScreen(householdName: widget.householdName),
          ),
        );
      });
    }
  }

  Future<void> _onAddTask() async {
    final TasksCubit cubit = _resolveCubit();
    final tc.TaskData? created = await showAppModal<tc.TaskData>(
      context,
      child: CreateTaskFlow(repository: cubit.repository),
    );
    if (created == null || !mounted) return;
    cubit.applySaved(created);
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
    final TasksCubit cubit = _resolveCubit();
    await showAppModal<void>(
      context,
      child: TaskDialogFlow(
        task: task,
        repository: cubit.repository,
        onStatusChanged: (tc.TaskData updated) => cubit.updateTask(updated),
        onSaved: (tc.TaskData updated) {
          cubit.applySaved(updated);
          if (!mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              const SnackBar(
                content: Text('Завдання оновлено'),
                behavior: SnackBarBehavior.floating,
              ),
            );
        },
        onDeleteRequested: _deleteTask,
      ),
    );
  }

  Future<void> _deleteTask(tc.TaskData task) async {
    final bool? confirmed = await showAppModal<bool>(
      context,
      child: DeleteTaskDialog(task: task),
    );
    if (confirmed != true || !mounted) return;
    await _resolveCubit().deleteTask(task.id);
    if (!mounted) return;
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
    final TasksCubit cubit = _resolveCubit();

    return BlocProvider<TasksCubit>.value(
      value: cubit,
      child: BlocListener<TasksCubit, TasksState>(
        listenWhen: (TasksState previous, TasksState current) =>
            current.error != null && current.error != previous.error,
        listener: (BuildContext context, TasksState state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.error!),
                behavior: SnackBarBehavior.floating,
              ),
            );
          cubit.clearError();
        },
        child: BlocBuilder<TasksCubit, TasksState>(
          builder: (BuildContext context, TasksState state) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final bool isWide = constraints.maxWidth >= 1000;
                final Widget sidebar = AppSidebar(
                  destinations: _destinationsFor(state.overdueCount),
                  selectedIndex: 0,
                  householdName: widget.householdName,
                  userName: currentUserDisplayName,
                  userInitials: currentUserInitials,
                  userPhotoUrl: currentUserPhotoUrl,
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
                                initials: currentUserInitials,
                                photoUrl: currentUserPhotoUrl,
                                searchController: _searchController,
                                onSearchChanged: cubit.setQuery,
                                onAvatarTap: _openProfile,
                                leading: isWide
                                    ? null
                                    : IconButton(
                                        onPressed: () => _scaffoldKey
                                            .currentState
                                            ?.openDrawer(),
                                        icon: const Icon(Icons.menu_rounded),
                                        color: AppColors.label,
                                        tooltip: 'Меню',
                                      ),
                              ),
                              Expanded(
                                child: CustomScrollView(
                                  slivers: [
                                    SliverPadding(
                                      padding: const EdgeInsets.all(24),
                                      sliver: SliverList(
                                        delegate: SliverChildListDelegate([
                                          _StatGrid(
                                            total: state.tasks.length,
                                            inProgress: state.inProgressCount,
                                            done: state.doneCount,
                                            overdue: state.overdueCount,
                                          ),
                                          if (state.todayTitles.isNotEmpty) ...[
                                            const SizedBox(height: 24),
                                            TodayTasksBanner(
                                              tasks: state.todayTitles,
                                              onTaskTap: (title) {
                                                tc.TaskData? task;
                                                for (final tc.TaskData candidate
                                                    in state.tasks) {
                                                  if (candidate.title ==
                                                      title) {
                                                    task = candidate;
                                                    break;
                                                  }
                                                }
                                                if (task != null) {
                                                  _openTask(task);
                                                }
                                              },
                                            ),
                                          ],
                                          const SizedBox(height: 24),
                                          TaskToolbar(
                                            filter: state.filter,
                                            onFilterChanged: cubit.setFilter,
                                            viewMode: state.viewMode,
                                            onViewModeChanged:
                                                cubit.setViewMode,
                                            onAddTask: _onAddTask,
                                          ),
                                          const SizedBox(height: 24),
                                          if (state.viewMode ==
                                              tc.TaskViewMode.list)
                                            _TaskList(
                                              tasks: state.visibleTasks,
                                              onTaskTap: _openTask,
                                            )
                                          else
                                            _KanbanView(
                                              tasks: state.visibleTasks,
                                              onTaskTap: _openTask,
                                            ),
                                        ]),
                                      ),
                                    ),
                                  ],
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
          },
        ),
      ),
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

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tasks.length,
      itemBuilder: (BuildContext context, int i) {
        return Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
          child: tc.TaskCard(
            task: tasks[i],
            onTap: onTaskTap == null ? null : () => onTaskTap!(tasks[i]),
          ),
        );
      },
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
