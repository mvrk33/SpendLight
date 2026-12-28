import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../domain/updates.dart';
import 'update_http.dart';

/// Asks GitHub which versions there are.
class UpdateFeed {
  const UpdateFeed(this._http);

  /// Ten releases with their notes are a small part of this.
  static const _largest = 1024 * 1024;

  final UpdateHttp _http;

  /// The first list that can be had, as it came. `newestUpdate` makes sense of
  /// it. When there is none, the last one says why.
  Future<Object?> read(UpdateSource source, {required Cancel cancel}) async {
    for (final list in source.lists.take(source.lists.length - 1)) {
      try {
        return await _read(
          list,
          source,
          cancel,
          // The user may be waiting, and there is another one to ask.
          longest: const Duration(seconds: 20),
        );
      } on UpdateException catch (_) {}
    }
    return _read(
      source.lists.last,
      source,
      cancel,
      longest: const Duration(minutes: 1),
    );
  }

  Future<List<Object?>> _read(
    Uri list,
    UpdateSource source,
    Cancel cancel, {
    required Duration longest,
  }) => _http.get(
    list,
    source: source,
    cancel: cancel,
    longest: longest,
    headers: list.host == 'api.github.com'
        ? const {
            HttpHeaders.acceptHeader: 'application/vnd.github+json',
            'X-GitHub-Api-Version': '2022-11-28',
          }
        : const {},
    take: (body, length) async {
      final bytes = BytesBuilder(copy: false);
      await for (final piece in body) {
        bytes.add(piece);
        if (bytes.length > _largest) {
          throw const UpdateException(UpdateProblem.unexpected);
        }
      }
      final answer = jsonDecode(utf8.decode(bytes.takeBytes()));
      if (answer is! List) {
        throw const UpdateException(UpdateProblem.unexpected);
      }
      return answer;
    },
  );
}
