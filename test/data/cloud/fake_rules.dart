import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/dart.dart';

typedef Encoded = Map<String, Object?>;
typedef Records = Map<String, ({Encoded fields, String version})>;

/// Who asks: one sign-in, with one token of it.
typedef Asker = ({String uid, int signIn, int token});

/// What `firebase/firestore.rules` say, for the stand-in of Google. The rules
/// themselves are tried with Google's own emulator, see tool/cloud_rules_test.dart
/// and tool/cloud_pin_rules_test.dart. Change both together.
class FakeRules {
  FakeRules(this.before, this.after, this.now, this.asker);

  final Records before;

  /// The same as [before] for a read.
  final Records after;
  final DateTime now;
  final Asker asker;

  static const _root = 'projects/demo/databases/(default)/documents/';

  static Object? _decode(Object? value) => switch (value) {
    {'integerValue': final Object number} => int.parse('$number'),
    {'bytesValue': final String bytes} => base64Decode(bytes),
    {'timestampValue': final String time} => DateTime.parse(time),
    {'stringValue': final String text} => text,
    _ => null,
  };

  static Map<String, Object?>? _get(Records records, String path) {
    final record = records['$_root$path'];
    return record == null
        ? null
        : {
            for (final MapEntry(:key, :value) in record.fields.entries)
              key: _decode(value),
          };
  }

  static bool _isBytes(Object? value, int length) =>
      value is Uint8List && value.length == length;
  static bool _isSame(Object? a, Object? b) =>
      a is Uint8List && b is Uint8List && base64Encode(a) == base64Encode(b);
  static bool _isId(Object? value) =>
      value is String && RegExp(r'^[0-9a-f]{16}$').hasMatch(value);
  static bool _hasExactly(Map<String, Object?> it, List<String> names) =>
      it.length == names.length && names.every(it.containsKey);
  static Uint8List _sha256(List<int> data) =>
      Uint8List.fromList(const DartSha256().hashSync(data).bytes);
  static String _hex(List<int> bytes) =>
      [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')].join();

  String get _me => 'users/${asker.uid}';

  static final _lockPath = RegExp(r'^users/([^/]+)/locks/([^/]+)(?:/(.+))?$');

  bool allowsRead(String name) {
    final path = name.substring(_root.length);
    final lock = _lockPath.firstMatch(path);
    if (lock == null) return path == _me || path.startsWith('$_me/');
    if (lock[1] != asker.uid) return false;
    return switch (lock[3]) {
      'about/key' => _isOpen(lock[2]!),
      'about/tries' || 'about/reset' => true,
      _ => false,
    };
  }

  bool allowsWrite(String name) {
    final path = name.substring(_root.length);
    final old = _get(before, path);
    final it = _get(after, path);
    if (path == _me) return _account(old, it);
    final lock = _lockPath.firstMatch(path);
    if (lock == null) {
      if (!path.startsWith('$_me/slots/')) return false;
      return it == null ||
          path.contains('/parts/') ||
          it['key'] == _get(after, _me)?['key'];
    }
    if (lock[1] != asker.uid) return false;
    final id = lock[2]!;
    final part = lock[3];
    return switch (part) {
      null =>
        it == null
            ? _isOver(id)
            : old == null &&
                  _isBeginning(id) &&
                  _hasExactly(it, ['check', 'proof']) &&
                  _isBytes(it['check'], 32) &&
                  RegExp(r'^[0-9a-f]{64}$').hasMatch('${it['proof']}'),
      'about/key' =>
        it == null
            ? _isOver(id)
            : old == null &&
                  _isBeginning(id) &&
                  _hasExactly(it, ['key']) &&
                  _isBytes(it['key'], 40) &&
                  _hex((it['key']! as Uint8List).sublist(0, 8)) ==
                      _get(after, _me)!['key'],
      'about/tries' => _tries(id, old, it),
      'about/reset' => _reset(id, old, it),
      _ when part.startsWith('answers/') => _answer(
        id,
        part.substring(8),
        old,
        it,
      ),
      _ => false,
    };
  }

  bool _account(Map<String, Object?>? old, Map<String, Object?>? it) {
    final lock = old?['lock'] as String?;
    if (it == null) return lock == null || _isGone(lock);
    if (old != null && old['key'] != it['key']) return false;
    final more = [if (lock != null) 'left'];
    final isGood = switch (it['format']) {
      1 =>
        _hasExactly(it, ['format', 'key', 'box', 'savedAt', ...more]) &&
            it['box'] is Uint8List &&
            (it['box']! as Uint8List).length <= 2048,
      2 =>
        _hasExactly(it, [
              'format',
              'key',
              'lock',
              'salt',
              'memory',
              'passes',
              'digits',
              'savedAt',
              ...more,
            ]) &&
            _isId(it['lock']) &&
            _isBytes(it['salt'], 16) &&
            it['memory'] is int &&
            it['passes'] is int &&
            const [4, 6].contains(it['digits']) &&
            _isNew(it['lock']! as String),
      _ => false,
    };
    return isGood &&
        _isId(it['key']) &&
        it['savedAt'] == now &&
        (lock == null ||
            _isGone(lock) &&
                _isSame(
                  it['left'],
                  _sha256(utf8.encode('left $lock${_proofOf(lock)}')),
                ));
  }

  Object? _proofOf(String lock) => _get(before, '$_me/locks/$lock')?['proof'];

  bool _isNew(String lock) =>
      ['', '/about/key'].every(
        (part) =>
            _get(before, '$_me/locks/$lock$part') == null &&
            _get(after, '$_me/locks/$lock$part') != null,
      ) &&
      _get(after, '$_me/locks/$lock/about/tries') != null;

  bool _isGone(String lock) => [
    '',
    '/about/key',
  ].every((part) => _get(after, '$_me/locks/$lock$part') == null);

  bool _counts(String lock) => _get(before, _me)?['lock'] == lock;
  bool _isOver(String lock) => _get(after, _me)?['lock'] != lock;
  bool _isBeginning(String lock) =>
      _isId(lock) && _get(after, _me)?['lock'] == lock && !_counts(lock);

  Map<String, Object?>? _answerIn(Records records, String lock, Object? n) =>
      _get(records, '$_me/locks/$lock/answers/$n');

  bool _isResetDue(String lock, Object? ticket) {
    final wish = _get(before, '$_me/locks/$lock/about/reset');
    return wish != null &&
        !wish.containsKey('stop') &&
        !now.isBefore(
          (wish['askedAt']! as DateTime).add(const Duration(days: 3)),
        ) &&
        _isSame(_sha256(ticket! as Uint8List), wish['seal']);
  }

  bool _isRight(String lock, Map<String, Object?> answer) =>
      answer['kind'] == 'pin'
      ? _isSame(answer['given'], _get(before, '$_me/locks/$lock')?['check'])
      : _isResetDue(lock, answer['given']);

  bool _isMine(Map<String, Object?> answer) =>
      answer['signIn'] == asker.signIn && answer['token'] == asker.token;

  bool _isEarly(Map<String, Object?> tries) =>
      now.isBefore((tries['at']! as DateTime).add(const Duration(minutes: 2)));

  bool _isOpen(String lock) {
    final tries = _get(before, '$_me/locks/$lock/about/tries');
    if (tries == null) return false;
    final answer = _answerIn(before, lock, tries['n']);
    return answer != null &&
        _counts(lock) &&
        _isEarly(tries) &&
        _isMine(answer) &&
        _isRight(lock, answer);
  }

  bool _tries(
    String lock,
    Map<String, Object?>? old,
    Map<String, Object?>? it,
  ) {
    if (it == null) {
      return _isOver(lock) &&
          (old == null || _answerIn(after, lock, old['n']) == null);
    }
    if (!_hasExactly(it, ['n', 'count', 'at']) || it['at'] != now) return false;
    if (it['n'] is! int || it['count'] is! int) return false;
    final n = it['n']! as int;
    final count = it['count']! as int;
    if (old == null) return _isBeginning(lock) && n == 0 && count == 0;
    if (!_counts(lock) ||
        n != (old['n']! as int) + 1 ||
        _answerIn(after, lock, old['n']) != null) {
      return false;
    }
    final answer = _answerIn(after, lock, n);
    if (answer == null) return count == 0 && _isOpen(lock);
    final last = _answerIn(before, lock, old['n']);
    // While it is open for one sign-in, no other may answer.
    if (last != null &&
        _isEarly(old) &&
        !_isMine(last) &&
        _isRight(lock, last)) {
      return false;
    }
    final had = old['count']! as int;
    if (answer['kind'] == 'reset') {
      return count == had && _isResetDue(lock, answer['given']);
    }
    final mayTry =
        had < 30 &&
        (had == 0 ||
            had % 10 != 0 ||
            !now.isBefore(
              (old['at']! as DateTime).add(const Duration(days: 1)),
            ));
    return count == had + 1 && mayTry ||
        count == 1 &&
            last != null &&
            last['kind'] == 'pin' &&
            _isRight(lock, last);
  }

  bool _answer(
    String lock,
    String n,
    Map<String, Object?>? old,
    Map<String, Object?>? it,
  ) {
    final next = _get(after, '$_me/locks/$lock/about/tries')?['n'];
    if (it == null) return _isOver(lock) || n != '$next';
    return old == null &&
        _counts(lock) &&
        _hasExactly(it, ['kind', 'given', 'signIn', 'token']) &&
        const ['pin', 'reset'].contains(it['kind']) &&
        _isBytes(it['given'], 32) &&
        _isMine(it) &&
        n == '$next' &&
        next ==
            (_get(before, '$_me/locks/$lock/about/tries')!['n']! as int) + 1;
  }

  bool _reset(
    String lock,
    Map<String, Object?>? old,
    Map<String, Object?>? it,
  ) {
    if (it == null) return _isOver(lock);
    if (!_counts(lock)) return false;
    final isAsked =
        _hasExactly(it, ['id', 'seal', 'askedAt']) &&
        _isId(it['id']) &&
        _isBytes(it['seal'], 32) &&
        it['askedAt'] == now;
    final isStopped =
        old != null &&
        _hasExactly(it, ['id', 'seal', 'askedAt', 'stop']) &&
        it['id'] == old['id'] &&
        it['askedAt'] == old['askedAt'] &&
        _isSame(it['seal'], old['seal']) &&
        _isSame(
          it['stop'],
          _sha256(utf8.encode('stop $lock${it['id']}${_proofOf(lock)}')),
        );
    return isAsked || isStopped;
  }
}
