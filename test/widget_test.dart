import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/features/dashboard/dashboard_screen.dart';
import 'package:chores_organizer/core/widgets/app_sidebar.dart';
import 'package:chores_organizer/core/widgets/app_stat_card.dart';
import 'package:chores_organizer/core/widgets/task_board.dart';
import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/core/widgets/today_tasks_banner.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('dashboard desktop layout matches Figma metrics', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // Sidebar is 260 wide and the top bar starts right after it.
    final Rect sidebar = tester.getRect(find.byType(AppSidebar));
    debugPrint('sidebar: $sidebar');
    expect(sidebar.width, 260);
    expect(sidebar.height, 982);

    // Four stat cards in one row, 16px gaps, 289px wide each.
    final Finder stats = find.byType(AppStatCard);
    expect(stats, findsNWidgets(4));
    final List<Rect> statRects = [
      for (int i = 0; i < 4; i++) tester.getRect(stats.at(i)),
    ];
    debugPrint('stats: $statRects');
    expect(statRects[0].left, 260 + 24);
    expect(statRects[0].width, closeTo(289.15, 0.5));
    expect(statRects[1].left - statRects[0].right, 16);

    // Banner and toolbar below the cards.
    final Rect banner = tester.getRect(find.byType(TodayTasksBanner));
    debugPrint('banner: $banner');
    expect(banner.left, 284);
    expect(banner.top, closeTo(statRects[0].bottom + 24, 0.5));

    // Task list: 10 cards, 8px gaps, at least 130 tall.
    final Finder cards = find.byType(TaskCard);
    expect(cards, findsNWidgets(10));
    final Rect first = tester.getRect(cards.at(0));
    final Rect second = tester.getRect(cards.at(1));
    debugPrint('card0: $first card1: $second');
    expect(first.left, 284);
    expect(first.width, closeTo(1204.5, 1));
    expect(first.height, greaterThanOrEqualTo(130));
    expect(second.top - first.bottom, 8);

    // Stat values derived from the 10-task dataset.
    expect(find.text('10'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.text('3'), findsWidgets);
    expect(find.text('4'), findsWidgets);
  });

  testWidgets('dashboard narrow layout hides sidebar and opens drawer', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 655);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppSidebar), findsNothing);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(AppSidebar), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('kanban switch shows four columns', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('⊞ Канбан'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final Finder board = find.byType(TaskBoard);
    expect(
      find.descendant(of: board, matching: find.text('Нові')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: board, matching: find.text('У процесі')),
      findsWidgets,
    );
    expect(
      find.descendant(of: board, matching: find.text('Прострочені')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: board, matching: find.text('Виконані')),
      findsOneWidget,
    );

    // Columns are ~289 wide with 16px gaps, as in the Figma kanban.
    final Finder headers = find.descendant(
      of: board,
      matching: find.text('Нові'),
    );
    final Rect firstHeader = tester.getRect(headers);
    debugPrint('kanban header 0: $firstHeader');
    expect(firstHeader.left, 284);
    final Rect secondColumnHeader = tester.getRect(
      find.descendant(of: board, matching: find.text('У процесі')).first,
    );
    debugPrint('kanban header 1: $secondColumnHeader');
    expect(secondColumnHeader.left - 284, closeTo(305.15, 0.5));
  });
}
