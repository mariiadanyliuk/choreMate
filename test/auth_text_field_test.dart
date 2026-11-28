import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

import 'package:chores_organizer/features/auth/auth_brand_panel.dart';
import 'package:chores_organizer/features/auth/auth_text_field.dart';
import 'package:chores_organizer/features/auth/check_email_screen.dart';
import 'package:chores_organizer/features/auth/forgot_password_screen.dart';
import 'package:chores_organizer/features/auth/login_screen.dart';
import 'package:chores_organizer/features/auth/register_screen.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  Future<void> expectFigmaFields(
    WidgetTester tester,
    Widget screen,
    int count,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: screen));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final Finder fields = find.byType(AuthTextField);
    expect(fields, findsNWidgets(count));
    for (int i = 0; i < count; i++) {
      final Finder input = find.descendant(
        of: fields.at(i),
        matching: find.byType(TextField),
      );
      expect(tester.getSize(input).height, 40);
      expect(tester.getSize(fields.at(i)).width, 384);
      if (i > 0) {
        expect(
          tester.getRect(fields.at(i)).top -
              tester.getRect(fields.at(i - 1)).bottom,
          authFieldGap,
        );
      }
    }
  }

  testWidgets('login fields match the Figma auth field metrics', (
    tester,
  ) async {
    await expectFigmaFields(tester, const LoginScreen(), 2);
  });

  testWidgets('signup fields match the Figma auth field metrics', (
    tester,
  ) async {
    await expectFigmaFields(tester, const RegisterScreen(), 4);
  });

  testWidgets('restore password field matches the Figma auth field metrics', (
    tester,
  ) async {
    await expectFigmaFields(tester, const ForgotPassScreen(), 1);
  });

  testWidgets('all auth screens show the same brand panel as login', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1512, 982);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(AuthBrandPanel), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: RegisterScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(AuthBrandPanel), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const MaterialApp(home: ForgotPassScreen()));
    await tester.pumpAndSettle();
    expect(find.byType(AuthBrandPanel), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      const MaterialApp(home: CheckEmailScreen(email: 'maria@home.ua')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AuthBrandPanel), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
