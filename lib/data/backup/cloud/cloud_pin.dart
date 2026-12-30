part of 'cloud_backup.dart';

/// How the backup of an account opens.
enum CloudOpens {
  /// There is no backup yet.
  nothing,
  password,
  pin,

  /// In a way that only a newer version of the app knows.
  newer,
}

final class CloudWay {
  const CloudWay(this.opens, {this.digits = 0, this.reset = const PinReset()});

  final CloudOpens opens;

  /// How many the PIN has.
  final int digits;
  final PinReset reset;
}

/// What became of the wish for a new PIN without the old one.
enum PinResetState {
  /// Nobody waits for one.
  none,

  /// This phone does.
  waiting,

  /// A phone with the backup has stopped the wish of this one.
  stopped,

  /// Another phone waits.
  other,

  /// This phone did, until another one asked as well.
  replaced,

  /// Somebody has chosen a new PIN since this phone asked.
  over,
}

final class PinReset {
  const PinReset([this.state = PinResetState.none, this.askedAt, this.readAt]);

  final PinResetState state;
  final DateTime? askedAt;

  /// By the same clock as [askedAt], which is that of the server.
  final DateTime? readAt;

  DateTime? get dueAt => askedAt?.add(pinResetWait);

  bool get isDue =>
      state == PinResetState.waiting &&
      askedAt != null &&
      readAt != null &&
      !readAt!.isBefore(dueAt!);
}

/// What came of a PIN that was entered.
sealed class PinAnswer {
  const PinAnswer();
}

final class RightPin extends PinAnswer {
  const RightPin();
}

final class WrongPin extends PinAnswer {
  const WrongPin(this.left);

  /// Tries before the backup shuts for a day.
  final int left;
}

/// Too many wrong ones for today.
final class ShutPin extends PinAnswer {
  const ShutPin(this.wait);

  final Duration wait;
}

/// Too many wrong ones for good. Only a new PIN helps.
final class UsedUpPin extends PinAnswer {
  const UsedUpPin();
}

/// The lock is probably open for another phone, or for this one before it was
/// started again. Nothing was counted.
final class BusyPin extends PinAnswer {
  const BusyPin(this.wait);

  final Duration wait;
}

/// Whether a PIN that was set on this phone has opened the backup since.
enum PinCheck {
  good,

  /// It could not be tried yet.
  waiting,

  /// It did not, and the password before counts again. Said until the user has
  /// seen it.
  undone,

  /// It did not, and there is no way back.
  failed,
}

/// What this phone knows about how the backup opens.
final class CloudGuard {
  const CloudGuard({
    this.lock,
    this.other,
    this.wishAt,
    this.tries = 0,
    this.reset = const PinReset(),
  });

  factory CloudGuard.fromStored(Object? stored) {
    if (stored is! Map) return const CloudGuard();
    DateTime? time(String name) => DateTime.tryParse('${stored[name]}');
    return CloudGuard(
      lock: stored['lock'] as String?,
      other: stored['other'] as String?,
      wishAt: time('wishAt'),
      tries: stored['tries'] as int? ?? 0,
      reset: PinReset(
        PinResetState.values.asNameMap()[stored['reset']] ?? PinResetState.none,
        time('askedAt'),
        time('readAt'),
      ),
    );
  }

  /// The name of the PIN that opens the backup, and empty for a password. Null
  /// until this version of the app has looked, and then it was a password.
  final String? lock;

  /// The same, when it is not what this phone knows. Another phone of the user
  /// has changed it, or somebody else with the Google account.
  final String? other;

  /// When another phone asked for a new PIN, which nobody has stopped yet.
  final DateTime? wishAt;

  /// Wrong PINs since the last right one.
  final int tries;

  /// The wish of this phone, while it does not have the key.
  final PinReset reset;

  bool get hasPin => (lock ?? '').isNotEmpty;

  /// Whether the wish of this phone needs its user: it was answered, one way or
  /// another.
  bool isAnswered(DateTime now) => switch (reset.state) {
    PinResetState.none || PinResetState.other => false,
    PinResetState.waiting => !now.isBefore(reset.dueAt ?? now),
    _ => true,
  };

  Map<String, Object?> toStored() => {
    'lock': lock,
    'other': other,
    'wishAt': wishAt?.toUtc().toIso8601String(),
    'tries': tries,
    'reset': reset.state.name,
    'askedAt': reset.askedAt?.toUtc().toIso8601String(),
    'readAt': reset.readAt?.toUtc().toIso8601String(),
  };
}

/// One PIN, as it lies in the database. See "With a PIN" in docs/cloud.md.
final class PinLock {
  const PinLock({
    required this.id,
    required this.key,
    required this.salt,
    required this.check,
    required this.cost,
    required this.digits,
  });

  final String id;

  /// The key of the backups, with its name in front.
  final Uint8List key;
  final Uint8List salt;

  /// What Argon2id makes of the PIN. The PIN can be worked out from it.
  final Uint8List check;
  final PasswordCost cost;
  final int digits;

  static Future<PinLock> make(
    String pin,
    Uint8List key,
    PasswordCost cost,
  ) async {
    final salt = CloudBackup._random(16);
    return PinLock(
      id: CloudBackup._hex(CloudBackup._random(8)),
      key: key,
      salt: salt,
      check: await checkOf(pin, salt, cost),
      cost: cost,
      digits: pin.length,
    );
  }

  /// The same PIN in a lock of its own.
  PinLock again() => PinLock(
    id: CloudBackup._hex(CloudBackup._random(8)),
    key: key,
    salt: salt,
    check: check,
    cost: cost,
    digits: digits,
  );

  static Future<Uint8List> checkOf(
    String pin,
    Uint8List salt,
    PasswordCost cost,
  ) {
    final PasswordCost(:memoryKib, :passes) = cost;
    return Isolate.run(
      () async => Uint8List.fromList(
        await (await Argon2id(
              memory: memoryKib,
              iterations: passes,
              parallelism: 1,
              hashLength: 32,
            ).deriveKey(secretKey: SecretKey(utf8.encode(pin)), nonce: salt))
            .extractBytes(),
      ),
    );
  }

  /// Shows that whoever changes the lock has [key], here without its name.
  static Future<String> proofOf(List<int> key) async => CloudBackup._hex(
    (await Hmac.sha256().calculateMac(
      utf8.encode('spendlight backup proof'),
      secretKey: SecretKey(key),
    )).bytes,
  );

  Future<String> get proof => proofOf(Uint8List.sublistView(key, 8));

  Map<String, Object> get account => {
    'format': 2,
    'key': CloudBackup._hex(Uint8List.sublistView(key, 0, 8)),
    'lock': id,
    'salt': salt,
    'memory': cost.memoryKib,
    'passes': cost.passes,
    'digits': digits,
    'savedAt': serverTime,
  };
}

/// What the phone has to remember until a new PIN is checked. It holds the key and
/// what the PIN can be worked out from, so it lies in the key vault and goes as
/// soon as the check was good.
final class _Note {
  const _Note({
    required this.uid,
    required this.key,
    required this.version,
    this.lock,
    this.box,
    this.newBox,
    this.isRepair = false,
    this.isNew = false,
    this.isSecond = false,
    this.hasFailed = false,
    this.own = 0,
    this.hasOthers = false,
  });

  factory _Note.fromStored(Map<String, Object?> map) {
    Uint8List? bytes(String name) => switch (map[name]) {
      final String text => base64Decode(text),
      _ => null,
    };
    final key = bytes('key')!;
    return _Note(
      uid: map['uid']! as String,
      key: key,
      version: map['version'] as String?,
      lock: map['lock'] == null
          ? null
          : PinLock(
              id: map['lock']! as String,
              key: key,
              salt: bytes('salt')!,
              check: bytes('check')!,
              cost: PasswordCost(
                memoryKib: map['memory']! as int,
                passes: map['passes']! as int,
              ),
              digits: map['digits']! as int,
            ),
      box: bytes('box'),
      newBox: bytes('newBox'),
      isRepair: map['isRepair'] == true,
      isNew: map['isNew'] == true,
      isSecond: map['isSecond'] == true,
      hasFailed: map['hasFailed'] == true,
      own: map['own'] as int? ?? 0,
      hasOthers: map['hasOthers'] == true,
    );
  }

  final String uid;

  /// The key of the backups, with its name in front.
  final Uint8List key;

  /// What the account was when the step was made. It counts for that one only.
  final String? version;

  /// The new PIN, or null when [newBox] holds a new password.
  final PinLock? lock;

  /// The locked key of the password that was there before.
  final Uint8List? box;
  final Uint8List? newBox;

  /// Takes a lock away that somebody made without the key.
  final bool isRepair;

  /// There was no backup before.
  final bool isNew;

  /// The same PIN did not open the backup once already.
  final bool isSecond;
  final bool hasFailed;

  /// The last answer of this phone that was certainly taken.
  final int own;

  /// Whether somebody else has answered as well.
  final bool hasOthers;

  /// This phone was told that its answer [number] was taken.
  _Note after(int number) =>
      _change(own: number, hasOthers: hasOthers || number != own + 1);

  _Note failed() => _change(hasFailed: true);

  _Note _change({int? own, bool? hasFailed, bool? hasOthers}) => _Note(
    uid: uid,
    key: key,
    version: version,
    lock: lock,
    box: box,
    newBox: newBox,
    isRepair: isRepair,
    isNew: isNew,
    isSecond: isSecond,
    hasFailed: hasFailed ?? this.hasFailed,
    own: own ?? this.own,
    hasOthers: hasOthers ?? this.hasOthers,
  );

  bool isIn(CloudRecord account) => switch (lock) {
    final lock? => account.fields?['lock'] == lock.id,
    null => _isSame(account.fields?['box'], newBox!),
  };

  Map<String, Object?> toStored() => {
    'uid': uid,
    'key': base64Encode(key),
    'version': version,
    if (lock case final lock?) ...{
      'lock': lock.id,
      'salt': base64Encode(lock.salt),
      'check': base64Encode(lock.check),
      'memory': lock.cost.memoryKib,
      'passes': lock.cost.passes,
      'digits': lock.digits,
    },
    if (box case final box?) 'box': base64Encode(box),
    if (newBox case final box?) 'newBox': base64Encode(box),
    'isRepair': isRepair,
    'isNew': isNew,
    'isSecond': isSecond,
    'hasFailed': hasFailed,
    'own': own,
    'hasOthers': hasOthers,
  };
}

/// An answer that was sent. While the lock is open for it, only the same token may
/// read the key or answer again.
final class _Answer {
  _Answer(this.lock, this.number, this.given, this.token);

  final String lock;
  final int number;
  final Uint8List given;
  final CloudToken token;
  final _age = Stopwatch()..start();

  /// A little less than the server allows, for the time on the way.
  bool get isFresh => _age.elapsed < pinOpenFor - const Duration(seconds: 10);
}

bool _isSame(Object? a, Uint8List b) =>
    a is Uint8List && base64Encode(a) == base64Encode(b);

const _noteName = 'cloud_pin_note';
const _ticketName = 'cloud_pin_ticket';

/// A backup that opens with a PIN. The rules of the database guard its key, and
/// docs/cloud.md says why each step is as it is.
extension CloudPin on CloudBackup {
  String _lockPath(CloudSession s, String lock) => '${_account(s)}/locks/$lock';
  String _keyPath(CloudSession s, String lock) =>
      '${_lockPath(s, lock)}/about/key';
  String _triesPath(CloudSession s, String lock) =>
      '${_lockPath(s, lock)}/about/tries';
  String _resetPath(CloudSession s, String lock) =>
      '${_lockPath(s, lock)}/about/reset';
  String _answerPath(CloudSession s, String lock, int number) =>
      '${_lockPath(s, lock)}/answers/$number';

  // What the phone remembers

  Future<Map<String, Object?>?> _storedMap(String name) async {
    final stored = await _stored(name);
    if (stored == null) return null;
    try {
      return jsonDecode(utf8.decode(stored)) as Map<String, Object?>;
    } on Object {
      return null;
    }
  }

  Future<void> _storeMap(String name, Map<String, Object?> map) =>
      _vault.put(name, Uint8List.fromList(utf8.encode(jsonEncode(map))));

  Future<_Note?> _note() async {
    final map = await _storedMap(_noteName);
    try {
      return map == null ? null : _Note.fromStored(map);
    } on Object {
      return null;
    }
  }

  Future<void> _keepNote(_Note note) => _storeMap(_noteName, note.toStored());

  /// Whether a new PIN has opened the backup since it was set.
  Future<PinCheck> pinCheck() async => switch (await _note()) {
    null => PinCheck.good,
    _Note(hasFailed: true, box: _?) => PinCheck.undone,
    _Note(hasFailed: true) => PinCheck.failed,
    _ => PinCheck.waiting,
  };

  /// The user has seen what became of a new PIN.
  Future<void> forgetCheck() => _vault.delete(_noteName);

  /// Whether the account may be gone for the moment, and the phone has all that
  /// is needed to make it again.
  Future<bool> isRepairing() async => (await _note())?.isRepair ?? false;

  /// Whether this phone has asked for a new PIN.
  Future<bool> hasAsked() async => await _storedMap(_ticketName) != null;

  Future<void> _keepGuard(CloudGuard guard) async =>
      keepState((await _stateNow()).change(guard: guard));

  /// From now on this phone knows that [lock] is the one that opens the backup.
  Future<void> _know(String lock) => _keepGuard(CloudGuard(lock: lock));

  // What is there

  /// Whether the rules of the database know of PINs. With the old ones nothing
  /// may be offered that they would refuse.
  Future<bool> offersPin() async {
    final session = (await _stateNow()).session;
    try {
      await _api.read(session, [_triesPath(session, '0' * 16)]);
      return true;
    } on CloudException catch (e) {
      if (e.problem == CloudProblem.refused) return false;
      rethrow;
    }
  }

  /// How the backup of this account opens, and what became of a wish for a new
  /// PIN.
  Future<CloudWay> way() async {
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    final fields = account.fields;
    if (fields == null) return const CloudWay(CloudOpens.nothing);
    if (fields['format'] == 1) return const CloudWay(CloudOpens.password);
    if (fields['format'] != 2) return const CloudWay(CloudOpens.newer);
    final lock = fields['lock']! as String;
    final [record] = await _api.read(session, [_resetPath(session, lock)]);
    final reset = await _resetOf(lock, record);
    final guard = (await _stateNow()).guard;
    await _keepGuard(
      CloudGuard(
        lock: guard.lock,
        other: guard.other,
        wishAt: guard.wishAt,
        tries: guard.tries,
        reset: reset,
      ),
    );
    return CloudWay(
      CloudOpens.pin,
      digits: fields['digits']! as int,
      reset: reset,
    );
  }

  Future<PinReset> _resetOf(String lock, CloudRecord record) async {
    final fields = record.fields;
    final askedAt = fields?['askedAt'] as DateTime?;
    final readAt = record.readAt ?? DateTime.now().toUtc();
    final isStopped = fields?['stop'] != null;
    final ticket = await _storedMap(_ticketName);
    final hasOther = askedAt != null && !isStopped;
    if (ticket == null) {
      return hasOther
          ? PinReset(PinResetState.other, askedAt, readAt)
          : const PinReset();
    }
    if (ticket['lock'] != lock) return const PinReset(PinResetState.over);
    // It never arrived.
    if (fields == null) return const PinReset();
    final seal = await _sha256(base64Decode(ticket['ticket']! as String));
    if (!_isSame(fields['seal'], seal)) {
      return PinReset(
        hasOther ? PinResetState.replaced : PinResetState.none,
        askedAt,
        readAt,
      );
    }
    return PinReset(
      isStopped ? PinResetState.stopped : PinResetState.waiting,
      askedAt,
      readAt,
    );
  }

  static Future<Uint8List> _sha256(List<int> data) async =>
      Uint8List.fromList((await Sha256().hash(data)).bytes);

  static Future<Uint8List> _mixed(String word, String text, String proof) =>
      _sha256(utf8.encode('$word $text$proof'));

  /// Looks whether somebody asked for a new PIN, tried wrong ones, or changed how
  /// the backup opens.
  Future<void> watch() async {
    if (!await hasKey()) return;
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    await _notice(session, account);
  }

  Future<void> _notice(CloudSession session, CloudRecord account) async {
    final fields = account.fields;
    if (fields == null || fields['key'] != (await _key()).id) return;
    final lock = fields['lock'] as String? ?? '';
    // The phone's own new PIN, which only waits for its check.
    final isOwn = (await _note())?.lock?.id == lock;
    DateTime? wishAt;
    var tries = 0;
    if (lock.isNotEmpty) {
      final [counted, reset] = await _api.read(session, [
        _triesPath(session, lock),
        _resetPath(session, lock),
      ]);
      tries = counted.fields?['count'] as int? ?? 0;
      if (reset.fields?['stop'] == null) {
        wishAt = reset.fields?['askedAt'] as DateTime?;
      }
    }
    final known = (await _stateNow()).guard.lock;
    await _keepGuard(
      CloudGuard(
        lock: isOwn ? lock : known,
        other: isOwn || lock == (known ?? '') ? null : lock,
        wishAt: wishAt,
        tries: tries,
      ),
    );
  }

  /// The user says that the change on another phone was theirs.
  Future<void> acceptOther() async {
    final guard = (await _stateNow()).guard;
    if (guard.other case final other?) {
      await _keepGuard(
        CloudGuard(lock: other, wishAt: guard.wishAt, tries: guard.tries),
      );
    }
  }

  // Setting a PIN

  /// Makes the key of a new account, which opens with [pin]. False when another
  /// phone was quicker: its PIN or password is then the right one.
  Future<bool> createPin(String pin) async {
    await settle();
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    if (account.exists) {
      if (!await hasKey()) return false;
      // The one before had arrived after all, but this one was chosen since.
      await setPin(pin);
      return true;
    }
    final key = CloudBackup._random(40);
    try {
      await _put(session, account, key, pin);
    } on CloudException catch (e) {
      if (e.problem != CloudProblem.changedElsewhere) rethrow;
      final [now] = await _api.read(session, [_account(session)]);
      if (now.exists) return false;
      rethrow;
    }
    return true;
  }

  /// Another PIN, or one in place of a password. All backups stay readable, and
  /// the old PIN is not needed.
  Future<void> setPin(String pin) async {
    await settle();
    final session = (await _stateNow()).session;
    final key = await _wholeKey();
    final [account] = await _api.read(session, [_account(session)]);
    if (account.fields?['key'] != CloudBackup._hex(key.sublist(0, 8))) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    CloudBackup._checkFormat(account.fields!);
    await _put(session, account, key, pin);
  }

  Future<Uint8List> _wholeKey() async {
    if (_found case final found?) return found;
    final (:id, :key) = await _key();
    return Uint8List.fromList([...CloudBackup._bytes(id), ...key]);
  }

  Future<void> _put(
    CloudSession session,
    CloudRecord account,
    Uint8List key,
    String pin,
  ) async => _putNote(
    session,
    account,
    _Note(
      uid: session.uid,
      key: key,
      version: account.version,
      lock: await PinLock.make(pin, key, cost),
      box: account.fields?['box'] as Uint8List?,
      isNew: !account.exists,
    ),
  );

  Future<List<CloudWrite>> _partsOf(CloudSession session, PinLock lock) async =>
      [
        CloudWrite.set(_lockPath(session, lock.id), {
          'check': lock.check,
          'proof': await lock.proof,
        }),
        CloudWrite.set(_keyPath(session, lock.id), {'key': lock.key}),
        CloudWrite.set(_triesPath(session, lock.id), const {
          'n': 0,
          'count': 0,
          'at': serverTime,
        }),
      ];

  /// Everything of a lock. Its last answer has to go with it.
  List<CloudWrite> _endOf(CloudSession session, String lock, int number) => [
    CloudWrite.delete(_lockPath(session, lock)),
    CloudWrite.delete(_keyPath(session, lock)),
    CloudWrite.delete(_triesPath(session, lock)),
    CloudWrite.delete(_resetPath(session, lock)),
    CloudWrite.delete(_answerPath(session, lock, number)),
  ];

  Future<int> _numberOf(CloudSession session, String lock) async {
    final [tries] = await _api.read(session, [_triesPath(session, lock)]);
    return tries.fields?['n'] as int? ?? 0;
  }

  /// Kept before anything is sent: without it nobody could tell what became of
  /// the PIN when the app is closed in between.
  Future<void> _putNote(
    CloudSession session,
    CloudRecord account,
    _Note note,
  ) async {
    await _keepNote(note);
    final lock = note.lock!;
    try {
      await _changeAccount(
        session,
        account,
        lock.account,
        more: await _partsOf(session, lock),
        proof: await lock.proof,
        unsure: CloudProblem.unsurePin,
      );
    } on CloudException catch (e) {
      if (e.problem != CloudProblem.unsurePin) await _vault.delete(_noteName);
      rethrow;
    }
    await _taken(session, note);
  }

  /// Replaces how the backup opens, if the account is still as it was read. The
  /// PIN before goes, for which [proof] shows that this phone has the key.
  Future<void> _changeAccount(
    CloudSession session,
    CloudRecord account,
    Map<String, Object> fields, {
    required String proof,
    required CloudProblem unsure,
    List<CloudWrite> more = const [],
  }) async {
    final path = _account(session);
    final old = account.fields?['lock'] as String?;
    bool counts(CloudRecord now) => switch (fields['lock']) {
      final String lock => now.fields?['lock'] == lock,
      _ => _isSame(now.fields?['box'], fields['box']! as Uint8List),
    };
    for (var round = 0; round < 3; round++) {
      final number = old == null ? 0 : await _numberOf(session, old);
      try {
        await _step(
          session,
          [
            CloudWrite.set(path, {
              ...fields,
              if (old != null) 'left': await _mixed('left', old, proof),
            }, expected: account),
            ...more,
            if (old != null) ..._endOf(session, old, number),
          ],
          path: path,
          counts: counts,
          unsure: unsure,
        );
        return;
      } on CloudException catch (e) {
        if (e.problem != CloudProblem.refused) rethrow;
      }
      final [now, ...counted] = await _api.read(session, [
        path,
        if (old != null) _triesPath(session, old),
      ]);
      if (now.version != account.version) break;
      if (counted.isEmpty) throw const CloudException(CloudProblem.refused);
      // Nothing else is left that could be wrong but the proof.
      if ((counted.single.fields?['n'] ?? 0) == number) {
        throw const CloudException(CloudProblem.foreignLock);
      }
      // Somebody gave an answer in between.
    }
    throw const CloudException(CloudProblem.changedElsewhere);
  }

  /// The new lock is in force. The backup goes on, and then it is tried out.
  Future<void> _taken(CloudSession session, _Note note) async {
    if (note.isNew) {
      // See CloudBackup.create: the account at Firebase may just be gone.
      _api.forget();
      try {
        await _api.read(session, [_account(session)]);
      } on CloudException catch (e) {
        if (e.problem == CloudProblem.signInAgain) {
          await _vault.delete(_noteName);
          rethrow;
        }
      }
    }
    await _keepKey(note.key, lock: note.lock?.id ?? '');
    await _vault.delete(_ticketName);
    if (note.lock == null) return _vault.delete(_noteName);
    await _check(session, note);
  }

  /// Opens the new lock once, as a new phone would. That it could not be tried is
  /// no failure: the note stays, and it is tried again later.
  Future<void> _check(CloudSession session, _Note note) async {
    final lock = note.lock!;
    var latest = note;
    final ({Uint8List? key, PinAnswer answer, bool isTaken}) result;
    try {
      result = await _tell(
        session,
        lock.id,
        lock.check,
        onTaken: (number) => _keepNote(latest = latest.after(number)),
      );
    } on CloudException {
      return;
    }
    if (_isSame(result.key, note.key)) return _vault.delete(_noteName);
    if (result.key == null && !result.isTaken) return;

    // It took the answer and gave the wrong key or none.
    final [account, tries] = await _api.read(session, [
      _account(session),
      _triesPath(session, lock.id),
    ]);
    // Another phone has decided since.
    if (account.fields?['lock'] != lock.id) return _vault.delete(_noteName);
    if (note.box case final box?) {
      await _changeAccount(
        session,
        account,
        {
          'format': 1,
          'key': lock.account['key']!,
          'box': box,
          'savedAt': serverTime,
        },
        proof: await lock.proof,
        unsure: CloudProblem.unsurePassword,
      );
      await _know('');
      await _keepNote(latest.failed());
      throw const CloudException(CloudProblem.pinUndone);
    }
    // Then a new lock would give them thirty more guesses at the same PIN.
    final last = latest.own + (result.key == null ? 0 : 1);
    final hasOthers =
        latest.hasOthers || (tries.fields?['n'] as int? ?? 0) > last;
    if (note.isSecond || hasOthers) {
      await _keepNote(latest.failed());
      throw CloudException(
        hasOthers ? CloudProblem.pinTaken : CloudProblem.pinFailed,
      );
    }
    await _putNote(
      session,
      account,
      _Note(
        uid: note.uid,
        key: note.key,
        version: account.version,
        lock: lock.again(),
        isSecond: true,
      ),
    );
  }

  /// Goes on with a step that was not finished: nobody knew whether it had
  /// arrived, or the new PIN could not be tried yet.
  Future<void> settle() async {
    final note = await _note();
    final state = await this.state();
    if (note == null || state == null || note.hasFailed) return;
    final session = state.session;
    if (note.uid != session.uid) return _vault.delete(_noteName);
    final [account] = await _api.read(session, [_account(session)]);
    if (note.isIn(account)) {
      await _taken(session, note);
    } else if (note.isRepair) {
      await _repair(session, note, account);
    } else if (account.version == note.version) {
      // It can still arrive. The same step again is only taken once.
      await _putNote(session, account, note);
    } else {
      // Another phone has decided since.
      await _vault.delete(_noteName);
    }
  }

  // Opening it

  /// Gets the key with the PIN, as a new phone.
  Future<PinAnswer> unlockWithPin(String pin) async {
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    final fields = account.fields;
    if (fields == null || fields['format'] == 1) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    CloudBackup._checkFormat(fields);
    final lock = fields['lock']! as String;
    final memory = fields['memory']! as int;
    final passes = fields['passes']! as int;
    // A made-up account must not be able to use up the phone's memory.
    if (memory < 8 || memory > 256 * 1024 || passes < 1 || passes > 10) {
      throw const NotABackupException();
    }
    final result = await _tell(
      session,
      lock,
      await PinLock.checkOf(
        pin,
        fields['salt']! as Uint8List,
        PasswordCost(memoryKib: memory, passes: passes),
      ),
    );
    final key = result.key;
    if (key == null) return result.answer;
    _checkKey(key, fields);
    await _keepKey(key, lock: lock);
    if (await hasAsked()) {
      // The PIN came back to somebody who had asked for a new one.
      try {
        if (await _resetOf(
              lock,
              (await _api.read(session, [_resetPath(session, lock)])).single,
            )
            case PinReset(state: PinResetState.waiting)) {
          await stopWish();
        }
        await _vault.delete(_ticketName);
      } on CloudException {
        // The page then shows it like that of any other phone.
      }
    }
    return const RightPin();
  }

  static void _checkKey(Uint8List key, Map<String, Object?> account) {
    if (key.length != 40 ||
        CloudBackup._hex(Uint8List.sublistView(key, 0, 8)) != account['key']) {
      throw const NotABackupException();
    }
  }

  /// Gives an answer to a lock and reads the key, if it was the right one. Then
  /// the lock is shut again.
  ///
  /// It is only called wrong when that is certain: this phone was told that its
  /// answer was taken, and nobody has touched the lock since.
  Future<({Uint8List? key, PinAnswer answer, bool isTaken})> _tell(
    CloudSession session,
    String lock,
    Uint8List given, {
    bool isReset = false,
    Future<void> Function(int number)? onTaken,
  }) async {
    ({Uint8List? key, PinAnswer answer, bool isTaken}) right(Uint8List key) =>
        (key: key, answer: const RightPin(), isTaken: true);

    for (var round = 0; round < 3; round++) {
      final before = _given;
      final isOpen = before != null && before.lock == lock && before.isFresh;
      // Another token would have to wait until the lock has shut by itself.
      final token = isOpen ? before.token : await _api.newToken(session);
      final (number, count) = await _countOf(session, lock, token);
      if (isOpen && before.number == number && _isSame(before.given, given)) {
        final key = await _readKey(session, lock, token);
        if (key != null) {
          await _shut(session, lock, number, token);
          return right(key);
        }
      }

      final mine = number + 1;
      // One that was right and never closed is no guess, and then this is the
      // first. What is refused is not counted.
      for (final next in isReset ? [count] : {if (count != 0) 1, count + 1}) {
        final answer = _given = _Answer(lock, mine, given, token);
        try {
          await _api.commit(session, [
            CloudWrite.set(_answerPath(session, lock, mine), {
              'kind': isReset ? 'reset' : 'pin',
              'given': given,
              'signIn': token.signIn,
              'token': token.issued,
            }),
            CloudWrite.set(_triesPath(session, lock), {
              'n': mine,
              'count': next,
              'at': serverTime,
            }),
            CloudWrite.delete(_answerPath(session, lock, number)),
          ], only: token);
        } on CloudException catch (e) {
          if (e.problem == CloudProblem.refused ||
              e.problem == CloudProblem.changedElsewhere) {
            _given = isOpen ? before : null;
            continue;
          }
          if (e.problem != CloudProblem.offline &&
              e.problem != CloudProblem.temporary) {
            _given = null;
            rethrow;
          }
          // It may have been taken. If the key comes out, it was right. If not,
          // nobody knows.
          Uint8List? key;
          try {
            key = await _readKey(session, lock, token);
          } on CloudException {
            // The next try begins with this answer.
          }
          if (key == null) rethrow;
          await _shut(session, lock, mine, token);
          return right(key);
        }
        await onTaken?.call(mine);
        final key = await _readKey(session, lock, token);
        if (key != null) {
          await _shut(session, lock, mine, token);
          return right(key);
        }
        final [_, tries] = await _lockNow(session, lock, token);
        if (tries.fields?['n'] != mine ||
            _ageOf(tries) >= pinOpenFor ||
            !answer.isFresh ||
            isReset) {
          _given = null;
          throw const CloudException(CloudProblem.changedElsewhere);
        }
        _given = null;
        return (
          key: null,
          isTaken: true,
          answer: next >= mostPinTries
              ? const UsedUpPin()
              : next % pinTriesADay == 0
              ? const ShutPin(pinPause)
              : WrongPin(pinTriesADay - next % pinTriesADay),
        );
      }

      final [_, tries] = await _lockNow(session, lock, token);
      // Another phone answered in between.
      if (tries.fields?['n'] != number) continue;
      final age = _ageOf(tries);
      final PinAnswer? why;
      if (!isReset && count >= mostPinTries) {
        why = const UsedUpPin();
      } else if (!isReset &&
          count > 0 &&
          count % pinTriesADay == 0 &&
          age < pinPause) {
        why = ShutPin(pinPause - age);
      } else {
        why = age < pinOpenFor ? BusyPin(pinOpenFor - age) : null;
      }
      if (why == null) break;
      return (key: null, answer: why, isTaken: false);
    }
    throw const CloudException(CloudProblem.changedElsewhere);
  }

  Future<List<CloudRecord>> _lockNow(
    CloudSession session,
    String lock,
    CloudToken token,
  ) async {
    final records = await _api.read(session, [
      _account(session),
      _triesPath(session, lock),
    ], only: token);
    if (records.first.fields?['lock'] != lock || !records.last.exists) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    return records;
  }

  Future<(int, int)> _countOf(
    CloudSession session,
    String lock,
    CloudToken token,
  ) async {
    final [_, tries] = await _lockNow(session, lock, token);
    return (tries.fields!['n']! as int, tries.fields!['count']! as int);
  }

  /// By the clock of the server. That of the phone may be wrong.
  static Duration _ageOf(CloudRecord tries) =>
      (tries.readAt ?? DateTime.now().toUtc()).difference(
        tries.fields!['at']! as DateTime,
      );

  /// Null when it is refused. Only the reading is repeated when the connection
  /// breaks, with the same token.
  Future<Uint8List?> _readKey(
    CloudSession session,
    String lock,
    CloudToken token,
  ) async {
    for (var i = 0; ; i++) {
      try {
        final [record] = await _api.read(session, [
          _keyPath(session, lock),
        ], only: token);
        return record.fields?['key'] as Uint8List?;
      } on CloudException catch (e) {
        if (e.problem == CloudProblem.refused) return null;
        final isBroken =
            e.problem == CloudProblem.offline ||
            e.problem == CloudProblem.temporary;
        if (!isBroken || i == 2) rethrow;
        await Future<void>.delayed(const Duration(milliseconds: 400));
      }
    }
  }

  Future<void> _shut(
    CloudSession session,
    String lock,
    int number,
    CloudToken token,
  ) async {
    _given = null;
    try {
      await _api.commit(session, [
        CloudWrite.set(_triesPath(session, lock), {
          'n': number + 1,
          'count': 0,
          'at': serverTime,
        }),
        CloudWrite.delete(_answerPath(session, lock, number)),
      ], only: token);
    } on CloudException {
      // It shuts by itself after two minutes.
    }
  }

  // A forgotten PIN

  /// Asks for a new PIN without the old one, which counts after [pinResetWait].
  /// While another phone waits for one, only with [replaces]: that one then has to
  /// begin again.
  Future<PinReset> askForReset({bool replaces = false}) async {
    final session = (await _stateNow()).session;
    final [account] = await _api.read(session, [_account(session)]);
    final lock = account.fields?['lock'] as String?;
    if (lock == null) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    final path = _resetPath(session, lock);
    final [record] = await _api.read(session, [path]);
    final before = await _resetOf(lock, record);
    if (before.state == PinResetState.waiting ||
        (!replaces &&
            const {
              PinResetState.other,
              PinResetState.replaced,
            }.contains(before.state))) {
      return (await way()).reset;
    }
    final ticket = CloudBackup._random(32);
    final seal = await _sha256(ticket);
    // Before it is sent. Nobody else has it, and without it the wait was for
    // nothing.
    await _storeMap(_ticketName, {
      'lock': lock,
      'ticket': base64Encode(ticket),
    });
    try {
      await _step(
        session,
        [
          CloudWrite.set(path, {
            'id': CloudBackup._hex(CloudBackup._random(8)),
            'seal': seal,
            'askedAt': serverTime,
          }, expected: record),
        ],
        path: path,
        counts: (now) => _isSame(now.fields?['seal'], seal),
        unsure: CloudProblem.offline,
      );
    } on CloudException catch (e) {
      if (e.problem != CloudProblem.offline) await _vault.delete(_ticketName);
      rethrow;
    }
    return (await way()).reset;
  }

  /// Forgets the wish of this phone, after its user has seen what became of it.
  Future<void> forgetReset() async {
    await _vault.delete(_ticketName);
    final guard = (await _stateNow()).guard;
    await _keepGuard(
      CloudGuard(
        lock: guard.lock,
        other: guard.other,
        wishAt: guard.wishAt,
        tries: guard.tries,
      ),
    );
  }

  /// After the wait: gets the key and shows what it opens. Somebody with the Google
  /// account can put a key of their own in its place, so the user has to say that
  /// the backups are theirs. Only then [setPin] keeps it. Without any backup the
  /// key is worth nothing, and none may be made with it.
  Future<List<CloudCopy>> openReset() async {
    // Stopped or replaced since the page was drawn.
    if (!(await way()).reset.isDue) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    final session = (await _stateNow()).session;
    final ticket = await _storedMap(_ticketName);
    final [account] = await _api.read(session, [_account(session)]);
    if (ticket == null || account.fields?['lock'] != ticket['lock']) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    final result = await _tell(
      session,
      ticket['lock']! as String,
      base64Decode(ticket['ticket']! as String),
      isReset: true,
    );
    final key = result.key;
    if (key == null) {
      throw CloudException(
        result.answer is BusyPin
            ? CloudProblem.busyLock
            : CloudProblem.changedElsewhere,
      );
    }
    _checkKey(key, account.fields!);
    final copies = await _opened(
      session,
      CloudBackup._hex(Uint8List.sublistView(key, 0, 8)),
      Uint8List.sublistView(key, 8),
    );
    _found = copies.isEmpty ? null : key;
    return copies;
  }

  /// The user says that what [openReset] found is not theirs.
  void refuseFound() => _found = null;

  /// Stops the wish of another phone for a new PIN.
  Future<void> stopWish() async {
    final session = (await _stateNow()).session;
    final (id: _, :key) = await _key();
    final [account] = await _api.read(session, [_account(session)]);
    final lock = account.fields?['lock'] as String?;
    if (lock != null) {
      final path = _resetPath(session, lock);
      final [wish] = await _api.read(session, [path]);
      final fields = wish.fields;
      if (fields != null && fields['stop'] == null) {
        try {
          await _step(
            session,
            [
              CloudWrite.change(path, {
                'stop': await _mixed(
                  'stop',
                  '$lock${fields['id']}',
                  await PinLock.proofOf(key),
                ),
              }, expected: wish),
            ],
            path: path,
            counts: (now) => now.fields?['stop'] != null,
            unsure: CloudProblem.offline,
          );
        } on CloudException catch (e) {
          if (e.problem != CloudProblem.refused) rethrow;
          final [now, still] = await _api.read(session, [
            _account(session),
            path,
          ]);
          // Changed since, or a lock that does not know the key.
          throw CloudException(
            now.version == account.version && still.version == wish.version
                ? CloudProblem.foreignLock
                : CloudProblem.changedElsewhere,
          );
        }
      }
    }
    await _notice(session, account);
  }

  // A lock that somebody made without the key

  /// Takes the lock away and sets a new [pin] or [password] with the key of this
  /// phone. The backups stay.
  Future<void> repair({String? pin, String? password}) async {
    if (await isRepairing()) await settle();
    final session = (await _stateNow()).session;
    final key = await _wholeKey();
    final id = Uint8List.sublistView(key, 0, 8);
    final [account] = await _api.read(session, [_account(session)]);
    if (account.fields?['key'] != CloudBackup._hex(id)) {
      throw const CloudException(CloudProblem.changedElsewhere);
    }
    final note = _Note(
      uid: session.uid,
      key: key,
      version: account.version,
      lock: pin == null ? null : await PinLock.make(pin, key, cost),
      newBox: pin != null
          ? null
          : (await _sealedKey(
                  id,
                  Uint8List.sublistView(key, 8),
                  password!,
                ))['box']!
                as Uint8List,
      isRepair: true,
    );
    await _keepNote(note);
    await _repair(session, note, account);
  }

  /// In two steps, because a lock can only be left with a proof or together with
  /// the account. In between only this phone has the key, so the note stays until
  /// the second is done.
  Future<void> _repair(
    CloudSession session,
    _Note note,
    CloudRecord account,
  ) async {
    final path = _account(session);
    if (account.exists) {
      if (account.version != note.version) {
        await _vault.delete(_noteName);
        throw const CloudException(CloudProblem.changedElsewhere);
      }
      final lock = account.fields!['lock'] as String?;
      for (var round = 0; ; round++) {
        try {
          await _step(
            session,
            [
              CloudWrite.delete(path, expected: account),
              if (lock != null)
                ..._endOf(session, lock, await _numberOf(session, lock)),
            ],
            path: path,
            counts: (now) => !now.exists,
            unsure: CloudProblem.offline,
          );
          break;
        } on CloudException catch (e) {
          if (e.problem != CloudProblem.refused) rethrow;
          if (round < 2) continue;
          await _vault.delete(_noteName);
          throw const CloudException(CloudProblem.changedElsewhere);
        }
      }
    }
    try {
      await _step(
        session,
        [
          CloudWrite.set(
            path,
            note.lock?.account ??
                {
                  'format': 1,
                  'key': CloudBackup._hex(
                    Uint8List.sublistView(note.key, 0, 8),
                  ),
                  'box': note.newBox!,
                  'savedAt': serverTime,
                },
            expected: CloudRecord(path, null, null),
          ),
          if (note.lock case final lock?) ...await _partsOf(session, lock),
        ],
        path: path,
        counts: note.isIn,
        unsure: note.lock == null
            ? CloudProblem.unsurePassword
            : CloudProblem.unsurePin,
      );
    } on CloudException catch (e) {
      // Another phone was quicker, and what it made is there now.
      if (e.problem == CloudProblem.changedElsewhere) {
        await _vault.delete(_noteName);
      }
      rethrow;
    }
    await _taken(session, note);
  }
}
