import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/core/widgets/app_date_choice_field.dart';
import 'package:chores_organizer/core/widgets/app_date_time_picker_dialog.dart';
import 'package:chores_organizer/core/widgets/app_info_tile.dart';
import 'package:chores_organizer/core/widgets/app_modal.dart';
import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/features/dashboard/dashboard_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('create task dialog opens with 576 width and saves', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Додати завдання'));
    await tester.pumpAndSettle();

    expect(find.text('Нове завдання'), findsOneWidget);
    final Size createSize = tester.getSize(find.byType(AppModal));
    expect(createSize.width, closeTo(576, 1));

    await tester.enterText(find.byType(TextField).first, 'Тестове завдання');
    await tester.tap(find.text('Зберегти завдання'));
    await tester.pumpAndSettle();

    expect(find.text('Тестове завдання'), findsOneWidget);
  });

  testWidgets('open task dialog shows details with 512 width', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TaskCard).first);
    await tester.pumpAndSettle();

    expect(find.text('Деталі завдання'), findsOneWidget);
    final Size detailsSize = tester.getSize(find.byType(AppModal));
    expect(detailsSize.width, closeTo(512, 1));
    expect(find.text('Прибрати на кухні'), findsWidgets);

    // The odd final tile stretches across the whole modal body.
    final Finder tiles = find.byType(AppInfoTile);
    expect(tiles, findsNWidgets(5));
    expect(tester.getSize(tiles.last).width, closeTo(462.4, 1));
  });

  testWidgets('edit task dialog opens with 576 width', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TaskCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Редагувати'));
    await tester.pumpAndSettle();

    expect(find.text('Редагування завдання'), findsOneWidget);
    final Size editSize = tester.getSize(find.byType(AppModal));
    expect(editSize.width, closeTo(576, 1));
  });

  testWidgets('editing swaps in place and cancel returns to details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TaskCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Редагувати'));
    await tester.pumpAndSettle();

    // The details modal was never closed: only one modal route exists and it
    // now shows the edit form.
    expect(find.text('Редагування завдання'), findsOneWidget);
    expect(find.byType(AppModal), findsOneWidget);

    await tester.tap(find.text('Скасувати'));
    await tester.pumpAndSettle();

    // Cancel returns to the same details modal instead of the dashboard.
    expect(find.text('Деталі завдання'), findsOneWidget);
    expect(find.byType(AppModal), findsOneWidget);
  });

  testWidgets('delete task dialog opens with 384 width and deletes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(TaskCard).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Видалити'));
    await tester.pumpAndSettle();

    expect(find.text('Підтвердження видалення'), findsOneWidget);
    final Size deleteSize = tester.getSize(find.byType(AppModal));
    expect(deleteSize.width, closeTo(384, 1));

    await tester.tap(find.text('Видалити'));
    await tester.pumpAndSettle();

    expect(find.text('Прибрати на кухні'), findsNothing);
  });

  testWidgets('task form choice fields use the app dropdown', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Додати завдання'));
    await tester.pumpAndSettle();

    final Finder categoryField = find.descendant(
      of: find.byType(AppModal),
      matching: find.text('Кухня'),
    );
    await tester.tap(categoryField.first);
    await tester.pumpAndSettle();

    final Finder shopping = find.text('Покупки');
    expect(shopping, findsWidgets);

    // Every option row fills the dropdown's width.
    final Finder menu = find.byType(SingleChildScrollView).last;
    final Finder menuOption = find.byType(PopupMenuItem<TaskCategory>).first;
    expect(
      tester.getRect(menuOption).width,
      closeTo(tester.getRect(menu).width, 0.5),
    );

    await tester.tap(shopping.last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppModal),
        matching: find.text('Покупки'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('task form deadline uses the app date dropdown', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Додати завдання'));
    await tester.pumpAndSettle();

    final Finder deadlineField = find.byType(AppDateChoiceField);
    final Rect fieldRect = tester.getRect(deadlineField);

    final DateTime tomorrow = DateTime.now().add(const Duration(days: 1));
    final String tomorrowValue =
        '${tomorrow.year.toString().padLeft(4, '0')}-'
        '${tomorrow.month.toString().padLeft(2, '0')}-'
        '${tomorrow.day.toString().padLeft(2, '0')} 09:00';

    await tester.tap(deadlineField);
    await tester.pumpAndSettle();

    final Finder menu = find.byType(SingleChildScrollView).last;
    expect(tester.getRect(menu).width, closeTo(fieldRect.width, 0.5));
    expect(find.text('Сьогодні, 09:00'), findsOneWidget);
    expect(find.textContaining('Завтра, 09:00'), findsWidgets);
    expect(find.text('Інша дата й час…'), findsOneWidget);

    await tester.tap(find.textContaining('Завтра, 09:00').last);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppModal),
        matching: find.text(tomorrowValue),
      ),
      findsOneWidget,
    );
  });

  testWidgets('date dropdown custom option opens the date picker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Додати завдання'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Полити квіти');

    await tester.tap(find.byType(AppDateChoiceField));
    await tester.pumpAndSettle();

    final Finder custom = find.text('Інша дата й час…');
    await tester.ensureVisible(custom);
    await tester.pumpAndSettle();
    await tester.tap(custom);
    await tester.pumpAndSettle();

    expect(find.byType(AppDateTimePickerDialog), findsOneWidget);
    expect(find.text('Оберіть дату й час'), findsOneWidget);
    // The picker opens over the task form on the same single scrim: no
    // second blur/dim, and the form is hidden until the picker closes.
    expect(find.byType(BackdropFilter), findsOneWidget);
    final List<double> dims = tester
        .widgetList<ModalBarrier>(find.byType(ModalBarrier))
        .map((ModalBarrier b) => b.color?.a ?? 0)
        .where((double a) => a > 0)
        .toList();
    expect(dims, hasLength(1));
    expect(dims.single, closeTo(0.4, 0.01));
    expect(find.text('Нове завдання'), findsNothing);

    // Typed data must survive while the form is hidden.
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Обрати'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppModal),
        matching: find.textContaining('-15 09:00'),
      ),
      findsOneWidget,
    );
    // The form is back with the title typed before opening the picker.
    expect(find.text('Нове завдання'), findsOneWidget);
    expect(find.text('Полити квіти'), findsOneWidget);
  });

  testWidgets('create task dialog fits phone width', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('+ Додати завдання'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ Додати завдання'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppModal), findsOneWidget);
    final Size size = tester.getSize(find.byType(AppModal));
    expect(size.width, lessThanOrEqualTo(390));
  });
}
