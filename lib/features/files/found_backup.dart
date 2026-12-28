import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/backup/snapshot.dart';
import '../../l10n/app_localizations.dart';
import '../../state/files.dart';
import '../../state/providers.dart';
import '../../ui/buttons.dart';
import '../../ui/cards.dart';
import '../../ui/dates.dart';
import '../../ui/fact_row.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/text_styles.dart';
import 'backup_path.dart';
import '../../ui/page_start.dart';
import '../../ui/balanced_text.dart';

/// Shows what is in a backup that was opened, next to what is on this phone, and
/// restores it if wanted. The last step of every way to a backup.
class FoundBackup extends ConsumerStatefulWidget {
  const FoundBackup({
    required this.found,
    required this.here,
    required this.title,
    required this.from,
    this.onRestored,
    super.key,
  });

  final Snapshot found;
  final Snapshot here;
  final String title;

  /// Where the backup was.
  final AppIcon from;

  /// Begins after everything was replaced. The page does not wait for it.
  final Future<void> Function()? onRestored;

  @override
  ConsumerState<FoundBackup> createState() => _FoundBackupState();
}

class _FoundBackupState extends ConsumerState<FoundBackup> {
  final _scroll = ScrollController();
  var _isBusy = false;
  var _failed = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// During the first setup there is nothing yet that could be lost.
  bool get _hasData => !(ref.read(needsSetupProvider).value ?? false);

  Future<void> _restore() async {
    if (_isBusy) return;
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final container = ProviderScope.containerOf(context);
    final needsSetup = ref.read(needsSetupProvider.notifier);
    final hasData = _hasData;
    final onRestored = widget.onRestored;
    setState(() {
      _isBusy = true;
      _failed = false;
    });
    try {
      await restore(container, widget.found, hasData: hasData);
    } on Object {
      if (mounted) {
        setState(() {
          _isBusy = false;
          _failed = true;
        });
        showStart(context, _scroll);
      }
      return;
    }
    // The data is back. If this fails, the next backup asks what to do.
    onRestored?.call().ignore();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texts.restoreDone)));
    if (navigator.mounted) {
      hasData ? navigator.pop() : navigator.popUntil((route) => route.isFirst);
    }
    needsSetup.done();
  }

  /// What only one of the two may have, so that nobody loses it unawares. A kind
  /// that neither has is not named.
  String? _more(Texts texts, Snapshot it) {
    final both = [widget.found, if (_hasData) widget.here];
    final parts = [
      for (final (count, name) in [
        ((Snapshot s) => s.loans, texts.restoreLoans),
        ((Snapshot s) => s.people, texts.restorePeople),
        ((Snapshot s) => s.occasions, texts.restoreEvents),
      ])
        if (both.any((s) => count(s) > 0)) name(count(it)),
    ];
    return parts.isEmpty ? null : parts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final found = widget.found;
    final here = widget.here;
    return PopScope(
      canPop: !_isBusy,
      child: HeroPage(
        title: widget.title,
        actions: [if (_isBusy) const WorkingSign()],
        controller: _scroll,
        space: 24,
        hero: Column(
          children: [
            PageStart(
              picture: BackupPath(
                from: widget.from,
                to: AppIcon.phone,
                state: _isBusy ? PathState.moving : PathState.off,
              ),
              problem: _failed ? texts.restoreFailed : null,
            ),
            if (_failed) const SizedBox(height: 16),
            _Holding(
              label: texts.restoreFound,
              title: texts.restoreHereSummary(found.months, found.entries),
              more: _more(texts, found),
              text: texts.restoreSaved(
                momentName(
                  context,
                  found.createdAt.toLocal(),
                  ref.watch(todayProvider),
                ),
              ),
            ),
          ],
        ),
        footer: TwoButtons(
          other: MainButton(
            texts.cancel,
            kind: MainButtonKind.outline,
            height: 56,
            onPressed: _isBusy ? null : () => Navigator.pop(context),
          ),
          main: MainButton(
            texts.restore,
            height: 56,
            onPressed: _isBusy ? null : _restore,
          ),
        ),
        slivers: [
          if (_hasData)
            SliverToBoxAdapter(
              child: Column(
                children: [
                  const SizedBox(height: 18),
                  _Holding(
                    label: texts.restoreHere,
                    title: texts.restoreHereSummary(here.months, here.entries),
                    more: _more(texts, here),
                  ),
                  const SizedBox(height: 10),
                  GroupedList(
                    children: [FactRow(AppIcon.undo, texts.restoreReplaces)],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// How much there is in one place.
class _Holding extends StatelessWidget {
  const _Holding({
    required this.label,
    required this.title,
    this.more,
    this.text,
  });

  final String label;
  final String title;
  final String? more;
  final String? text;

  @override
  Widget build(BuildContext context) => SurfaceCard(
    padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 14),
    child: Builder(
      builder: (context) {
        final styles = TextStyles.of(context);
        return MergeSemantics(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(label, style: styles.bodySoft),
                Text(title, style: styles.section),
                if (more case final more?)
                  Balanced(child: Text(more, style: styles.body)),
                if (text case final text?)
                  Balanced(child: Text(text, style: styles.body)),
              ],
            ),
          ),
        );
      },
    ),
  );
}
