import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/bloc/tasks_cubit.dart';
import 'package:chores_organizer/core/constants/task_assignees.dart';
import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/features/household/household_screen.dart';
import 'package:chores_organizer/repositories/preferences_repository.dart';
import 'package:chores_organizer/repositories/task_repository.dart';

void main() {
  tearDown(() => householdAssignees.value = sampleAssignees);

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  test('active chores past their deadline become «Прострочено»', () async {
    final PreferencesRepository preferences = PreferencesRepository();
    final TaskRepository repository = TaskRepository(preferences: preferences);
    final TasksCubit cubit = TasksCubit(
      repository: repository,
      preferences: preferences,
    )..now = () => DateTime(2026, 9, 26, 9);

    await cubit.load();
    TaskData byId(String id) =>
        cubit.state.tasks.firstWhere((TaskData task) => task.id == id);

    // demo-1: «Нове», deadline 2026-09-25 18:00 → overdue.
    expect(byId('demo-1').status, TaskStatus.overdue);
    // demo-3: already «Виконано» → stays done.
    expect(byId('demo-3').status, TaskStatus.done);
    // demo-6: «У процесі», deadline 2026-09-27 → not yet overdue.
    expect(byId('demo-6').status, TaskStatus.inProgress);

    // The change is saved, so it survives a reload.
    await Future<void>.delayed(Duration.zero);
    final List<TaskData> stored = await repository.fetchTasks();
    expect(
      stored.firstWhere((TaskData task) => task.id == 'demo-1').status,
      TaskStatus.overdue,
    );
    await cubit.close();
  });

  testWidgets('admin removes a member and gets their unfinished chores', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1512, 982));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final PreferencesRepository preferences = PreferencesRepository();
    final TasksCubit cubit = TasksCubit(
      repository: TaskRepository(preferences: preferences),
      preferences: preferences,
    );
    addTearDown(cubit.close);

    await tester.pumpWidget(
      BlocProvider<TasksCubit>.value(
        value: cubit,
        child: const MaterialApp(home: HouseholdScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Зробити адміном'), findsNothing);
    expect(find.text('Петро Данилюк'), findsOneWidget);
    // ✕ only on the two non-admin members.
    expect(find.byTooltip('Вилучити з домогосподарства'), findsNWidgets(2));

    await tester.tap(find.byTooltip('Вилучити з домогосподарства').first);
    await tester.pumpAndSettle();
    expect(find.text('Вилучення учасника'), findsOneWidget);
    await tester.tap(find.text('Вилучити'));
    await tester.pumpAndSettle();

    expect(find.text('Петро Данилюк'), findsNothing);
    expect(find.byTooltip('Вилучити з домогосподарства'), findsOneWidget);

    TaskData byId(String id) =>
        cubit.state.tasks.firstWhere((TaskData task) => task.id == id);
    // Petro's unfinished chores now belong to the admin (МД)…
    expect(byId('demo-2').assigneeInitials, 'МД');
    expect(byId('demo-4').assigneeInitials, 'МД');
    // …but his completed chore keeps him as the executor for the history.
    expect(byId('demo-5').assigneeInitials, 'ПД');
    expect(find.textContaining('передано адміністратору: 2'), findsOneWidget);
    // The removed member is no longer offered as an assignee.
    expect(
      taskAssignees.map((TaskAssignee a) => a.initials),
      isNot(contains('ПД')),
    );
  });
}
