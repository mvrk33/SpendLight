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
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/category_look.dart';
import '../../ui/dates.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/list_row.dart';
import '../../ui/money_tint.dart';
import '../../ui/text_styles.dart';
import '../../ui/confirm.dart';
import '../../ui/page_start.dart';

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
    if (await confirm(context, title, body) && mounted) await _run(action);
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

  Future<String?> _undoRestore(
    Texts texts,
    ({String id, DateTime madeAt}) copy,
  ) async {
    final container = ProviderScope.containerOf(context);
    final store = ref.read(backupStoreProvider);
    final cloud = ref.read(cloudProvider.notifier);
    final copies = await ref.read(safetyCopyProvider.future);
    await store.replaceWith(await copies.load(copy.id));
    // Backups in the cloud may have gone on from what was restored.
    try {
      await cloud.undone(copy.madeAt);
    } on Object catch (_) {
      // The restore is undone in any case.
    }
    await copies.delete(copy.id);
    container.invalidate(safetyListProvider);
    return texts.restoreUndone;
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final copies = ref.watch(safetyListProvider).value ?? const [];

    Widget action(
      AppIcon icon,
      String title,
      VoidCallback onTap, {
      String? details,
    }) => SettingRow(
      icon: icon,
      title: title,
      details: details,
      onTap: _isBusy ? null : onTap,
    );

    return PopScope(
      canPop: !_isBusy,
      child: HeroPage(
        title: texts.files,
        actions: [if (_isBusy) const WorkingSign()],
        space: 24,
        hero: _CloudCard(isEnabled: !_isBusy),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              children: [
                ExplainedSection(
                  title: texts.backupFile,
                  text: texts.backupFileBody,
                  child: GroupedList(
                    lineStart: GroupedList.settingLine,
                    children: [
                      action(
                        AppIcon.download,
                        texts.backupSave,
                        () => context.push('/files/backup'),
                      ),
                      action(
                        AppIcon.history,
                        texts.backupOpen,
                        () => context.push('/files/restore'),
                      ),
                      for (final copy in copies)
                        action(
                          AppIcon.undo,
                          texts.restoreUndo,
                          () => _confirm(
                            texts.restoreUndo,
                            texts.restoreUndoBody,
                            (texts) => _undoRestore(texts, copy),
                          ),
                          details: momentName(
                            context,
                            copy.madeAt,
                            ref.watch(todayProvider),
                          ),
                        ),
                    ],
                  ),
                ),
                ExplainedSection(
                  title: texts.csv,
                  text: texts.csvBody,
                  child: GroupedList(
                    lineStart: GroupedList.settingLine,
                    children: [
                      action(
                        AppIcon.table,
                        texts.csvExport,
                        () => _confirm(
                          texts.csvExport,
                          texts.csvWarning,
                          _exportCsv,
                        ),
                      ),
                      action(
                        AppIcon.upload,
                        texts.csvImport,
                        () => context.push('/files/import'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// How the backup in the cloud is doing, or a button that starts it.
class _CloudCard extends ConsumerWidget {
  const _CloudCard({required this.isEnabled});

  final bool isEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final hasCloud = ref.watch(cloudConfigProvider) != null;
    final cloud = ref.watch(cloudProvider).value ?? const CloudView();
    final open = isEnabled ? () => context.push('/files/cloud') : null;
    // Then there is one thing to do, and it gets a button.
    final button = !hasCloud
        ? null
        : cloud.needsUser
        ? texts.cloudSeeWhat
        : !cloud.isOn
        ? texts.cloudStart
        : null;
    final lastAt = cloud.state?.lastAt;
    final row = Row(
      crossAxisAlignment: hasLargeText(context)
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        IconTile.category(
          cloud.needsUser || !hasCloud ? AppIcon.cloudOff : AppIcon.cloud,
          tint: hasCloud ? MoneyTint.need : MoneyTint.neutral,
          size: 50,
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(texts.cloud, style: styles.section),
              Text(
                !hasCloud
                    ? texts.cloudNotHere
                    : cloud.needsUser
                    ? texts.cloudNeedsYou
                    : !cloud.isOn
                    ? texts.cloudBody
                    : lastAt == null
                    ? texts.cloudNever
                    : texts.cloudLastWhen(
                        momentName(context, lastAt, ref.watch(todayProvider)),
                      ),
                style: styles.bodySoft.copyWith(
                  color: cloud.needsUser ? styles.ink : null,
                ),
              ),
            ],
          ),
        ),
        if (hasCloud && button == null) ...[
          const SizedBox(width: 6),
          const RowArrow(),
        ],
      ],
    );
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: SurfaceCard(
        onTap: hasCloud && button == null ? open : null,
        child: button == null
            ? row
            : Column(
                children: [
                  row,
                  const SizedBox(height: 15),
                  MainButton(button, onPressed: open),
                ],
              ),
      ),
    );
  }
}
