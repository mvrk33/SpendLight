import 'package:flutter_test/flutter_test.dart';
import 'package:spendlight/domain/cloud_rules.dart';

void main() {
  test('the latest backup is never replaced, and old ones stay around', () {
    final slots = List<DateTime?>.filled(cloudSlots, null);
    var now = DateTime(2027);
    for (var day = 0; day < 400; day++) {
      final next = slotForNext(slots);
      final latest = slots.nonNulls.fold<DateTime?>(
        null,
        (a, b) => a == null || b.isAfter(a) ? b : a,
      );
      if (latest != null) expect(slots[next], isNot(latest), reason: '$day');
      slots[next] = now;
      if (day > 60) {
        final ages = [for (final at in slots) now.difference(at!).inDays]
          ..sort();
        expect(ages.take(2), [0, 1], reason: 'day $day: $ages');
        expect(ages[2], inInclusiveRange(2, 16), reason: 'day $day: $ages');
        expect(ages[3], inInclusiveRange(14, 32), reason: 'day $day: $ages');
      }
      now = now.add(const Duration(days: 1));
    }
  });

  test('empty places come first', () {
    expect(slotForNext([DateTime(2027), null, null, null]), 1);
    expect(slotForNext([null, null, null, null]), 0);
  });

  test('waits for the user when something is odd', () {
    CloudPause? pause({
      String? last = 'a',
      String? newest = 'a',
      int before = 100,
      int now = 100,
    }) =>
        pauseFor(lastId: last, newestId: newest, lastCount: before, count: now);
    expect(pause(), isNull);
    expect(pause(last: null, newest: null), isNull);
    expect(pause(newest: null), CloudPause.deleted);
    expect(pause(newest: 'b'), CloudPause.otherPhone);
    expect(pause(last: null), CloudPause.otherPhone);
    expect(pause(now: 49), CloudPause.shrunk);
    expect(pause(now: 50), isNull);
    expect(pause(before: 10, now: 0), isNull);
  });

  test('is due after a day or a week, also when the clock was wrong', () {
    final now = DateTime(2027, 4, 12, 9);
    bool due(CloudEvery every, DateTime? last) =>
        isBackupDue(every, last: last, now: now);
    expect(due(CloudEvery.never, null), isFalse);
    expect(due(CloudEvery.day, null), isTrue);
    expect(due(CloudEvery.day, DateTime(2027, 4, 11, 10)), isFalse);
    expect(due(CloudEvery.day, DateTime(2027, 4, 11, 9)), isTrue);
    expect(due(CloudEvery.week, DateTime(2027, 4, 6)), isFalse);
    expect(due(CloudEvery.week, DateTime(2028)), isTrue);
  });

  test('a backup password is better than a PIN', () {
    for (final weak in [
      '',
      'short',
      '1234567890',
      '12-04-2027 1',
      'aaaaaaaaaaaa',
    ]) {
      expect(isGoodBackupPassword(weak), isFalse, reason: weak);
    }
    for (final good in [
      'seven quiet lamps',
      'mazha2027peyyum',
      'మంచి రహస్య పదం',
    ]) {
      expect(isGoodBackupPassword(good), isTrue, reason: good);
    }
  });

  test('says so when backups have not worked for long', () {
    final now = DateTime(2027, 4, 30);
    bool late(CloudEvery every, int days, {bool hasFailed = false}) =>
        isBackupLate(
          every,
          last: now.subtract(Duration(days: days)),
          now: now,
          hasFailed: hasFailed,
        );
    expect(late(CloudEvery.day, 2, hasFailed: true), isFalse);
    expect(late(CloudEvery.day, 3, hasFailed: true), isTrue);
    expect(late(CloudEvery.day, 13), isFalse);
    expect(late(CloudEvery.day, 14), isTrue);
    expect(late(CloudEvery.week, 13, hasFailed: true), isFalse);
    expect(late(CloudEvery.week, 30), isTrue);
    expect(late(CloudEvery.never, 900, hasFailed: true), isFalse);
  });
}
