import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/data/db/database_home.dart';
import 'package:spendlight/data/stores/ledger_store.dart';
import 'package:spendlight/domain/calendar.dart';
import 'package:spendlight/state/providers.dart';
import 'package:spendlight/state/suggestions.dart';

import '../app/pump_app.dart';

class _Open extends OpenResultNotifier {
  _Open(this.opened);

  final DatabaseOpened opened;

  @override
  Future<OpenResult> build() async => opened;

  void show(OpenResult result) => state = AsyncData(result);
}

/// The history while the app is opened, locked and unlocked. Like in the app,
/// pages are only there while the database is open.
void main() {
  testWidgets('is read after the first frame and gone after locking', (
    tester,
  ) async {
    final db = memoryDatabase();
    addTearDown(db.close);
    await LedgerStore(db).addEntry(
      amount: 2000,
      day: testToday,
      calendar: MonthCalendar(const StartDay(1)),
      note: 'Chai',
    );
    final opened = DatabaseOpened(db, isNew: false);
    final frames = <(bool, int?)>[];
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [openResultProvider.overrideWith(() => _Open(opened))],
        child: Consumer(
          builder: (context, ref, _) =>
              ref.watch(openResultProvider).value is! DatabaseOpened
              ? const SizedBox()
              : Consumer(
                  builder: (context, ref, _) {
                    final history = ref.watch(historyProvider).value;
                    frames.add((
                      ref.watch(firstFrameProvider).hasValue,
                      history?.newestFirst.length,
                    ));
                    return const SizedBox();
                  },
                ),
        ),
      ),
    );
    final container = ProviderScope.containerOf(
      tester.element(find.byType(Consumer).first),
    );
    final open = container.read(openResultProvider.notifier) as _Open;
    await tester.pumpAndSettle();
    expect(frames.first, (false, null));
    expect(frames.last, (true, 1));
    expect(container.read(historyProvider.exists), isTrue);

    open.show(const DatabaseLocked());
    await tester.pumpAndSettle();
    expect(container.read(historyProvider.exists), isFalse);

    frames.clear();
    open.show(opened);
    await tester.pumpAndSettle();
    expect(frames.first, (false, null));
    expect(frames.last, (true, 1));
  });
}
