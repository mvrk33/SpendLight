import 'dart:async';

import 'package:drift/drift.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Every test opens its own separate database, which is what this warns about.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  await testMain();
}
