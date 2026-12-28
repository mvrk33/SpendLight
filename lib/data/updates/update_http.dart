import 'dart:async';
import 'dart:io';

import '../../domain/updates.dart';

/// Never says more than what kind of problem it was. An address or an answer
/// could end up in a report.
final class UpdateException implements Exception {
  const UpdateException(this.problem);

  final UpdateProblem problem;

  @override
  String toString() => 'UpdateException(${problem.name})';
}

/// The user, or the app, no longer wants it.
final class UpdateCancelled implements Exception {
  const UpdateCancelled();
}

/// Stops a look or a download, whatever it is waiting for.
final class Cancel {
  final _done = Completer<void>();

  bool get isCancelled => _done.isCompleted;
  Future<void> get whenCancelled => _done.future;

  void cancel() {
    if (!_done.isCompleted) _done.complete();
  }
}

/// How long to wait for a connection or an answer, and for the next piece of it.
typedef Patience = ({Duration answer, Duration silence});

/// Opens what a request needs. Only tests use another one.
typedef OpenConnection = HttpClient Function();

HttpClient openConnection() => HttpClient();

/// Every request about updates. It says nothing about the phone or the app, and
/// asks no address that [UpdateSource] does not allow.
class UpdateHttp {
  const UpdateHttp(
    this._open, {
    this.patience = const (
      answer: Duration(seconds: 20),
      silence: Duration(seconds: 30),
    ),
  });

  static const _mostRedirects = 5;

  final OpenConnection _open;
  final Patience patience;

  /// Gives the answer to [take], piece by piece, with its length or -1. All of
  /// it has to be over within [longest].
  Future<T> get<T>(
    Uri address, {
    required UpdateSource source,
    required Cancel cancel,
    required Duration longest,
    required Future<T> Function(Stream<List<int>> body, int length) take,
    Map<String, String> headers = const {},
  }) async {
    if (cancel.isCancelled) throw const UpdateCancelled();
    final ended = Completer<Never>()..future.ignore();
    void end(Exception why) {
      if (!ended.isCompleted) ended.completeError(why);
    }

    unawaited(cancel.whenCancelled.then((_) => end(const UpdateCancelled())));
    final timer = Timer(longest, () => end(TimeoutException(null)));
    Future<R> orEnd<R>(Future<R> work) => Future.any([work, ended.future]);

    // One for each time, so that nothing is left open and nothing remembered.
    final client = _open()
      ..connectionTimeout = patience.answer
      // The size and the checksum are those of the plain file.
      ..autoUncompress = false;
    try {
      final response = await _follow(client, address, source, headers, orEnd);
      return await take(
        _pieces(response, ended.future),
        response.contentLength,
      );
    } on FileSystemException {
      // The phone is full, or does not let the app write.
      throw const UpdateException(UpdateProblem.noRoom);
    } on FormatException {
      throw const UpdateException(UpdateProblem.unexpected);
    } on TimeoutException {
      throw const UpdateException(UpdateProblem.offline);
    } on IOException {
      // Also a certificate that is not right, such as in a hotel network.
      throw const UpdateException(UpdateProblem.offline);
    } finally {
      timer.cancel();
      client.close(force: true);
    }
  }

  /// Goes where it is sent by itself, because the next address has to be checked
  /// before anything is asked of it.
  Future<HttpClientResponse> _follow(
    HttpClient client,
    Uri address,
    UpdateSource source,
    Map<String, String> headers,
    Future<R> Function<R>(Future<R> work) orEnd,
  ) async {
    var next = address;
    for (var i = 0; i <= _mostRedirects; i++) {
      if (!source.allows(next)) break;
      final request = await orEnd(client.getUrl(next).timeout(patience.answer));
      request
        ..followRedirects = false
        ..headers.removeAll(HttpHeaders.acceptEncodingHeader)
        ..headers.set(HttpHeaders.userAgentHeader, 'Spendlight');
      headers.forEach(request.headers.set);
      final response = await orEnd(request.close().timeout(patience.answer));
      final status = response.statusCode;
      if (status == HttpStatus.ok) return response;
      final target = response.headers[HttpHeaders.locationHeader]?.firstOrNull;
      if (!const {301, 302, 303, 307, 308}.contains(status) || target == null) {
        throw UpdateException(switch (status) {
          // GitHub says 403 as well when it was asked too often.
          403 || 429 => UpdateProblem.tooOften,
          _ => UpdateProblem.unexpected,
        });
      }
      next = next.resolve(target);
    }
    throw const UpdateException(UpdateProblem.unexpected);
  }

  /// The answer, until it is over or [ended] fails. Nobody waits for a server
  /// that has gone quiet.
  Stream<List<int>> _pieces(HttpClientResponse response, Future<Never> ended) {
    final pieces = StreamController<List<int>>(sync: true);
    final reading = response
        .timeout(patience.silence)
        .listen(pieces.add, onError: pieces.addError, onDone: pieces.close);
    ended.then(
      (_) {},
      onError: (Object e) {
        if (!pieces.isClosed) pieces.addError(e);
      },
    );
    pieces
      ..onPause = reading.pause
      ..onResume = reading.resume
      ..onCancel = () => reading.cancel().ignore();
    return pieces.stream;
  }
}
