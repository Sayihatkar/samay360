import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:samay360/app/app.dart';
import 'package:samay360/app/app_settings.dart';
import 'package:samay360/core/day.dart';
import 'package:samay360/data/database/app_database.dart';
import 'package:samay360/data/database/settings_repository.dart';
import 'package:samay360/data/database/task_repository.dart';
import 'package:samay360/features/home/home_controller.dart';
import 'package:samay360/features/reminders/reminder_coordinator.dart';
import 'package:samay360/features/shell/app_shell.dart';
import 'package:samay360/l10n/app_strings.dart';

import 'fake_reminder_gateway.dart';

void main() {
  final en = AppStrings.forLanguage('en');
  final clock = DateTime(2026, 12, 26, 10);
  late AppDatabase database;
  late HomeController controller;
  late AppSettings settings;

  setUp(() {
    database = AppDatabase.inMemory();
    controller = HomeController(TaskRepository(database, clock: () => clock))
      ..load();
    settings = AppSettings(SettingsRepository(database))..setLanguageCode('en');
  });
  tearDown(() {
    controller.dispose();
    settings.dispose();
    database.close();
  });

  Future<ReminderCoordinator> pumpApp(
    WidgetTester tester,
    FakeReminderGateway gateway,
  ) async {
    tester.view.physicalSize = const Size(420, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final reminders = ReminderCoordinator(
      gateway: gateway,
      controller: controller,
      settings: settings,
    );
    addTearDown(reminders.dispose);
    await reminders.start();
    await tester.pumpWidget(
      Samay360App(
        locale: const Locale('en'),
        home: AppShell(
          controller: controller,
          settings: settings,
          reminders: reminders,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return reminders;
  }

  void addTimedTask() => controller.add(
    title: 'Medicine',
    dueDate: dayKey(clock),
    dueTime: '12:00',
  );

  testWidgets('a new timed task is scheduled', (tester) async {
    final gateway = FakeReminderGateway();
    await pumpApp(tester, gateway);

    addTimedTask();
    await tester.pumpAndSettle();

    expect(gateway.scheduled.values.single.title, 'Medicine');
  });

  testWidgets('explains, then offers settings after a refusal', (tester) async {
    final gateway = FakeReminderGateway(notifications: false);
    await pumpApp(tester, gateway);

    addTimedTask();
    await tester.pumpAndSettle();
    expect(find.text(en.allowNotificationsTitle), findsOneWidget);

    await tester.tap(find.byKey(const Key('permission-continue')));
    await tester.pumpAndSettle();
    expect(gateway.requests, 1);
    expect(find.text(en.openSettingsBody), findsOneWidget);

    await tester.tap(find.byKey(const Key('permission-continue')));
    await tester.pumpAndSettle();
    expect(gateway.settingsOpened, 1);
    expect(find.byKey(const Key('reminders-off')), findsOneWidget);
  });

  testWidgets('the warning disappears once access is given', (tester) async {
    final gateway = FakeReminderGateway(notifications: false);
    final reminders = await pumpApp(tester, gateway);
    addTimedTask();
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.notNow));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('reminders-off')), findsOneWidget);

    gateway.notifications = true;
    await reminders.refresh();
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('reminders-off')), findsNothing);
  });
}
