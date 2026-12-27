import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../security/key_vault.dart';
import 'sealed_box.dart';
import 'snapshot.dart';

/// What was on the phone just before each restore, so that it can be undone.
///
/// Every copy has its own file and its own key, which never leaves the phone.
/// None is ever overwritten, so a second or a failed restore cannot take away
/// the way back to the first.
class SafetyCopies {
  const SafetyCopies(this._directory, this._vault);

  static const _prefix = 'before_restore_';
  static const _keptFor = Duration(days: 30);

  final Directory _directory;
  final KeyVault _vault;

  File _file(String id) => File(p.join(_directory.path, '$_prefix$id.bin'));

  String _keyName(String id) => 'safety_$id';

  Future<String> save(Snapshot snapshot) async {
    final random = Random.secure();
    final key = Uint8List.fromList([
      for (var i = 0; i < 32; i++) random.nextInt(256),
    ]);
    final id = [
      for (var i = 0; i < 8; i++) random.nextInt(16).toRadixString(16),
    ].join();
    final sealed = await SealedBox.sealWithKey(await snapshot.packed(), key);
    // The key first: a file without its key would be useless.
    await _vault.create(_keyName(id), key);
    final temporary = File('${_file(id).path}.tmp');
    await temporary.writeAsBytes(sealed, flush: true);
    await temporary.rename(_file(id).path);
    return id;
  }

  /// Latest first. Copies older than a month are deleted.
  Future<List<({String id, DateTime madeAt})>> list() async {
    if (!await _directory.exists()) return const [];
    final found = <({String id, DateTime madeAt})>[];
    await for (final file in _directory.list()) {
      final name = p.basename(file.path);
      if (file is! File ||
          !name.startsWith(_prefix) ||
          !name.endsWith('.bin')) {
        continue;
      }
      final id = name.substring(_prefix.length, name.length - 4);
      final madeAt = await file.lastModified();
      if (DateTime.now().difference(madeAt) > _keptFor) {
        await delete(id);
      } else {
        found.add((id: id, madeAt: madeAt));
      }
    }
    return found..sort((a, b) => b.madeAt.compareTo(a.madeAt));
  }

  Future<Snapshot> load(String id) async {
    final key = await _vault.read(_keyName(id));
    if (key == null) throw const CannotOpenException();
    return Snapshot.unpacked(
      await SealedBox.openWithKey(await _file(id).readAsBytes(), key),
    );
  }

  Future<void> delete(String id) async {
    if (await _file(id).exists()) await _file(id).delete();
    await _vault.delete(_keyName(id));
  }
}
