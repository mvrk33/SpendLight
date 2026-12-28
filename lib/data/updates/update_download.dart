import 'dart:async';
import 'dart:io';

import 'package:cryptography/dart.dart';
import 'package:path/path.dart' as p;

import '../../domain/updates.dart';
import 'update_http.dart';

/// Brings the file of an update onto the phone. There is only ever one, and it
/// only gets its name once every byte of it was right.
class UpdateDownload {
  const UpdateDownload(this._http);

  static const _name = 'update.apk';
  static const _partName = 'update.part';

  final UpdateHttp _http;

  /// [folder] belongs to the app alone. [onProgress] is told how many bytes are
  /// there.
  Future<File> fetch(
    UpdateFile file, {
    required UpdateSource source,
    required Directory folder,
    required Cancel cancel,
    void Function(int received)? onProgress,
  }) async {
    await clear(folder);
    final part = File(p.join(folder.path, _partName));
    try {
      await _http.get(
        file.url,
        source: source,
        cancel: cancel,
        // Slow connections need their time. One that stops is noticed sooner.
        longest: const Duration(hours: 1),
        take: (body, length) async {
          if (length != -1 && length != file.size) throw _wrong;
          await _write(part, body, file, onProgress);
        },
      );
      if (cancel.isCancelled) throw const UpdateCancelled();
      return await part.rename(p.join(folder.path, _name));
    } on FileSystemException {
      await clear(folder);
      throw const UpdateException(UpdateProblem.noRoom);
    } on Object {
      await clear(folder);
      rethrow;
    }
  }

  static const _wrong = UpdateException(UpdateProblem.wrongFile);

  static Future<void> _write(
    File part,
    Stream<List<int>> body,
    UpdateFile file,
    void Function(int received)? onProgress,
  ) async {
    final hash = const DartSha256().newHashSink();
    var received = 0;
    final out = await part.open(mode: FileMode.write);
    try {
      await for (final piece in body) {
        received += piece.length;
        if (received > file.size) throw _wrong;
        hash.add(piece);
        await out.writeFrom(piece);
        onProgress?.call(received);
      }
      await out.flush();
    } finally {
      await out.close();
    }
    hash.close();
    final sha256 = [
      for (final byte in hash.hashSync().bytes)
        byte.toRadixString(16).padLeft(2, '0'),
    ].join();
    if (received != file.size || sha256 != file.sha256) throw _wrong;
  }

  /// Deletes what is left of an update, whole or not. What cannot be deleted now
  /// is tried again the next time.
  Future<void> clear(Directory folder) async {
    for (final name in const [_partName, _name]) {
      try {
        await File(p.join(folder.path, name)).delete();
      } on FileSystemException {
        // Mostly because there is none.
      }
    }
  }
}
