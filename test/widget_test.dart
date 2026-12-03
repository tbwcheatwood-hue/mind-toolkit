import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mind_toolkit/core/database/app_database.dart';
import 'package:mind_toolkit/core/database/database_provider.dart';
import 'package:mind_toolkit/main.dart';

void main() {
  testWidgets('MindToolkitApp renders initial Diary screen and welcome dialog',
      (WidgetTester tester) async {
    final db = AppDatabase(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          recentDiaryEntriesProvider.overrideWith((_) => Stream.value(const [])),
          allDiaryEntriesProvider.overrideWith((_) => Stream.value(const [])),
        ],
        child: const MindToolkitApp(),
      ),
    );

    // Let Drift's async getMeta('disclaimer_accepted') resolve on the real event loop.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Welcome to Mind Toolkit'), findsOneWidget);
    await tester.tap(find.text('Got It'));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('30-Second Diary Card'), findsOneWidget);

    await tester.runAsync(() => db.close());
  });
}
