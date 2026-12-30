import 'dart:convert';
import 'dart:isolate';

import 'dart:math';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';

import '../../../domain/cloud_rules.dart';
import '../../security/key_vault.dart';
import '../sealed_box.dart';
import '../snapshot.dart';
import 'cloud_api.dart';
import 'cloud_config.dart';

part 'cloud_pin.dart';

/// What this phone knows about its cloud backup. Kept in the key vault, because
/// it holds the token of the sign-in.
final class CloudState {
  const CloudState({
    required this.session,
    this.every = CloudEvery.day,
    this.startedAt,
    this.tookOtherAt,
    this.lastId,
    this.tryingId,
    this.lastAt,
    this.checkedAt,
    this.lastCount = 0,
    this.lastPrint,
    this.pause,
    this.guard = const CloudGuard(),
  });

  factory CloudState.fromStored(Object? stored) {
    final map = stored! as Map<String, Object?>;
    return CloudState(
      session: CloudSession(
        uid: map['uid']! as String,
        email: map['email']! as String,
        refreshToken: map['refresh']! as String,
      ),
      every: CloudEvery.values.asNameMap()[map['every']] ?? CloudEvery.day,
      startedAt: DateTime.tryParse('${map['startedAt']}')?.toLocal(),
      tookOtherAt: switch (map['tookOther']) {
        // Until 1.5.2 it was not kept when. Then every undo asks.
        true => DateTime(9999),
        final String at => DateTime.tryParse(at)?.toLocal(),
        _ => null,
      },
      lastId: map['lastId'] as String?,
      tryingId: map['tryingId'] as String?,
      lastAt: DateTime.tryParse('${map['lastAt']}')?.toLocal(),
      checkedAt: DateTime.tryParse('${map['checkedAt']}')?.toLocal(),
      lastCount: map['lastCount'] as int? ?? 0,
      lastPrint: map['lastPrint'] as String?,
      pause: CloudPause.values.asNameMap()[map['pause']],
      guard: CloudGuard.fromStored(map['guard']),
    );
  }

  final CloudSession session;
  final CloudEvery every;

  /// When the password was given on this phone. Stays when the key is lost, so
  /// that nobody goes on believing in a backup that is no longer made.
  final DateTime? startedAt;

  /// When this phone last took over a backup of another phone. Undoing that
  /// restore, or one before it, brings back the question which of the two to
  /// keep.
  final DateTime? tookOtherAt;

  /// The latest backup in the cloud that this phone made or knows of. A later
  /// one came from another phone.
  final String? lastId;

  /// A backup that was sent, but maybe never confirmed. If it did arrive, it is
  /// this phone's own.
  final String? tryingId;

  final DateTime? lastAt;

  /// When it was last certain that the latest backup has everything. Later than
  /// [lastAt] when nothing had changed.
  final DateTime? checkedAt;

  final int lastCount;

  /// Tells whether anything has changed since.
  final String? lastPrint;

  /// Why no more backups are made until the user has decided.
  final CloudPause? pause;

  /// How the backup opens, and what others did about that.
  final CloudGuard guard;

  CloudState change({
    CloudSession? session,
    CloudEvery? every,
    DateTime? startedAt,
    String? tryingId,
    DateTime? checkedAt,
    CloudPause? Function()? pause,
    CloudGuard? guard,
  }) => CloudState(
    session: session ?? this.session,
    every: every ?? this.every,
    startedAt: startedAt ?? this.startedAt,
    tookOtherAt: tookOtherAt,
    lastId: lastId,
    tryingId: tryingId ?? this.tryingId,
    lastAt: lastAt,
    checkedAt: checkedAt ?? this.checkedAt,
    lastCount: lastCount,
    lastPrint: lastPrint,
    pause: pause == null ? this.pause : pause(),
    guard: guard ?? this.guard,
  );

  /// After [id] became the latest backup. Without [print] what is on this phone
  /// is something else, and still has to be saved.
  CloudState after({
    required String id,
    required DateTime? at,
    required int count,
    required String? print,
    DateTime? Function()? tookOtherAt,
  }) => CloudState(
    session: session,
    every: every,
    startedAt: startedAt,
    tookOtherAt: tookOtherAt == null ? this.tookOtherAt : tookOtherAt(),
    lastId: id,
    lastAt: at,
    checkedAt: print == null ? null : DateTime.now(),
    lastCount: count,
    lastPrint: print,
    guard: guard,
  );

  /// Still signed in, but as if there had never been a backup.
  CloudState startOver({CloudSession? session}) => CloudState(
    session: session ?? this.session,
    every: every,
    startedAt: startedAt,
  );

  Map<String, Object?> toStored() => {
    'uid': session.uid,
    'email': session.email,
    'refresh': session.refreshToken,
    'every': every.name,
    'startedAt': startedAt?.toUtc().toIso8601String(),
    'tookOther': tookOtherAt?.toUtc().toIso8601String(),
    'lastId': lastId,
    'tryingId': tryingId,
    'lastAt': lastAt?.toUtc().toIso8601String(),
    'checkedAt': checkedAt?.toUtc().toIso8601String(),
    'lastCount': lastCount,
    'lastPrint': lastPrint,
    'pause': pause?.name,
    'guard': guard.toStored(),
  };
}

/// One backup in the cloud. What is known without opening it is little: when it
/// was saved, and how large it is.
final class CloudCopy {
  const CloudCopy({
    required this.id,
    required this.madeAt,
    required this.savedAt,
    required this.months,
    required this.entries,
    required this.record,
  });

  final String id;

  /// By the clock of the phone that made it. Encrypted, so nobody can show an
  /// old backup as a new one.
  final DateTime madeAt;

  /// By Google's clock, which puts backups of several phones in order.
  final DateTime savedAt;
  final int months;
  final int entries;
  final CloudRecord record;
}

/// A backup was not made, because the user has to decide first.
final class CloudPausedException implements Exception {
  const CloudPausedException(this.pause);

  final CloudPause pause;
}

/// Encrypted backups in Firestore.
///
/// Everything is encrypted with a random key before it leaves the phone. That
/// key is stored next to the backups, itself encrypted with a password only the
/// user knows. So whoever runs the database cannot read anything, and a new
/// phone needs the Google account and the password.
///
/// With a PIN instead, the database hands out the key for the right one. That is
/// in cloud_pin.dart.
class CloudBackup {
  CloudBackup(CloudConfig config, this._vault, {required this.cost}) {
    _api = CloudApi(
      config,
      onSession: (session) async {
        final state = await this.state();
        if (state?.session.uid == session.uid) {
          await keepState(state!.change(session: session));
        }
      },
    );
  }

  static const stateName = 'cloud';
  static const keyName = 'cloud_key';

  /// Below the largest record that Firestore takes.
  static const _partSize = 900 * 1024;
  static const _mostParts = 8;

  late final CloudApi _api;
  final KeyVault _vault;
  final PasswordCost cost;

  /// An answer to a lock that may still be open for it.
  _Answer? _given;

  /// The key that a phone got after a forgotten PIN, until its user has said that
  /// the backups are theirs.
  Uint8List? _found;

  // On this phone

  Future<CloudState?> state() async {
    final stored = await _stored(stateName);
    if (stored == null) return null;
    try {
      return CloudState.fromStored(jsonDecode(utf8.decode(stored)));
    } on Object {
      return null;
    }
  }

  /// Whether there was a sign-in that this phone can no longer read.
  Future<bool> isLost() async =>
      await state() == null && (await _vault.names()).contains(stateName);

  /// What can never be read again is the same as nothing: signing in and the
  /// password bring it back.
  Future<Uint8List?> _stored(String name) async {
    try {
      return await _vault.read(name);
    } on KeyVaultException catch (e) {
      if (e.problem == KeyVaultProblem.unavailable) rethrow;
      return null;
    }
  }

  Future<void> keepState(CloudState state) => _vault.put(
    stateName,
    Uint8List.fromList(utf8.encode(jsonEncode(state.toStored()))),
  );

  /// Whether the backups can be opened on this phone.
  Future<bool> hasKey() async => (await _stored(keyName))?.length == 40;

  Future<({String id, Uint8List key})> _key() async {
    final stored = await _stored(keyName);
    if (stored == null || stored.length != 40) {
      throw const CannotOpenException();
    }
    return (
      id: _hex(Uint8List.sublistView(stored, 0, 8)),
      key: Uint8List.sublistView(stored, 8),
    );
  }

  Future<CloudState> _stateNow() async =>
      await state() ?? (throw const CloudException(CloudProblem.signInAgain));

  /// Forgets the backup on this phone. Everything in the cloud stays.
  Future<void> turnOff() async {
    _api.forget();
    _given = null;
    _found = null;
    await _vault.delete(stateName);
    await _vault.delete(keyName);
    await _vault.delete(_noteName);
    await _vault.delete(_ticketName);
  }

  // The account

  String _account(CloudSession s) => 'users/${s.uid}';
  String _slot(CloudSession s, int slot) => 'users/${s.uid}/slots/$slot';
  String _part(CloudSession s, int slot, int part) =>
      '${_slot(s, slot)}/parts/$part';

  /// Signs in and says whether there is a password or PIN for this account
  /// already. While this phone has a key, another account is refused: choosing the
  /// wrong one by mistake would lose it.
  ///
  /// With [onlySame] it is refused in any case.
  Future<bool> signIn(String googleIdToken, {bool onlySame = false}) async {
    final session = await _api.signIn(googleIdToken);
    final before = await state();
    final isSame = before?.session.uid == session.uid;
    // The same person gets a new number after everything was deleted.
    if (!isSame &&
        before != null &&
        before.session.email != session.email &&
        (onlySame || await hasKey())) {
      await _leaveUnused(session);
      _api.forget();
      throw const CloudException(CloudProblem.otherAccount);
    }
    if (isSame) {
      await keepState(before!.change(session: session));
    } else {
      _given = null;
      _found = null;
      await _vault.delete(keyName);
      await _vault.delete(_noteName);
      await _vault.delete(_ticketName);
      await keepState(
        before != null && before.session.email == session.email
            ? before.startOver(session: session)
            : CloudState(session: session),
      );
    }
    final hasPassword = await this.hasPassword();
    // While a lock is being repaired there is no account for a moment.
    if (!hasPassword && !await isRepairing()) await _vault.delete(keyName);
    return hasPassword;
  }

  /// Signing in alone makes an account at Firebase. It goes again, but never when
  /// it has a backup: nobody could reach that one any more.
  Future<void> _leaveUnused(CloudSession session) async {
    try {
      final [account] = await _api.read(session, [_account(session)]);
      if (!account.exists) await _api.deleteAccount(session);
    } on CloudException catch (_) {
      // What is left is an entry without a backup.
    }
  }

  /// Whether a password or PIN was chosen for this account, on any phone.
  Future<bool> hasPassword() async {
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    return account.exists;
  }

  /// Makes the key of a new account. False when another phone was quicker: its
  /// password is then the right one.
  Future<bool> create(String password) async {
    await settle();
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    if (account.exists) {
      if (!await hasKey()) return false;
      // A PIN had arrived after all, but this was chosen since.
      await changePassword(password);
      return true;
    }
    final id = _random(8);
    final key = _random(32);
    try {
      await _api.commit(session, [
        CloudWrite.set(
          _account(session),
          await _sealedKey(id, key, password),
          expected: account,
        ),
      ]);
    } on CloudException catch (e) {
      // The answer can get lost although it was written.
      if (e.problem != CloudProblem.offline &&
          e.problem != CloudProblem.refused &&
          e.problem != CloudProblem.changedElsewhere) {
        rethrow;
      }
      final [now] = await _api.read(session, [_account(session)]);
      if (now.fields?['key'] != _hex(id)) {
        if (now.exists) return false;
        rethrow;
      }
    }
    // A phone that leaves the page without a backup removes the account at
    // Firebase, maybe just now. The old token would go on working for up to an
    // hour, for a backup that nobody can sign in to. A new one tells.
    _api.forget();
    try {
      await _api.read(session, [_account(session)]);
    } on CloudException catch (e) {
      if (e.problem == CloudProblem.signInAgain) rethrow;
      // No connection. The next request asks for a new token first.
    }
    await _keepKey(Uint8List.fromList([...id, ...key]), lock: '');
    return true;
  }

  /// Turns the backup on. [lock] is the name of the PIN that opens it, and empty
  /// for a password.
  Future<void> _keepKey(Uint8List key, {required String lock}) async {
    _found = null;
    await _vault.put(keyName, key);
    await keepState(
      (await _stateNow()).change(
        startedAt: DateTime.now(),
        guard: CloudGuard(lock: lock),
      ),
    );
  }

  Future<Map<String, Object>> _sealedKey(
    Uint8List id,
    Uint8List key,
    String password,
  ) async => {
    'format': 1,
    'key': _hex(id),
    'box': await SealedBox.sealWithPassword(
      Uint8List.fromList([...id, ...key]),
      password,
      cost: cost,
    ),
    'savedAt': serverTime,
  };

  /// Gets the key with the password. Throws [CannotOpenException] when it is
  /// not the right one.
  Future<void> unlock(String password) async {
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    final fields = account.fields;
    if (fields == null) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    _checkFormat(fields);
    // Another phone has chosen a PIN meanwhile.
    if (fields['format'] == 2) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    final opened = await SealedBox.openWithPassword(
      fields['box']! as Uint8List,
      password,
    );
    if (opened.length != 40 ||
        _hex(Uint8List.sublistView(opened, 0, 8)) != fields['key']) {
      throw const NotABackupException();
    }
    await _keepKey(opened, lock: '');
  }

  /// Another password for the same key, also in place of a PIN. All backups stay
  /// readable.
  Future<void> changePassword(String password) async {
    await settle();
    final session = (await _stateNow()).session;
    final (:id, :key) = await _key();
    final [account] = await _api.read(session, [_account(session)]);
    if (account.fields?['key'] != id) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    _checkFormat(account.fields!);
    await _changeAccount(
      session,
      account,
      await _sealedKey(_bytes(id), key, password),
      proof: await PinLock.proofOf(key),
      unsure: CloudProblem.unsurePassword,
    );
    await _vault.delete(_noteName);
    await _know('');
  }

  /// Sends [writes], which can only count once, and says nothing before it is
  /// certain whether they do: writing down the wrong password or PIN would lose
  /// the backup. [counts] tells by the record at [path].
  Future<void> _step(
    CloudSession session,
    List<CloudWrite> writes, {
    required String path,
    required bool Function(CloudRecord record) counts,
    required CloudProblem unsure,
  }) async {
    for (final isAgain in [false, true]) {
      try {
        await _api.commit(session, writes);
        return;
      } on CloudException catch (e) {
        final isRefused =
            e.problem == CloudProblem.refused ||
            e.problem == CloudProblem.changedElsewhere;
        final isLost =
            e.problem == CloudProblem.offline ||
            e.problem == CloudProblem.temporary;
        // Not taken at all, such as when Google wants a new sign-in.
        if (!isAgain && !isRefused && !isLost) rethrow;
        try {
          final [now] = await _api.read(session, [path]);
          if (counts(now)) return;
        } on CloudException {
          if (isAgain || isLost) throw CloudException(unsure);
          rethrow;
        }
        // Then a first one that got lost comes too late as well.
        if (isRefused) rethrow;
        // It can still be on its way and arrive later. It is only taken once, so
        // sending it again settles that.
      }
    }
    throw CloudException(unsure);
  }

  /// Removes every backup, the key and the account at Firebase.
  Future<void> deleteEverything() async {
    final session = (await _stateNow()).session;
    for (var round = 0; ; round++) {
      final [account] = await _api.read(session, [_account(session)]);
      final lock = account.fields?['lock'] as String?;
      final ends = lock == null
          ? const <CloudWrite>[]
          : _endOf(session, lock, await _numberOf(session, lock));
      try {
        // Every place, also an empty one: another phone may be filling it just
        // now.
        await _api.commit(session, [
          for (var slot = 0; slot < cloudSlots; slot++) ...[
            for (var part = 0; part < _mostParts; part++)
              CloudWrite.delete(_part(session, slot, part)),
            CloudWrite.delete(_slot(session, slot)),
          ],
          CloudWrite.delete(_account(session)),
          ...ends,
        ]);
        break;
      } on CloudException catch (e) {
        // Somebody gave an answer or chose a PIN in between.
        if (e.problem != CloudProblem.refused || round == 2) rethrow;
      }
    }
    // It holds the name and address. Failing here keeps the sign-in, and all of
    // this can be done again.
    await _api.deleteAccount(session);
    await turnOff();
  }

  /// Signs out of an account that was not used for a backup, and leaves nothing
  /// of it at Firebase.
  Future<void> leave() async {
    try {
      // Asked again: another phone may have begun one just now.
      if (!await hasPassword()) {
        await _api.deleteAccount((await _stateNow()).session);
      }
    } on CloudException catch (_) {
      // What is left is an entry without a backup.
    }
    await turnOff();
  }

  // Backups

  Future<(CloudRecord, List<CloudRecord>)> _look(CloudSession session) async {
    final [account, ...slots] = await _api.read(session, [
      _account(session),
      for (var slot = 0; slot < cloudSlots; slot++) _slot(session, slot),
    ]);
    return (account, slots);
  }

  static DateTime? _timeOf(CloudRecord slot) =>
      slot.fields?['savedAt'] as DateTime?;

  static CloudRecord? _newest(List<CloudRecord> slots) {
    CloudRecord? newest;
    for (final slot in slots) {
      final time = _timeOf(slot);
      if (time != null && (newest == null || time.isAfter(_timeOf(newest)!))) {
        newest = slot;
      }
    }
    return newest;
  }

  /// Every backup, newest first. One that this key does not open is left out:
  /// it cannot be restored here.
  Future<List<CloudCopy>> list() async {
    final session = (await _stateNow()).session;
    final (:id, :key) = await _key();
    return _opened(session, id, key);
  }

  Future<List<CloudCopy>> _opened(
    CloudSession session,
    String id,
    Uint8List key,
  ) async {
    final (_, slots) = await _look(session);
    final copies = <CloudCopy>[];
    for (final slot in slots) {
      final fields = slot.fields;
      if (fields == null || fields['key'] != id) continue;
      try {
        final about = jsonDecode(
          utf8.decode(
            await SealedBox.openWithKey(
              fields['about']! as Uint8List,
              key,
              about: {'about': fields['id']},
            ),
          ),
        );
        copies.add(
          CloudCopy(
            id: fields['id']! as String,
            madeAt: DateTime.parse(about['made'] as String).toLocal(),
            savedAt: _timeOf(slot)!,
            months: about['months'] as int,
            entries: about['entries'] as int,
            record: slot,
          ),
        );
      } on Object {
        continue;
      }
    }
    return copies..sort((a, b) => b.savedAt.compareTo(a.savedAt));
  }

  /// Not on the main isolate: years of entries would make the app stutter.
  static Future<(Uint8List, String)> _pack(Snapshot snapshot) => Isolate.run(
    () async => (snapshot.toBytes(), await snapshot.fingerprint()),
  );

  /// Saves [snapshot], or with [onlyIfChanged] makes sure that the latest backup
  /// is still there. Throws [CloudPausedException] when the user has to decide
  /// first, unless [isConfirmed].
  Future<CloudState> save(
    Snapshot snapshot, {
    bool isConfirmed = false,
    bool onlyIfChanged = false,
  }) async {
    // Without an account it would look as if the backup had been deleted.
    if (await isRepairing()) await settle();
    var state = await _stateNow();
    final session = state.session;
    final (id: keyId, :key) = await _key();
    final (bytes, print) = await _pack(snapshot);

    final (account, slots) = await _look(session);
    final count = snapshot.size;
    await _notice(session, account);
    if (account.fields?['key'] != keyId) {
      // Deleted, or started again on another phone with another key. Nothing
      // may be written that this account's password does not open.
      await _pause(CloudPause.deleted);
    }
    final newest = _newest(slots);
    final newestId = newest?.fields?['id'] as String?;
    if (newestId != null &&
        newestId == state.tryingId &&
        newestId != state.lastId) {
      // It did arrive. What exactly was in it is no longer known.
      state = (await _stateNow()).after(
        id: newestId,
        at: _timeOf(newest!)!.toLocal(),
        count: state.lastCount,
        print: null,
      );
      await keepState(state);
    }
    // A question that was asked stays until it is answered.
    final pause = state.pause == CloudPause.otherPhone
        ? CloudPause.otherPhone
        : pauseFor(
            lastId: state.lastId,
            newestId: newestId,
            lastCount: state.lastCount,
            count: count,
          );
    if (pause != null && !isConfirmed) await _pause(pause);
    if (onlyIfChanged && newestId != null && print == state.lastPrint) {
      final next = (await _stateNow()).change(checkedAt: DateTime.now());
      await keepState(next);
      return next;
    }

    final id = _hex(_random(8));
    final sealed = await SealedBox.sealWithKey(
      bytes,
      key,
      about: {'backup': id},
    );
    final parts = (sealed.length + _partSize - 1) ~/ _partSize;
    if (parts > _mostParts) throw const CloudException(CloudProblem.tooLarge);
    final about = await SealedBox.sealWithKey(
      Uint8List.fromList(
        utf8.encode(
          jsonEncode({
            'made': snapshot.createdAt.toUtc().toIso8601String(),
            'months': snapshot.months,
            'entries': snapshot.entries,
          }),
        ),
      ),
      key,
      about: {'about': id},
    );
    final slot = slotForNext([for (final slot in slots) _timeOf(slot)]);
    final before = slots[slot].fields?['parts'] as int? ?? 0;
    await keepState((await _stateNow()).change(tryingId: id));

    try {
      // All at once: a backup is either there completely or not at all.
      await _api.commit(session, [
        CloudWrite.set(_slot(session, slot), {
          'id': id,
          'key': keyId,
          'parts': parts,
          'size': sealed.length,
          'about': about,
          'savedAt': serverTime,
        }, expected: slots[slot]),
        for (var part = 0; part < parts; part++)
          CloudWrite.set(_part(session, slot, part), {
            'id': id,
            'data': Uint8List.sublistView(
              sealed,
              part * _partSize,
              min((part + 1) * _partSize, sealed.length),
            ),
          }),
        for (var part = parts; part < before; part++)
          CloudWrite.delete(_part(session, slot, part)),
      ]);
    } on CloudException catch (e) {
      if (e.problem != CloudProblem.offline) rethrow;
      // The answer can get lost although everything was written.
      final [now] = await _api.read(session, [_slot(session, slot)]);
      if (now.fields?['id'] != id) rethrow;
    }
    final next = (await _stateNow()).after(
      id: id,
      at: DateTime.now(),
      count: count,
      print: print,
      // The user has chosen what is on this phone.
      tookOtherAt: isConfirmed ? () => null : null,
    );
    await keepState(next);
    return next;
  }

  Future<Never> _pause(CloudPause pause) async {
    await wait(pause);
    throw CloudPausedException(pause);
  }

  /// Makes no more backups until the user has decided.
  Future<void> wait(CloudPause pause) async =>
      keepState((await _stateNow()).change(pause: () => pause));

  /// Forgets a key that opens nothing any more, but stays signed in.
  Future<void> forgetKey() async {
    final state = await _stateNow();
    // The account can be gone as well, and a token that is still valid would
    // then write to a place that nobody can sign in to any more.
    _api.forget();
    await _vault.delete(keyName);
    await _vault.delete(_noteName);
    await keepState(state.startOver());
  }

  /// Downloads and opens a backup. Nothing on the phone changes.
  Future<Snapshot> load(CloudCopy copy) async {
    final session = (await _stateNow()).session;
    final (id: _, :key) = await _key();
    final count = copy.record.fields!['parts']! as int;
    if (count < 1 || count > _mostParts) throw const NotABackupException();
    final parts = await _api.read(session, [
      for (var part = 0; part < count; part++)
        '${copy.record.path}/parts/$part',
    ], isLarge: true);
    final sealed = BytesBuilder(copy: false);
    for (final part in parts) {
      // Replaced by a newer backup since the list was read.
      if (part.fields?['id'] != copy.id) {
        throw const CloudException(CloudProblem.changedElsewhere);
      }
      sealed.add(part.fields!['data']! as Uint8List);
    }
    return Snapshot.unpacked(
      await SealedBox.openWithKey(
        sealed.takeBytes(),
        key,
        about: {'backup': copy.id},
      ),
    );
  }

  /// Goes on after [copy] was restored. [seen] is the list it was chosen from,
  /// and [print] and [count] tell what is on this phone now. [canUndo] is false
  /// when there was nothing before.
  Future<void> goOnFrom(
    CloudCopy copy, {
    required List<CloudCopy> seen,
    required String print,
    required int count,
    required bool canUndo,
  }) async {
    final state = await _stateNow();
    final lastId = state.lastId;
    // This phone may have made one itself while the user was looking.
    final isOwnLater =
        lastId != null && !seen.any((other) => other.id == lastId);
    final latest = seen.first;
    await keepState(
      state.after(
        id: isOwnLater ? lastId : latest.id,
        at: isOwnLater ? state.lastAt : latest.madeAt,
        count: count,
        // After an older one, what is here now still has to be saved.
        print: !isOwnLater && copy.id == latest.id ? print : null,
        tookOtherAt: () => !canUndo
            ? null
            : state.pause == CloudPause.otherPhone ||
                  (!isOwnLater && lastId != latest.id)
            ? DateTime.now()
            : state.tookOtherAt,
      ),
    );
  }

  /// After the restore of [restoredAt] was undone. [count] tells what is on this
  /// phone now.
  ///
  /// Says whether the user has to choose between this phone and another. When it
  /// is done once more, after a backup that was still going on, [mustAsk] is what
  /// it said the first time.
  Future<bool> goBack({
    required int count,
    required DateTime restoredAt,
    bool mustAsk = false,
  }) async {
    final state = await this.state();
    final lastId = state?.lastId;
    if (state == null || lastId == null) return false;
    final tookOtherAt = state.tookOtherAt;
    final isFromOther =
        mustAsk || (tookOtherAt != null && !restoredAt.isAfter(tookOtherAt));
    final next = state.after(
      id: lastId,
      at: state.lastAt,
      count: count,
      print: null,
      tookOtherAt: isFromOther ? () => null : null,
    );
    await keepState(
      isFromOther
          ? next.change(pause: () => CloudPause.otherPhone)
          : next.change(pause: () => state.pause),
    );
    return isFromOther;
  }

  void close() => _api.close();

  static void _checkFormat(Map<String, Object?> account) {
    if ((account['format'] as int? ?? 0) > 2) {
      throw const NewerBackupException();
    }
  }

  static Uint8List _random(int length) {
    final random = Random.secure();
    return Uint8List.fromList([
      for (var i = 0; i < length; i++) random.nextInt(256),
    ]);
  }

  static String _hex(List<int> bytes) =>
      [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

  static Uint8List _bytes(String hex) => Uint8List.fromList([
    for (var i = 0; i < hex.length; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ]);
}
