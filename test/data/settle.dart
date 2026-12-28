/// Lets every stream of the database say what it has to say.
///
/// Counts turns of the event loop and not only time. On a busy computer a timer
/// can be over before the work it was waiting for has had its turn.
Future<void> settleStreams({int turns = 100, int milliseconds = 60}) async {
  final watch = Stopwatch()..start();
  for (var turn = 0; turn < turns; turn++) {
    await Future<void>.delayed(Duration.zero);
  }
  final left = milliseconds - watch.elapsedMilliseconds;
  if (left > 0) await Future<void>.delayed(Duration(milliseconds: left));
}
