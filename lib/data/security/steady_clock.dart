import 'package:flutter/services.dart';

/// Milliseconds since the phone started, also while it slept, and a name for
/// that start. Unlike the time of day, nobody can change it in the settings.
typedef SteadyMoment = ({int elapsed, String boot});

typedef SteadyClock = Future<SteadyMoment> Function();

Future<SteadyMoment> phoneClock() async {
  final reply = await const MethodChannel('spendlight/device')
      .invokeMapMethod<String, Object?>('clock');
  return (elapsed: reply!['elapsed']! as int, boot: reply['boot']! as String);
}
