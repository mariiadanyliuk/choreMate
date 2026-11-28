import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chores_organizer/features/categories/categories_screen.dart';
import 'package:chores_organizer/features/history/history_screen.dart';

void main() {
  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(1512, 982),
  }) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();
  }

  testWidgets('categories renders the Figma grid with live counts', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const CategoriesScreen());

    expect(find.text('Категорії'), findsAtLeastNWidgets(1));
    expect(
      find.text('Організуйте завдання за зонами та кімнатами'),
      findsOneWidget,
    );
    expect(find.text('+ Нова категорія'), findsOneWidget);

    // Figma zone order.
    final List<String> names = <String>[
      'Кухня',
      'Ванна кімната',
      'Вітальня',
      'Спальня',
      'Покупки',
      'Двір',
    ];
    for (final String name in names) {
      expect(find.text(name), findsOneWidget);
    }

    expect(find.text('2 активних'), findsNWidgets(3));
    expect(find.text('1 активних'), findsOneWidget);
  });

  testWidgets('history renders every task row', (WidgetTester tester) async {
    await pumpScreen(tester, const HistoryScreen());

    expect(find.text('Історія завдань'), findsOneWidget);
    expect(
      find.text('Усі завдання з даних, указаних під час створення'),
      findsOneWidget,
    );
    expect(find.text('Всі учасники'), findsOneWidget);
    expect(find.text('10 записів'), findsOneWidget);
    expect(find.text('Кінцевий термін'.toUpperCase()), findsOneWidget);

    expect(find.text('Прибрати на кухні'), findsOneWidget);
    expect(find.text('Купити новий килим у вітальню'), findsOneWidget);
    expect(find.text('Марія Данилюк'), findsWidgets);
    expect(find.text('↑ Високий'), findsWidgets);
  });

  testWidgets('history date filter can be cleared', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const HistoryScreen());
    expect(find.text('10 записів'), findsOneWidget);
    expect(find.byTooltip('Очистити дату'), findsNothing);

    await tester.tap(find.byTooltip('Оберіть дату').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Обрати'));
    await tester.pumpAndSettle();

    // A picked date gets a small clear control inside the same box.
    expect(find.byTooltip('Очистити дату'), findsOneWidget);

    await tester.tap(find.byTooltip('Очистити дату'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Очистити дату'), findsNothing);
    expect(find.text('10 записів'), findsOneWidget);
  });

  testWidgets('categories fit a phone width without overflow', (
    WidgetTester tester,
  ) async {
    await pumpScreen(
      tester,
      const CategoriesScreen(),
      size: const Size(390, 844),
    );
    expect(find.text('+'), findsOneWidget);
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();
    expect(find.text('Нова категорія'), findsOneWidget);
  });

  testWidgets('history fits a phone width without overflow', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester, const HistoryScreen(), size: const Size(390, 844));
    expect(find.text('10 записів'), findsOneWidget);
  });
}
