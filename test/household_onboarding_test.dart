import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/core/widgets/app_button.dart';
import 'package:chores_organizer/core/widgets/app_modal.dart';
import 'package:chores_organizer/core/widgets/app_section_card.dart';
import 'package:chores_organizer/core/widgets/app_sidebar.dart';
import 'package:chores_organizer/core/widgets/custom_button.dart';
import 'package:chores_organizer/core/widgets/custom_text_field.dart';
import 'package:chores_organizer/features/auth/register_screen.dart';
import 'package:chores_organizer/features/dashboard/dashboard_screen.dart';
import 'package:chores_organizer/features/household/onboarding_household_screen.dart';
import 'package:chores_organizer/repositories/auth_repository.dart';

/// Registration never reaches Firebase in widget tests.
class _FakeAuthRepository extends AuthRepository {
  @override
  Future<void> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('household onboarding modal matches Figma metrics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: HouseholdOnboardingScreen()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // The dashboard stays behind the scrim; the modal is 768 wide and centred.
    expect(find.byType(DashboardScreen), findsOneWidget);
    final Finder modalFinder = find.byType(AppModal);
    expect(modalFinder, findsOneWidget);
    final Rect modal = tester.getRect(modalFinder);
    debugPrint('onboarding modal: $modal');
    expect(modal.width, 768);
    expect(modal.center.dx, closeTo(756, 0.5));

    // Two 343.2px section cards with the 16px Figma gap.
    final Finder cards = find.byType(AppSectionCard);
    expect(cards, findsNWidgets(2));
    final Rect createCard = tester.getRect(cards.at(0));
    final Rect joinCard = tester.getRect(cards.at(1));
    debugPrint('onboarding cards: $createCard $joinCard');
    expect(createCard.left, closeTo(modal.left + 32.8, 1));
    expect(createCard.width, closeTo(343.2, 1));
    expect(joinCard.left - createCard.right, closeTo(16, 0.5));
    expect(createCard.height, closeTo(joinCard.height, 0.5));

    // Content from the Figma frame.
    expect(find.text('Налаштуйте домогосподарство'), findsOneWidget);
    expect(
      find.text(
        'Створіть новий простір або приєднайтеся до родини за запрошенням.',
      ),
      findsOneWidget,
    );
    expect(find.text('АДМІНІСТРАТОР'), findsOneWidget);
    expect(find.text('ЧЛЕН РОДИНИ'), findsOneWidget);
    expect(find.text('Створити домогосподарство'), findsOneWidget);
    expect(find.text('Приєднатися до наявного'), findsOneWidget);
    expect(find.text('Назва домогосподарства'), findsOneWidget);
    expect(find.text('Код або посилання'), findsOneWidget);

    // 40px fields and full-width 40px buttons per the design.
    final Finder fields = find.byType(CustomTextField);
    expect(fields, findsNWidgets(2));
    for (int i = 0; i < 2; i++) {
      final Finder input = find.descendant(
        of: fields.at(i),
        matching: find.byType(TextField),
      );
      expect(tester.getSize(input).height, 40);
      expect(tester.getSize(fields.at(i)).width, closeTo(301.6, 1));
    }

    final Finder createButton = find.widgetWithText(AppButton, 'Створити');
    final Finder joinButton = find.widgetWithText(AppButton, 'Приєднатися');
    expect(createButton, findsOneWidget);
    expect(joinButton, findsOneWidget);
    expect(tester.getSize(createButton).height, 40);
    expect(tester.getSize(createButton).width, closeTo(301.6, 1));

    // Both actions are disabled until their field has a value.
    expect(tester.widget<AppButton>(createButton).onPressed, isNull);
    expect(tester.widget<AppButton>(joinButton).onPressed, isNull);

    await tester.enterText(
      find.descendant(of: cards.at(0), matching: find.byType(TextField)),
      'Сім’я Тестових',
    );
    await tester.pump();
    expect(tester.widget<AppButton>(createButton).onPressed, isNotNull);
    expect(tester.widget<AppButton>(joinButton).onPressed, isNull);

    await tester.tap(createButton);
    await tester.pumpAndSettle();

    expect(find.byType(AppModal), findsNothing);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(
      tester.widget<AppSidebar>(find.byType(AppSidebar)).householdName,
      'Сім’я Тестових',
    );
  });

  testWidgets('registration opens household onboarding', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: RegisterScreen(authRepository: _FakeAuthRepository())),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HouseholdOnboardingScreen), findsNothing);

    // Fill the four fields: name, email, password, confirmation.
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Марія Данилюк');
    await tester.enterText(fields.at(1), 'maria@test.ua');
    await tester.enterText(fields.at(2), 'password123');
    await tester.enterText(fields.at(3), 'password123');

    final Finder register = find.widgetWithText(
      CustomButton,
      'Зареєструватись',
    );
    await tester.ensureVisible(register);
    await tester.tap(register);
    await tester.pumpAndSettle();

    expect(find.byType(HouseholdOnboardingScreen), findsOneWidget);
    expect(find.byType(AppModal), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('household onboarding stacks the sections on narrow screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(700, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MaterialApp(home: HouseholdOnboardingScreen()),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final Rect modal = tester.getRect(find.byType(AppModal));
    debugPrint('narrow onboarding modal: $modal');
    expect(modal.width, 700 - 32);

    final Finder cards = find.byType(AppSectionCard);
    final Rect first = tester.getRect(cards.at(0));
    final Rect second = tester.getRect(cards.at(1));
    debugPrint('narrow cards: $first $second');
    expect(first.width, closeTo(second.width, 0.5));
    expect(second.left, closeTo(first.left, 0.5));
    expect(second.top - first.bottom, closeTo(16, 0.5));
  });
}
