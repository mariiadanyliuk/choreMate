import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../bloc/tasks_cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/task_assignees.dart';
import '../../core/constants/task_categories.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/session/current_user.dart';
import '../../core/widgets/app_date_time_picker_dialog.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_select_field.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/task_card.dart';
import '../../core/widgets/user_avatar.dart';
import '../../repositories/preferences_repository.dart';
import '../../repositories/task_repository.dart';
import '../categories/categories_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../household/household_screen.dart';
import '../profile/profile_screen.dart';
import '../tasks/delete_task_dialog.dart';
import '../tasks/task_dialog_flow.dart';

/// History tab: every chore created in the household, shown as the Figma
/// full-width table with date and participant filters.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key, this.householdName = 'household name'});

  final String householdName;

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  TasksCubit? _localCubit;
  bool _initialized = false;

  DateTime? _from;
  DateTime? _to;
  String? _assigneeInitials;

  TasksCubit _resolveCubit() {
    try {
      return context.read<TasksCubit>();
    } catch (_) {
      return _localCubit ??= TasksCubit(
        repository: TaskRepository(),
        preferences: PreferencesRepository(),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _resolveCubit().load();
    householdAssignees.addListener(_onMembersChanged);
  }

  /// The participant filter lists the real members; a removed member's
  /// filter is cleared.
  void _onMembersChanged() {
    if (!mounted) return;
    setState(() {
      final String? selected = _assigneeInitials;
      if (selected != null &&
          !taskAssignees.any((TaskAssignee a) => a.initials == selected)) {
        _assigneeInitials = null;
      }
    });
  }

  @override
  void dispose() {
    householdAssignees.removeListener(_onMembersChanged);
    _localCubit?.close();
    super.dispose();
  }

  void _openDestination(int index) {
    if (index == AppDestination.history) return;
    final Widget screen = switch (index) {
      AppDestination.dashboard => DashboardScreen(
        householdName: widget.householdName,
      ),
      AppDestination.categories => CategoriesScreen(
        householdName: widget.householdName,
      ),
      AppDestination.household => HouseholdScreen(
        householdName: widget.householdName,
      ),
      AppDestination.profile => ProfileScreen(
        householdName: widget.householdName,
      ),
      _ => DashboardScreen(householdName: widget.householdName),
    };
    Navigator.of(context).pushReplacement(AppPageRoute(builder: (_) => screen));
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final DateTime now = DateTime.now();
    final DateTime initial = (isFrom ? _from : _to) ?? _from ?? _to ?? now;
    final DateTime? picked = await showAppDateTimePicker(
      context,
      initialValue: initial,
      title: isFrom ? 'Оберіть початкову дату' : 'Оберіть кінцеву дату',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        _from = DateTime(picked.year, picked.month, picked.day);
      } else {
        _to = DateTime(picked.year, picked.month, picked.day);
      }
    });
  }

  /// Removes one side of the date range so every task shows again.
  void _clearDate({required bool isFrom}) {
    setState(() {
      if (isFrom) {
        _from = null;
      } else {
        _to = null;
      }
    });
  }

  List<TaskData> _filtered(List<TaskData> tasks) {
    final DateTime? from = _from == null
        ? null
        : DateTime(_from!.year, _from!.month, _from!.day);
    final DateTime? to = _to == null
        ? null
        : DateTime(_to!.year, _to!.month, _to!.day, 23, 59, 59);
    final String? assignee = _assigneeInitials;

    return tasks.where((TaskData task) {
      if (assignee != null && task.assigneeInitials != assignee) return false;
      if (from == null && to == null) return true;
      final DateTime? due = DateTime.tryParse(
        task.dueDateText.replaceFirst(' ', 'T'),
      );
      if (due == null) return true;
      if (from != null && due.isBefore(from)) return false;
      if (to != null && due.isAfter(to)) return false;
      return true;
    }).toList();
  }

  Future<void> _openTask(TaskData task) async {
    final TasksCubit cubit = _resolveCubit();
    await showAppModal<void>(
      context,
      child: TaskDialogFlow(
        task: task,
        repository: cubit.repository,
        onStatusChanged: (TaskData updated) => cubit.updateTask(updated),
        onSaved: cubit.applySaved,
        onDeleteRequested: _deleteTask,
      ),
    );
  }

  Future<void> _deleteTask(TaskData task) async {
    final bool? confirmed = await showAppModal<bool>(
      context,
      child: DeleteTaskDialog(task: task),
    );
    if (confirmed != true || !mounted) return;
    await _resolveCubit().deleteTask(task.id);
  }

  @override
  Widget build(BuildContext context) {
    final TasksCubit cubit = _resolveCubit();

    return BlocProvider<TasksCubit>.value(
      value: cubit,
      child: BlocBuilder<TasksCubit, TasksState>(
        builder: (BuildContext context, TasksState state) {
          final List<TaskData> rows = _filtered(state.tasks);

          return AppShell(
            destinations: appSidebarDestinations(
              overdueCount: state.overdueCount,
            ),
            selectedIndex: AppDestination.history,
            householdName: widget.householdName,
            userName: currentUserDisplayName,
            userInitials: currentUserInitials,
            userPhotoUrl: currentUserPhotoUrl,
            title: 'Історія завдань',
            subtitle: 'Усі завдання з даних, указаних під час створення',
            onDestinationSelected: _openDestination,
            onUserTap: () => _openDestination(AppDestination.profile),
            child: Column(
              children: <Widget>[
                _HistoryFilterBar(
                  from: _from,
                  to: _to,
                  assigneeInitials: _assigneeInitials,
                  recordCount: rows.length,
                  onPickFrom: () => _pickDate(isFrom: true),
                  onPickTo: () => _pickDate(isFrom: false),
                  onClearFrom: () => _clearDate(isFrom: true),
                  onClearTo: () => _clearDate(isFrom: false),
                  onAssigneeChanged: (String initials) => setState(() {
                    _assigneeInitials = initials.isEmpty ? null : initials;
                  }),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder:
                        (BuildContext context, BoxConstraints constraints) {
                          final double width = constraints.maxWidth < 960
                              ? 960
                              : constraints.maxWidth;
                          return SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SizedBox(
                              width: width,
                              height: constraints.maxHeight,
                              child: CustomScrollView(
                                slivers: <Widget>[
                                  const SliverToBoxAdapter(
                                    child: _HistoryTableHeader(),
                                  ),
                                  if (rows.isEmpty)
                                    const SliverFillRemaining(
                                      hasScrollBody: false,
                                      child: _HistoryEmptyState(),
                                    )
                                  else
                                    SliverList(
                                      delegate: SliverChildBuilderDelegate((
                                        BuildContext context,
                                        int index,
                                      ) {
                                        final TaskData task = rows[index];
                                        return _HistoryTableRow(
                                          task: task,
                                          onTap: () => _openTask(task),
                                        );
                                      }, childCount: rows.length),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// White filter strip under the page header (Figma 140:2907).
class _HistoryFilterBar extends StatelessWidget {
  const _HistoryFilterBar({
    required this.from,
    required this.to,
    required this.assigneeInitials,
    required this.recordCount,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onClearFrom,
    required this.onClearTo,
    required this.onAssigneeChanged,
  });

  final DateTime? from;
  final DateTime? to;
  final String? assigneeInitials;
  final int recordCount;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final VoidCallback onClearFrom;
  final VoidCallback onClearTo;
  final ValueChanged<String> onAssigneeChanged;

  @override
  Widget build(BuildContext context) {
    final Widget count = Text(
      _recordsLabel(recordCount),
      style: GoogleFonts.inter(
        fontSize: 14,
        color: AppColors.faint,
        height: 20 / 14,
      ),
    );

    final List<Widget> filters = <Widget>[
      _DateFilter(
        label: 'З',
        value: from,
        onTap: onPickFrom,
        onClear: onClearFrom,
      ),
      const SizedBox(width: 16),
      _DateFilter(label: 'До', value: to, onTap: onPickTo, onClear: onClearTo),
      const SizedBox(width: 16),
      SizedBox(
        width: 157,
        child: AppSelectField<String>(
          value: assigneeInitials ?? '',
          items: <String>[
            '',
            for (final TaskAssignee assignee in taskAssignees)
              assignee.initials,
          ],
          itemLabel: (String initials) => initials.isEmpty
              ? 'Всі учасники'
              : assigneeByInitials(initials).name,
          height: 36,
          onChanged: onAssigneeChanged,
        ),
      ),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 0.8),
        ),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          if (constraints.maxWidth < 760) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Wrap(
                  spacing: 16,
                  runSpacing: 12,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    _DateFilter(
                      label: 'З',
                      value: from,
                      onTap: onPickFrom,
                      onClear: onClearFrom,
                    ),
                    _DateFilter(
                      label: 'До',
                      value: to,
                      onTap: onPickTo,
                      onClear: onClearTo,
                    ),
                    SizedBox(
                      width: 157,
                      child: AppSelectField<String>(
                        value: assigneeInitials ?? '',
                        items: <String>[
                          '',
                          for (final TaskAssignee assignee in taskAssignees)
                            assignee.initials,
                        ],
                        itemLabel: (String initials) => initials.isEmpty
                            ? 'Всі учасники'
                            : assigneeByInitials(initials).name,
                        height: 36,
                        onChanged: onAssigneeChanged,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Align(alignment: Alignment.centerRight, child: count),
              ],
            );
          }

          return Row(children: <Widget>[...filters, const Spacer(), count]);
        },
      ),
    );
  }
}

/// «З» / «До» label + 36px date box (Figma 140:2908–140:2915).
class _DateFilter extends StatelessWidget {
  const _DateFilter({
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });

  final String label;
  final DateTime? value;
  final VoidCallback onTap;

  /// Clears the selected date. Only shown when a date is set.
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final String text = value == null ? '' : _formatDate(value!);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.subtle,
            height: 20 / 14,
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'Оберіть дату',
          child: Tooltip(
            message: 'Оберіть дату',
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 149.7,
                height: 36,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 12, right: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.borderSoft, width: 0.8),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.dmMono(
                          fontSize: 13,
                          color: AppColors.heading,
                          height: 20 / 13,
                        ),
                      ),
                    ),
                    if (value != null && onClear != null)
                      Tooltip(
                        message: 'Очистити дату',
                        child: GestureDetector(
                          onTap: onClear,
                          behavior: HitTestBehavior.opaque,
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.close,
                              size: 14,
                              color: AppColors.faint,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HistoryTableHeader extends StatelessWidget {
  const _HistoryTableHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 41,
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(
          bottom: BorderSide(color: AppColors.borderSoft, width: 0.8),
        ),
      ),
      child: Row(
        children: const <Widget>[
          _HeaderCell(flex: 197, label: 'Кінцевий термін'),
          _HeaderCell(flex: 297, label: 'Завдання'),
          _HeaderCell(flex: 162, label: 'Зона'),
          _HeaderCell(flex: 210, label: 'Виконавець'),
          _HeaderCell(flex: 133, label: 'Пріоритет'),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({required this.flex, required this.label});

  final int flex;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.faint,
              height: 16.5 / 11,
              letterSpacing: 0.55,
            ),
          ),
        ),
      ),
    );
  }
}

/// One 56.78px history row (Figma 140:2942).
class _HistoryTableRow extends StatelessWidget {
  const _HistoryTableRow({required this.task, required this.onTap});

  final TaskData task;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final TaskAssignee assignee = assigneeByInitials(task.assigneeInitials);

    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Container(
          height: 56.78,
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.borderSoft, width: 0.8),
            ),
          ),
          child: Row(
            children: <Widget>[
              _cell(
                flex: 197,
                child: Text(
                  task.dueDateText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.dmMono(
                    fontSize: 14,
                    color: AppColors.subtle,
                    height: 20 / 14,
                  ),
                ),
              ),
              _cell(
                flex: 297,
                child: Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.heading,
                    height: 20 / 14,
                  ),
                ),
              ),
              _cell(
                flex: 162,
                child: Text(
                  task.category.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.subtle,
                    height: 20 / 14,
                  ),
                ),
              ),
              _cell(
                flex: 210,
                child: Row(
                  children: <Widget>[
                    UserAvatar(
                      initials: assignee.initials,
                      size: 28,
                      fontSize: 11,
                      imageUrl: currentUserPhotoFor(assignee.initials),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        assignee.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.label,
                          height: 20 / 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _cell(
                flex: 133,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: PriorityBadge(priority: task.priority, fontSize: 11),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell({required int flex, required Widget child}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.only(left: 20, right: 8),
        child: Align(alignment: Alignment.centerLeft, child: child),
      ),
    );
  }
}

class _HistoryEmptyState extends StatelessWidget {
  const _HistoryEmptyState();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: 60),
      child: Text(
        'Записів не знайдено',
        style: GoogleFonts.inter(
          fontSize: 14,
          color: AppColors.faint,
          height: 20 / 14,
        ),
      ),
    );
  }
}

String _formatDate(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

String _recordsLabel(int count) {
  final int mod10 = count % 10;
  final int mod100 = count % 100;
  if (mod10 == 1 && mod100 != 11) return '$count запис';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count записи';
  }
  return '$count записів';
}
