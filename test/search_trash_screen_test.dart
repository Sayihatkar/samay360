import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:samay360/app/app.dart';
import 'package:samay360/data/database/app_database.dart';
import 'package:samay360/data/database/task_repository.dart';
import 'package:samay360/features/home/home_controller.dart';
import 'package:samay360/features/search/search_screen.dart';
import 'package:samay360/features/trash/trash_screen.dart';
import 'package:samay360/l10n/app_strings.dart';

void main() {
  final en = AppStrings.forLanguage('en');
  late AppDatabase database;
  late HomeController controller;

  setUp(() {
    database = AppDatabase.inMemory();
    controller = HomeController(TaskRepository(database))..load();
    controller.add(title: 'Walk', dueDate: '2030-01-01');
    controller.add(title: 'Read', dueDate: '2030-01-02');
  });
  tearDown(() {
    controller.dispose();
    database.close();
  });

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      Samay360App(locale: const Locale('en'), home: screen),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('search narrows the list as you type', (tester) async {
    await pump(tester, SearchScreen(controller: controller));

    await tester.enterText(find.byKey(const Key('search-field')), 'wal');
    await tester.pumpAndSettle();
    expect(find.text('Walk'), findsOneWidget);
    expect(find.text('Read'), findsNothing);

    await tester.enterText(find.byKey(const Key('search-field')), 'xyz');
    await tester.pumpAndSettle();
    expect(find.text(en.noResults), findsOneWidget);
  });

  testWidgets('the bin asks before deleting for ever', (tester) async {
    controller.delete(controller.tasks.first);
    await pump(tester, TrashScreen(controller: controller));

    await tester.tap(find.byTooltip(en.deleteForever));
    await tester.pumpAndSettle();
    await tester.tap(find.text(en.cancel));
    await tester.pumpAndSettle();
    expect(controller.deletedTasks(), hasLength(1));

    await tester.tap(find.byTooltip(en.deleteForever));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete')));
    await tester.pumpAndSettle();
    expect(controller.deletedTasks(), isEmpty);
    expect(find.text(en.recycleBinEmpty), findsOneWidget);
  });
}
