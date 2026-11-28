import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/features/household/household_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('household shows the invite code and link cards', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: HouseholdScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    expect(find.text('Код запрошення'), findsOneWidget);
    expect(find.text('CODE: XK9-DAN'), findsOneWidget);
    expect(find.text('Копіювати код'), findsOneWidget);
    expect(find.text('Дійсний до 02.11.2026'), findsOneWidget);

    expect(find.text('Посилання-запрошення'), findsOneWidget);
    expect(find.text('https://choreMate.app/join/XK9-DAN'), findsOneWidget);
    expect(find.text('Копіювати посилання'), findsOneWidget);
    expect(find.text('Дійсне до 02.11.2026'), findsOneWidget);
    expect(find.text('Оновити'), findsNWidgets(2));
  });

  testWidgets('invite flow shows the invitation notification', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: HouseholdScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('+ Запросити учасника'));
    await tester.pumpAndSettle();

    expect(find.text('Запросити учасника'), findsOneWidget);
    expect(
      find.text(
        'Введіть email учасника, якого хочете запросити до «Сім’я Данилюк».',
      ),
      findsOneWidget,
    );
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('member@email.ua'), findsOneWidget);
    expect(find.text('Скасувати'), findsOneWidget);
    expect(find.text('Надіслати'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'klsvdn@email.ua');
    await tester.tap(find.text('Надіслати'));
    await tester.pumpAndSettle();

    expect(find.text('Запрошення надіслано!'), findsOneWidget);
    expect(
      find.text('Інструкції надіслано на klsvdn@email.ua'),
      findsOneWidget,
    );
    expect(find.text('Готово'), findsOneWidget);

    await tester.tap(find.text('Готово'));
    await tester.pumpAndSettle();
    expect(find.text('Запрошення надіслано!'), findsNothing);
  });
}
