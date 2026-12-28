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

  /// The answer as it came. `newestUpdate` makes sense of it.
  Future<Object?> read(UpdateSource source, {required Cancel cancel}) =>
      _http.get(
        source.url,
        source: source,
        cancel: cancel,
        longest: const Duration(minutes: 1),
        headers: const {
          HttpHeaders.acceptHeader: 'application/vnd.github+json',
          'X-GitHub-Api-Version': '2022-11-28',
        },
        take: (body, length) async {
          final bytes = BytesBuilder(copy: false);
          await for (final piece in body) {
            bytes.add(piece);
            if (bytes.length > _largest) {
              throw const UpdateException(UpdateProblem.unexpected);
            }
          }
          return jsonDecode(utf8.decode(bytes.takeBytes()));
        },
      );
}
