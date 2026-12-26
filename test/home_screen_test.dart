import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:samay360/app/app.dart';
import 'package:samay360/app/app_settings.dart';
import 'package:samay360/core/day.dart';
import 'package:samay360/data/database/app_database.dart';
import 'package:samay360/data/database/settings_repository.dart';
import 'package:samay360/data/database/task_repository.dart';
import 'package:samay360/features/home/home_controller.dart';
import 'package:samay360/features/shell/app_shell.dart';
import 'package:samay360/l10n/app_strings.dart';

void main() {
  late AppDatabase database;
  late HomeController controller;
  late AppSettings settings;
  final en = AppStrings.forLanguage('en');

  setUp(() {
    database = AppDatabase.inMemory();
    controller = HomeController(TaskRepository(database))..load();
    settings = AppSettings(SettingsRepository(database));
  });
  tearDown(() {
    controller.dispose();
    settings.dispose();
    database.close();
  });

  String today() => dayKey(controller.now);

  Future<void> pumpApp(
    WidgetTester tester, {
    String language = 'en',
    ThemeMode theme = ThemeMode.light,
    Size size = const Size(420, 1600),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      Samay360App(
        locale: Locale(language),
        themeMode: theme,
        home: AppShell(controller: controller, settings: settings),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder nav(int item) => find.byKey(Key('nav-$item'));

  for (final language in AppSettings.languageCodes) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets('every page renders in $language, ${theme.name}', (
        tester,
      ) async {
        controller.add(title: 'Sample', dueDate: today());
        await pumpApp(tester, language: language, theme: theme);
        final strings = AppStrings.forLanguage(language);
        expect(find.text(strings.todaysTasks), findsOneWidget);

        for (final item in [1, 3, 4, 0]) {
          await tap(tester, nav(item));
          expect(tester.takeException(), isNull);
        }
      });
    }
  }

  testWidgets('fits a narrow screen with large text', (tester) async {
    controller.add(
      title: 'A long task title that has to wrap onto several lines',
      dueDate: today(),
      dueTime: '09:30',
      isImportant: true,
    );
    await pumpApp(
      tester,
      language: 'mr',
      size: const Size(360, 1600),
      textScale: 1.5,
    );
    for (final item in [1, 3, 4]) {
      await tap(tester, nav(item));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('uses a side rail on a wide screen', (tester) async {
    await pumpApp(tester, size: const Size(1200, 900));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('adds a task from the Add button and validates it', (
    tester,
  ) async {
    await pumpApp(tester);

    await tap(tester, nav(2));
    await tap(tester, find.byKey(const Key('task-save')));
    expect(find.text(en.titleRequired), findsOneWidget);

    await tester.enterText(find.byKey(const Key('task-title')), 'Buy milk');
    await tap(tester, find.byKey(const Key('task-save')));

    expect(find.text('Buy milk'), findsOneWidget);
    expect(controller.tasks.single.dueDate, today());
  });

  testWidgets('edits a task by tapping it', (tester) async {
    controller.add(title: 'Old title', dueDate: today());
    await pumpApp(tester);

    await tap(tester, find.text('Old title'));
    expect(find.text(en.editTask), findsOneWidget);
    await tester.enterText(find.byKey(const Key('task-title')), 'New title');
    await tap(tester, find.byKey(const Key('task-save')));

    expect(find.text('New title'), findsOneWidget);
    expect(find.text('Old title'), findsNothing);
  });

  testWidgets('completes, deletes and restores a task', (tester) async {
    controller.add(title: 'Walk', dueDate: today());
    await pumpApp(tester);

    await tap(tester, find.byType(Checkbox));
    expect(controller.tasks.single.isCompleted, isTrue);

    await tap(tester, find.byTooltip(en.delete));
    expect(controller.tasks, isEmpty);

    await tap(tester, find.text(en.undo));
    expect(controller.tasks.single.title, 'Walk');
  });

  testWidgets('saves the name and shows it in the greeting', (tester) async {
    await pumpApp(tester);

    await tap(tester, nav(4));
    await tap(tester, find.byKey(const Key('edit-name')));
    await tester.enterText(find.byKey(const Key('name-field')), 'Asha');
    await tap(tester, find.byKey(const Key('name-save')));
    await tap(tester, nav(0));

    expect(find.textContaining(', Asha'), findsOneWidget);
  });
}
