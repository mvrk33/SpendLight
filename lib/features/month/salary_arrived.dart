import 'package:material_ui/material_ui.dart';

import '../../data/stores/ledger_store.dart';
import '../../domain/models.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/sheet.dart';

/// Saves whether the salary of the month of [data] has arrived, with Undo.
Future<void> saveSalaryState(
  ScaffoldMessengerState messenger,
  Texts texts,
  LedgerStore store,
  MonthData data,
  SalaryState state, {
  int? receivedAt,
}) async {
  await store.setSalaryState(
    state,
    period: data.period,
    receivedAt: receivedAt,
  );
  showUndo(
    messenger,
    texts,
    texts.salaryStatusSaved,
    () => store.setSalaryState(
      data.salaryState,
      period: data.period,
      receivedAt: data.salaryReceivedAt,
    ),
  );
}
