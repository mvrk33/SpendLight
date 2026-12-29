import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/cloud.dart';
import '../../state/providers.dart';
import '../../ui/balanced_text.dart';
import '../../ui/cards.dart';
import '../../ui/fact_row.dart';
import '../../ui/hero_page.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/palette.dart';
import '../../ui/problem_text.dart';
import '../../ui/text_styles.dart';

/// Deletes everything after a word is typed, so it cannot happen by accident.
class EraseScreen extends ConsumerStatefulWidget {
  const EraseScreen({super.key});

  @override
  ConsumerState<EraseScreen> createState() => _EraseScreenState();
}

class _EraseScreenState extends ConsumerState<EraseScreen> {
  final _word = TextEditingController();
  var _isErasing = false;
  var _failed = false;

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _erase() async {
    if (_isErasing) return;
    setState(() {
      _isErasing = true;
      _failed = false;
    });
    // Taken now: the page can be left, or the app can lock, while Google is asked,
    // and what was confirmed is still done.
    final data = ref.read(openResultProvider.notifier);
    await _leaveGoogle();
    try {
      // The app then starts again from its first page.
      await data.eraseEverything();
    } on Object {
      if (mounted) {
        setState(() {
          _isErasing = false;
          _failed = true;
        });
      }
    }
  }

  /// Whoever signed in but never chose a backup password has an account at
  /// Firebase and nothing in it. A backup stays, and so does its account.
  Future<void> _leaveGoogle() async {
    final cloud = ref.read(cloudProvider).value;
    if (cloud?.state == null || cloud!.hasKey) return;
    try {
      // Without a connection, erasing must not wait for long.
      await ref
          .read(cloudProvider.notifier)
          .leave()
          .timeout(const Duration(seconds: 10));
    } on Object catch (_) {
      // What is on the phone goes in any case.
    }
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final palette = Palette.of(context);
    final hasCloud = ref.watch(cloudProvider).value?.isOn ?? false;
    final isRight = _word.text.trim() == texts.eraseWord;
    return PopScope(
      canPop: !_isErasing,
      child: HeroPage(
        title: texts.erase,
        space: 24,
        hero: Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 0),
          child: Builder(
            builder: (context) => Balanced(
              child: Text(
                texts.eraseBody,
                style: TextStyles.of(context).section.copyWith(height: 1.36),
              ),
            ),
          ),
        ),
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 18),
                GroupedList(
                  children: [
                    FactRow(
                      hasCloud ? AppIcon.cloud : AppIcon.file,
                      title: texts.eraseStays,
                      hasCloud ? texts.eraseCloudStays : texts.eraseFilesStay,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        controller: _word,
                        autocorrect: false,
                        enableSuggestions: false,
                        enabled: !_isErasing,
                        scrollPadding: roomForButton(context),
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          // Whoever cannot read the word cannot type it.
                          label: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(texts.eraseType(texts.eraseWord)),
                          ),
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                      const SizedBox(height: 14),
                      if (_failed) ProblemText(texts.eraseFailed),
                      FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: palette.over,
                          foregroundColor: palette.background,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                        ),
                        onPressed: !_isErasing && isRight ? _erase : null,
                        child: Text(texts.erase, textAlign: TextAlign.center),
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
