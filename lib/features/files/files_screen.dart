import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/files.dart';
import '../../state/lock.dart';
import '../../state/providers.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/palette.dart';

/// Ways to take the data out and bring it back.
class FilesScreen extends ConsumerStatefulWidget {
  const FilesScreen({super.key});

  @override
  ConsumerState<FilesScreen> createState() => _FilesScreenState();
}

class _FilesScreenState extends ConsumerState<FilesScreen> {
  var _isBusy = false;

  Future<void> _run(Future<String?> Function(Texts texts) action) async {
    if (_isBusy) return;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isBusy = true);
    String? message;
    try {
      message = await action(texts);
    } on Object {
      message = texts.fileFailed;
    }
    if (mounted) setState(() => _isBusy = false);
    if (message != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  /// Asks first, then does it.
  Future<void> _confirm(
    String title,
    String body,
    Future<String?> Function(Texts texts) action,
  ) async {
    final isSure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(Texts.of(context).cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(title),
          ),
        ],
      ),
    );
    if ((isSure ?? false) && mounted) await _run(action);
  }

  Future<String?> _exportCsv(Texts texts) async {
    final text = await ref
        .read(csvStoreProvider)
        .export(
          currency: ref.read(moneyFormatProvider).currency,
          categoryName: (c) =>
              categoryName(texts, name: c.name, builtIn: c.builtIn),
        );
    final isSaved = await ref
        .read(lockProvider.notifier)
        .duringSystemScreen(
          () => ref
              .read(fileExchangeProvider)
              .save(
                'spendlight-${ref.read(todayProvider)}.csv',
                // The mark tells spreadsheets that this is UTF-8.
                Uint8List.fromList(utf8.encode('\uFEFF$text')),
                'text/csv',
              ),
        );
    return isSaved ? texts.fileSaved : null;
  }

  Future<String?> _undoRestore(Texts texts, String id) async {
    final container = ProviderScope.containerOf(context);
    final store = ref.read(backupStoreProvider);
    final cloud = ref.read(cloudProvider.notifier);
    final copies = await ref.read(safetyCopyProvider.future);
    await store.replaceWith(await copies.load(id));
    // Backups in the cloud may have gone on from what was restored.
    await cloud.undone();
    await copies.delete(id);
    container.invalidate(safetyListProvider);
    return texts.restoreUndone;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = Theme.of(context).textTheme;
    final hasCloud = ref.watch(cloudConfigProvider) != null;
    final cloud = ref.watch(cloudProvider).value ?? const CloudView();
    final copies = ref.watch(safetyListProvider).value ?? const [];

    Widget heading(String title, String body) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: styles.titleMedium),
          ),
          Text(body, style: styles.bodyMedium),
        ],
      ),
    );
    Widget action(IconData icon, String title, VoidCallback onTap) => ListTile(
      enabled: !_isBusy,
      onTap: onTap,
      leading: Icon(icon, color: Palette.of(context).muted),
      title: Text(title, style: styles.bodyLarge),
    );

    return PopScope(
      canPop: !_isBusy,
      child: Scaffold(
        appBar: AppBar(title: Text(texts.files)),
        body: ListView(
          children: [
            if (_isBusy) const LinearProgressIndicator(),
            heading(texts.cloud, texts.cloudBody),
            ListTile(
              enabled: !_isBusy && hasCloud,
              onTap: () => context.push('/files/cloud'),
              leading: Icon(
                cloud.needsUser
                    ? Icons.cloud_off_outlined
                    : Icons.cloud_outlined,
                color: Palette.of(context).muted,
              ),
              title: Text(
                !hasCloud
                    ? texts.cloudNotHere
                    : cloud.needsUser
                    ? texts.cloudNeedsYou
                    : !cloud.isOn
                    ? texts.cloudStart
                    : cloud.state!.lastAt == null
                    ? texts.cloudNever
                    : texts.cloudLast(
                        momentName(context, cloud.state!.lastAt!),
                      ),
                style: styles.bodyLarge,
              ),
              trailing: hasCloud ? const Icon(Icons.chevron_right) : null,
            ),
            const Divider(),
            heading(texts.backupFile, texts.backupFileBody),
            action(
              Icons.save_alt_outlined,
              texts.backupSave,
              () => context.push('/files/backup'),
            ),
            action(
              Icons.restore_outlined,
              texts.backupOpen,
              () => context.push('/files/restore'),
            ),
            for (final copy in copies)
              ListTile(
                enabled: !_isBusy,
                onTap: () => _confirm(
                  texts.restoreUndo,
                  texts.restoreUndoBody,
                  (texts) => _undoRestore(texts, copy.id),
                ),
                leading: Icon(
                  Icons.undo_outlined,
                  color: Palette.of(context).muted,
                ),
                title: Text(
                  texts.restoreUndoFrom(momentName(context, copy.madeAt)),
                  style: styles.bodyLarge,
                ),
              ),
            const Divider(),
            heading(texts.csv, texts.csvBody),
            action(
              Icons.table_chart_outlined,
              texts.csvExport,
              () => _confirm(texts.csvExport, texts.csvWarning, _exportCsv),
            ),
            action(
              Icons.upload_file_outlined,
              texts.csvImport,
              () => context.push('/files/import'),
            ),
          ],
        ),
      ),
    );
  }
}
