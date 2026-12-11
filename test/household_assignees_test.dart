import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/core/constants/task_assignees.dart';
import 'package:chores_organizer/core/widgets/app_modal.dart';
import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/features/dashboard/dashboard_screen.dart';

/// Members as they would arrive from `households/{id}/members` (admin first).
const List<TaskAssignee> _members = <TaskAssignee>[
  TaskAssignee(name: 'Ірина Коваль', initials: 'ІК'),
  TaskAssignee(name: 'Тарас Коваль', initials: 'ТК'),
];

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() => householdAssignees.value = _members);
  tearDown(() => householdAssignees.value = sampleAssignees);

  test('lookups use the household members; unknown initials → admin', () {
    expect(assigneeByInitials('ТК').name, 'Тарас Коваль');
    // The sample «МД» of the demo chores / a removed member → the admin.
    expect(assigneeByInitials('МД').name, 'Ірина Коваль');
  });

  testWidgets('task form offers the real household members', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    // Details of a demo chore assigned to the sample «МД» show the admin.
    await tester.tap(find.byType(TaskCard).first);
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppModal),
        matching: find.text('Ірина Коваль'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Редагувати'));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AppModal),
        matching: find.text('Ірина Коваль'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Тарас Коваль'), findsWidgets);
    expect(find.text('Петро Данилюк'), findsNothing);
  });
}
