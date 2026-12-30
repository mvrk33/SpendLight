/// Which cloud backup may be replaced, and when one must not be made without
/// asking. No network in here.
library;

import 'lock_rules.dart';

/// There are four places. Two hold the latest backups and two hold older ones.
const cloudSlots = 4;

/// An older backup is only given up for one that is at least this much later.
const _archiveEvery = Duration(days: 14);

/// The place for the next backup. [savedAt] has the time of what is in each
/// place, or null when it is empty.
///
/// The latest backup is never replaced, so an upload that breaks off can only
/// ever cost an older one. The one before it is kept as an archive when the
/// newest archive is two weeks older, and the oldest archive makes room.
int slotForNext(List<DateTime?> savedAt) {
  assert(savedAt.length == cloudSlots);
  final empty = savedAt.indexOf(null);
  if (empty >= 0) return empty;
  final byAge = [for (var i = 0; i < cloudSlots; i++) i]
    ..sort((a, b) => savedAt[b]!.compareTo(savedAt[a]!));
  final [_, second, third, oldest] = byAge;
  final isWorthKeeping =
      savedAt[second]!.difference(savedAt[third]!) >= _archiveEvery;
  return isWorthKeeping ? oldest : second;
}

/// Why a backup waits for the user.
enum CloudPause {
  /// Far fewer records than last time, such as after a mishap.
  shrunk,

  /// The latest backup came from another phone.
  otherPhone,

  /// What this phone had saved is no longer there.
  deleted,
}

/// Less than half of a number of records that is not tiny.
bool hasShrunk({required int before, required int now}) =>
    before >= 20 && now * 2 < before;

CloudPause? pauseFor({
  required String? lastId,
  required String? newestId,
  required int lastCount,
  required int count,
}) {
  if (newestId == null) return lastId == null ? null : CloudPause.deleted;
  if (newestId != lastId) return CloudPause.otherPhone;
  return hasShrunk(before: lastCount, now: count) ? CloudPause.shrunk : null;
}

/// How often a backup is made by itself while the app is in use.
enum CloudEvery { never, day, week }

bool isBackupDue(
  CloudEvery every, {
  required DateTime? last,
  required DateTime now,
}) {
  if (every == CloudEvery.never) return false;
  if (last == null || last.isAfter(now)) return true;
  return now.difference(last) >=
      Duration(days: every == CloudEvery.day ? 1 : 7);
}

/// Whoever has the encrypted backup can try passwords for as long as they like,
/// so it has to be better than a PIN.
bool isGoodBackupPassword(String password) =>
    password.length >= 10 &&
    password.runes.toSet().length >= 5 &&
    !RegExp(r'^[0-9\s./-]*$').hasMatch(password);

/// How long a phone without the PIN has to wait for a new one, so that the phones
/// with the backup have time to stop that. The rules of the database count it.
const pinResetWait = Duration(days: 3);

/// So many wrong PINs shut the backup for [pinPause], and [mostPinTries] for good.
const pinTriesADay = 10;
const mostPinTries = 30;
const pinPause = Duration(days: 1);

/// How long the database keeps the lock open for whoever gave the right PIN.
const pinOpenFor = Duration(minutes: 2);

/// PINs that many people choose. Somebody with the Google account has thirty
/// guesses, which are few for any other PIN and enough for these.
bool isEasyBackupPin(String pin) {
  final half = pin.length ~/ 2;
  final pairs = [
    for (var i = 0; i < pin.length; i += 2) pin.substring(i, i + 2),
  ];
  return isEasyPin(pin) ||
      // 1987 and 2027.
      (pin.length == 4 && RegExp('^(19|20)').hasMatch(pin)) ||
      // 123123, 121212 and 112233.
      pin.substring(0, half) == pin.substring(half) ||
      pairs.toSet().length == 1 ||
      pairs.every((pair) => pair[0] == pair[1]) ||
      // 1221.
      pin == pin.split('').reversed.join() ||
      // Lines of the keys, and what is on many lists.
      const {
        '1379',
        '1397',
        '7410',
        '7890',
        '1230',
        '147258',
        '159753',
        '789456',
        '123654',
        '102030',
      }.contains(pin);
}

/// Whether backups have failed for so long that the user should know. After a
/// long time that is so even if nothing went wrong, such as when the app is
/// always closed again at once.
bool isBackupLate(
  CloudEvery every, {
  required DateTime? last,
  required DateTime now,
  required bool hasFailed,
}) {
  if (every == CloudEvery.never || last == null) return false;
  final days = switch ((every, hasFailed)) {
    (CloudEvery.day, true) => 3,
    (CloudEvery.day, false) => 14,
    (_, true) => 14,
    (_, false) => 30,
  };
  return now.difference(last) >= Duration(days: days);
}
