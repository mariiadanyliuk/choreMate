import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:chores_organizer/bloc/tasks_cubit.dart';
import 'package:chores_organizer/core/widgets/task_card.dart';
import 'package:chores_organizer/features/categories/categories_screen.dart';
import 'package:chores_organizer/features/history/history_screen.dart';
import 'package:chores_organizer/repositories/preferences_repository.dart';
import 'package:chores_organizer/repositories/task_repository.dart';

void main() {
  late PreferencesRepository preferences;
  late TasksCubit cubit;

  setUp(() {
    preferences = PreferencesRepository();
    cubit = TasksCubit(
      repository: TaskRepository(preferences: preferences),
      preferences: preferences,
    );
  });

  tearDown(() => cubit.close());

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.binding.setSurfaceSize(const Size(1512, 982));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      RepositoryProvider<PreferencesRepository>.value(
        value: preferences,
        child: BlocProvider<TasksCubit>.value(
          value: cubit,
          child: MaterialApp(home: screen),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('renaming and restyling a category keeps its chores', (
    WidgetTester tester,
  ) async {
    await pump(tester, const CategoriesScreen());

    await tester.tap(find.byTooltip('Редагувати категорію').first);
    await tester.pumpAndSettle();
    expect(find.text('Редагування категорії'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Кухня 2');
    // Pick a new icon from the Figma grid instead of the old emoji field.
    await tester.tap(find.text('🧹'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Зберегти'));
    await tester.pumpAndSettle();

    expect(find.text('Кухня 2'), findsOneWidget);
    expect(find.text('🧹'), findsOneWidget);
    expect(
      cubit.state.tasks.where((TaskData task) => task.category.name == 'Кухня'),
      isEmpty,
    );
    expect(
      cubit.state.tasks
          .where((TaskData task) => task.category.name == 'Кухня 2')
          .length,
      2,
    );
  });

  testWidgets('category changes survive leaving and reopening the screen', (
    WidgetTester tester,
  ) async {
    await pump(tester, const CategoriesScreen());

    await tester.tap(find.byTooltip('Редагувати категорію').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Кухня 2');
    await tester.tap(find.text('Зберегти'));
    await tester.pumpAndSettle();

    // A fresh screen instance restores the persisted configuration.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpAndSettle();
    await pump(tester, const CategoriesScreen());

    expect(find.text('Кухня 2'), findsOneWidget);
    expect(find.text('Кухня'), findsNothing);
    expect(find.text('2 активних'), findsNWidgets(3));
  });

  testWidgets('category delete confirmation matches the task delete dialog', (
    WidgetTester tester,
  ) async {
    await pump(tester, const CategoriesScreen());

    await tester.tap(find.byTooltip('Видалити категорію').first);
    await tester.pumpAndSettle();

    expect(find.text('Підтвердження видалення'), findsOneWidget);
    expect(
      find.textContaining(
        'Ви впевнені, що хочете видалити',
        findRichText: true,
      ),
      findsOneWidget,
    );
    expect(find.text('Скасувати'), findsOneWidget);
    expect(find.text('Видалити'), findsOneWidget);

    await tester.tap(find.text('Скасувати'));
    await tester.pumpAndSettle();
    expect(find.text('Кухня'), findsOneWidget);
  });

  testWidgets('category dialog picks icons from the Figma grid', (
    WidgetTester tester,
  ) async {
    await pump(tester, const CategoriesScreen());

    await tester.tap(find.text('+ Нова категорія'));
    await tester.pumpAndSettle();

    expect(find.text('Іконка'), findsOneWidget);
    for (final String emoji in <String>['🍳', '🧹', '🐾']) {
      expect(find.text(emoji), findsWidgets);
    }

    await tester.tap(find.text('🧹'));
    await tester.pumpAndSettle();
    // The preview card and the selected grid tile both show the icon.
    expect(find.text('🧹'), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).first, 'Прибирання');
    await tester.enterText(find.byType(TextField).last, 'Щотижневе прибирання');
    await tester.tap(find.text('Зберегти'));
    await tester.pumpAndSettle();

    expect(find.text('Прибирання'), findsOneWidget);
    expect(find.text('🧹'), findsOneWidget);
  });

  testWidgets('history uses the task-form date and time picker', (
    WidgetTester tester,
  ) async {
    await pump(tester, const HistoryScreen());

    await tester.tap(find.byTooltip('Оберіть дату').first);
    await tester.pumpAndSettle();

    expect(find.text('Оберіть початкову дату'), findsOneWidget);
    expect(find.text('Година'), findsOneWidget);
    expect(find.text('Хвилина'), findsOneWidget);
    expect(find.text('Обрати'), findsOneWidget);
  });
}
