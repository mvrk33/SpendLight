import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../security/key_vault.dart';
import 'sealed_box.dart';
import 'snapshot.dart';

/// What was on the phone just before a restore, so that a restore can be undone.
/// Encrypted with a key that never leaves the phone.
class SafetyCopy {
  const SafetyCopy(this._directory, this._vault);

  static const _keyName = 'safety_key';
  static const _keptFor = Duration(days: 30);

  final Directory _directory;
  final KeyVault _vault;

  File get _file => File(p.join(_directory.path, 'before_restore.bin'));

  Future<void> save(Snapshot snapshot) async {
    final random = Random.secure();
    final key = Uint8List.fromList([
      for (var i = 0; i < 32; i++) random.nextInt(256),
    ]);
    final sealed = await SealedBox.sealWithKey(snapshot.toBytes(), key);
    // The key first: a file without its key would be useless.
    await _vault.put(_keyName, key);
    final temporary = File('${_file.path}.tmp');
    await temporary.writeAsBytes(sealed, flush: true);
    await temporary.rename(_file.path);
  }

  /// When it was made. Null when there is none, or it is older than a month.
  Future<DateTime?> madeAt() async {
    if (!await _file.exists()) return null;
    final at = await _file.lastModified();
    if (DateTime.now().difference(at) <= _keptFor) return at;
    await delete();
    return null;
  }

  Future<Snapshot> load() async {
    final key = await _vault.read(_keyName);
    if (key == null) throw const CannotOpenException();
    return Snapshot.fromBytes(
      await SealedBox.openWithKey(await _file.readAsBytes(), key),
    );
  }

  Future<void> delete() async {
    if (await _file.exists()) await _file.delete();
    await _vault.delete(_keyName);
  }
}
