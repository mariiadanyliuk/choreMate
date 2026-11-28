import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/core/constants/app_colors.dart';
import 'package:chores_organizer/core/navigation/app_destinations.dart';
import 'package:chores_organizer/core/widgets/app_avatar_editor.dart';
import 'package:chores_organizer/core/widgets/app_choice_button.dart';
import 'package:chores_organizer/core/widgets/app_danger_zone_card.dart';
import 'package:chores_organizer/core/widgets/app_page_header.dart';
import 'package:chores_organizer/core/widgets/app_panel_card.dart';
import 'package:chores_organizer/core/widgets/app_sidebar.dart';
import 'package:chores_organizer/core/widgets/app_top_bar.dart';
import 'package:chores_organizer/core/widgets/custom_text_field.dart';
import 'package:chores_organizer/core/widgets/user_avatar.dart';
import 'package:chores_organizer/features/dashboard/dashboard_screen.dart';
import 'package:chores_organizer/features/profile/profile_screen.dart';
import 'package:chores_organizer/repositories/auth_repository.dart';

/// Password change always succeeds, so the success path can be asserted.
class _FakeAuthRepository extends AuthRepository {
  @override
  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
  }) async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('profile desktop layout matches Figma metrics', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    // Sidebar is 260 wide; the page header fills the remaining width.
    final Rect sidebar = tester.getRect(find.byType(AppSidebar));
    debugPrint('profile sidebar: $sidebar');
    expect(sidebar.width, 260);
    expect(sidebar.height, 982);

    final Rect header = tester.getRect(find.byType(AppPageHeader));
    debugPrint('profile header: $header');
    expect(header.left, 260);
    expect(header.width, 1252);
    expect(header.height, closeTo(80.8, 0.5));

    // Content is a centred 672px column with 24px page padding, 24px below the
    // header — the same rhythm as the household screen.
    final Finder firstCardFinder = find.byType(AppPanelCard).first;
    final Rect firstCard = tester.getRect(firstCardFinder);
    debugPrint('first profile card: $firstCard');
    expect(firstCard.left, 550);
    expect(firstCard.width, 672);
    expect(firstCard.top, closeTo(header.bottom + 24, 1));

    // Four settings cards: photo, personal info, password, danger zone.
    expect(find.byType(AppPanelCard), findsNWidgets(4));
    expect(find.text('Фото профілю'), findsOneWidget);
    expect(find.text('Особиста інформація'), findsOneWidget);
    expect(find.text('Зміна пароля'), findsOneWidget);
    expect(find.text('Керування акаунтом'), findsOneWidget);
    expect(find.byType(AppAvatarEditor), findsOneWidget);
    expect(
      find.text('Завантажте фото, щоб учасники могли вас впізнати'),
      findsOneWidget,
    );

    // 40px labelled inputs and the two 40px language buttons.
    final Finder fields = find.byType(CustomTextField);
    expect(fields, findsNWidgets(4));
    for (int i = 0; i < 4; i++) {
      final Finder input = find.descendant(
        of: fields.at(i),
        matching: find.byType(TextField),
      );
      expect(tester.getSize(input).height, 40);
    }
    expect(tester.getSize(fields.at(0)).width, closeTo(622.4, 1));

    final Finder languageButtons = find.byType(AppChoiceButton);
    expect(languageButtons, findsNWidgets(2));
    expect(tester.getSize(languageButtons.at(0)).height, 40);
    expect(tester.getSize(languageButtons.at(1)).height, 40);

    expect(
      tester.widget<AppChoiceButton>(languageButtons.at(0)).selected,
      isTrue,
    );
    await tester.tap(languageButtons.at(1));
    await tester.pump();
    expect(
      tester.widget<AppChoiceButton>(languageButtons.at(0)).selected,
      isFalse,
    );
    expect(
      tester.widget<AppChoiceButton>(languageButtons.at(1)).selected,
      isTrue,
    );

    // Actions from the Figma frame.
    expect(find.text('Завантажити фото'), findsOneWidget);
    expect(find.text('Видалити'), findsOneWidget);
    expect(find.text('Зберегти зміни'), findsOneWidget);
    expect(find.text('Змінити пароль'), findsOneWidget);

    // The danger zone offers a single action: signing out of the account.
    final Finder dangerZone = find.byType(AppDangerZoneCard);
    expect(dangerZone, findsOneWidget);
    expect(
      find.descendant(of: dangerZone, matching: find.text('Вийти з акаунта')),
      findsOneWidget,
    );
    expect(find.text('Вийти з усіх пристроїв'), findsNothing);
    expect(find.text('Видалити акаунт'), findsNothing);
    expect(
      find.text('Завершити поточний сеанс і вийти з акаунта'),
      findsOneWidget,
    );
    final AppPanelCard dangerPanel = tester.widget<AppPanelCard>(
      find.descendant(of: dangerZone, matching: find.byType(AppPanelCard)),
    );
    expect(dangerPanel.titleColor, AppColors.dangerHeading);
    expect(dangerPanel.borderColor, AppColors.dangerBorder);

    // The selected sidebar item is «Профіль».
    expect(
      tester.widget<AppSidebar>(find.byType(AppSidebar)).selectedIndex,
      AppDestination.profile,
    );
  });

  testWidgets('dashboard sidebar opens the profile screen', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Профіль'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
    expect(
      tester.widget<AppSidebar>(find.byType(AppSidebar)).selectedIndex,
      AppDestination.profile,
    );
  });

  testWidgets('dashboard avatar opens the profile screen', (tester) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byType(AppTopBar),
        matching: find.byType(UserAvatar),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets('dashboard sidebar user card opens the profile screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Марія Данилюк'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets('dashboard drawer closes before opening the profile', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(AppSidebar), findsOneWidget);

    await tester.tap(find.text('Профіль'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    // The drawer is gone and the dashboard was replaced by the profile.
    expect(find.byType(AppSidebar), findsNothing);
    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);
  });

  testWidgets(
    'profile narrow layout uses the drawer and returns to dashboard',
    (tester) async {
      tester.view.physicalSize = const Size(800, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(AppSidebar), findsNothing);
      expect(find.byIcon(Icons.menu_rounded), findsOneWidget);

      // The centred column is capped at 672px and fits the narrow content area.
      final Rect card = tester.getRect(find.byType(AppPanelCard).first);
      debugPrint('narrow profile card: $card');
      expect(card.left, 64);
      expect(card.width, 672);

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pumpAndSettle();
      expect(find.byType(AppSidebar), findsOneWidget);

      await tester.tap(find.text('Дашборд'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(ProfileScreen), findsNothing);
    },
  );

  testWidgets('password fields are not flagged invalid after a change', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: ProfileScreen(authRepository: _FakeAuthRepository())),
    );
    await tester.pumpAndSettle();

    final Finder fields = find.byType(CustomTextField);
    final Finder currentInput = find.descendant(
      of: fields.at(2),
      matching: find.byType(TextField),
    );
    final Finder newInput = find.descendant(
      of: fields.at(3),
      matching: find.byType(TextField),
    );

    await tester.enterText(currentInput, 'oldpass123');
    await tester.enterText(newInput, 'newpass123');
    await tester.pump();

    await tester.tap(find.text('Змінити пароль'));
    await tester.pumpAndSettle();

    // Successful change clears the fields...
    expect(tester.widget<TextField>(currentInput).controller?.text, isEmpty);
    expect(tester.widget<TextField>(newInput).controller?.text, isEmpty);
    // ...but they must not be highlighted as required/invalid.
    expect(find.text('Це поле обов’язкове'), findsNothing);
    expect(find.text('Введіть пароль'), findsNothing);
  });

  testWidgets('profile fits a phone width without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: ProfileScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(AppSidebar), findsNothing);

    final Rect card = tester.getRect(find.byType(AppPanelCard).first);
    debugPrint('phone profile card: $card');
    expect(card.left, 24);
    expect(card.width, 390 - 48);
  });
}
