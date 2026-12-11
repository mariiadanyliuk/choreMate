import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/bloc/tasks_cubit.dart';
import 'package:chores_organizer/core/widgets/app_sidebar.dart';
import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/core/widgets/today_tasks_banner.dart';
import 'package:chores_organizer/features/dashboard/dashboard_screen.dart';
import 'package:chores_organizer/features/household/household_screen.dart';
import 'package:chores_organizer/features/profile/profile_screen.dart';
import 'package:chores_organizer/repositories/task_repository.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('«На сьогодні» lists unfinished chores due on the current date', () {
    final DateTime Function() original = TasksCubit.clock;
    addTearDown(() => TasksCubit.clock = original);

    TasksCubit.clock = () => DateTime(2026, 9, 25, 8);
    final TasksState state = TasksState(tasks: TaskRepository.demoTasks());
    // 2026-09-25: «Купити миючий засіб» (14:00) is done → excluded.
    expect(state.todayTitles, <String>['Прибрати на кухні', 'Купити продукти']);

    TasksCubit.clock = () => DateTime(2026, 9, 28, 8);
    // «Скосити газон» is due on the 28th but already done.
    expect(TasksState(tasks: TaskRepository.demoTasks()).todayTitles, isEmpty);

    // A chore added for today appears without any manual flag.
    final TaskData added = TaskRepository.demoTasks().first.copyWith(
      id: 'task-1',
      title: 'Полити квіти',
      dueDateText: '2026-09-28 19:00',
      dueToday: false,
    );
    expect(TasksState(tasks: <TaskData>[added]).todayTitles, <String>[
      'Полити квіти',
    ]);
  });

  testWidgets('dashboard banner shows today’s chores', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    // Test clock: 2026-09-23 → «Замінити лампочку у ванній» (17:00).
    expect(find.byType(TodayTasksBanner), findsOneWidget);
    expect(find.text('⚡ На сьогодні — 1 завдань'), findsOneWidget);
  });

  int badgeOf(WidgetTester tester) {
    final AppSidebar sidebar = tester.widget<AppSidebar>(
      find.byType(AppSidebar),
    );
    return sidebar.destinations.first.badgeCount ?? 0;
  }

  for (final (String name, Widget screen) in <(String, Widget)>[
    ('household', const HouseholdScreen()),
    ('profile', const ProfileScreen()),
  ]) {
    testWidgets('$name sidebar badge shows the real overdue count', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1512, 982);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(home: screen));
      await tester.pumpAndSettle();

      final int expected = TaskRepository.demoTasks()
          .where((TaskData t) => t.status == TaskStatus.overdue)
          .length;
      expect(badgeOf(tester), expected);
    });
  }
}
