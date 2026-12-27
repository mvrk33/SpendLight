import 'dart:async';

import 'package:drift/drift.dart';

/// Loads now and again after every change to [tables].
///
/// Changes during a load lead to one more, and changes while nobody looks to a
/// single one when the page comes back.
Stream<T> reloading<T>(
  GeneratedDatabase db,
  List<ResultSetImplementation<Table, Object?>> tables,
  Future<T> Function() load,
) {
  late final StreamController<T> controller;
  StreamSubscription<Object?>? updates;
  var running = false;
  var again = false;
  var missed = false;

  Future<void> run() async {
    if (running) {
      // A change during a load means the result may already be old.
      again = true;
      return;
    }
    running = true;
    do {
      again = false;
      try {
        final value = await load();
        if (!controller.isClosed && !again) controller.add(value);
      } catch (e, stack) {
        if (!controller.isClosed) controller.addError(e, stack);
      }
    } while (again && !controller.isClosed);
    running = false;
  }

  controller = StreamController<T>(
    onListen: () {
      // Listening before the first load, so no change can slip in between.
      updates = db
          .tableUpdates(TableUpdateQuery.onAllTables(tables))
          .listen((_) => controller.isPaused ? missed = true : run());
      run();
    },
    // A page behind another one looks again when it comes back, not after
    // every change meanwhile.
    onResume: () {
      if (!missed) return;
      missed = false;
      run();
    },
    onCancel: () => updates?.cancel(),
  );
  return controller.stream;
}
