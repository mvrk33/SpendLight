import 'dart:async';
import 'dart:io';

import 'package:spendlight/data/updates/update_download.dart';
import 'package:spendlight/data/updates/update_feed.dart';
import 'package:spendlight/data/updates/update_http.dart';
import 'package:spendlight/domain/updates.dart';

/// Answers without any network, also where the clock of a test stands still.
class FakeUpdateFeed implements UpdateFeed {
  FakeUpdateFeed([this.releases = const <Object?>[]]);

  Object? releases;
  UpdateProblem? problem;

  /// Holds the answer back until it is done.
  Completer<void>? gate;
  int asked = 0;

  /// The answer is there just as the look is given up.
  bool isDeaf = false;

  @override
  Future<Object?> read(UpdateSource source, {required Cancel cancel}) async {
    asked++;
    if (gate case final gate?) {
      await Future.any([gate.future, if (!isDeaf) cancel.whenCancelled]);
    }
    if (cancel.isCancelled && !isDeaf) throw const UpdateCancelled();
    if (problem case final problem?) throw UpdateException(problem);
    return releases;
  }
}

/// Writes a small file at once, or waits halfway at [gate].
class FakeUpdateDownload implements UpdateDownload {
  UpdateProblem? problem;
  Completer<void>? gate;
  int fetched = 0;

  /// Tells how many bytes are there, while it waits.
  void Function(int received)? report;
  int cleared = 0;

  @override
  Future<File> fetch(
    UpdateFile file, {
    required UpdateSource source,
    required Directory folder,
    required Cancel cancel,
    void Function(int received)? onProgress,
  }) async {
    fetched++;
    report = onProgress;
    onProgress?.call(file.size ~/ 2);
    if (gate case final gate?) {
      await Future.any([gate.future, cancel.whenCancelled]);
    }
    if (cancel.isCancelled) throw const UpdateCancelled();
    if (problem case final problem?) throw UpdateException(problem);
    onProgress?.call(file.size);
    return File('${folder.path}/update.apk')..writeAsBytesSync([1, 2, 3]);
  }

  @override
  Future<void> clear(Directory folder) async {
    cleared++;
    final file = File('${folder.path}/update.apk');
    if (file.existsSync()) file.deleteSync();
  }
}
