import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/entry_hints.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../ui/category_look.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/text_styles.dart';
import 'category_cards.dart';

/// What is bought again and again, each on a card of its own.
class UsualTiles extends ConsumerWidget {
  const UsualTiles({
    required this.chips,
    required this.onTap,
    required this.onMore,
    super.key,
  });

  final List<UsualChip> chips;
  final ValueChanged<UsualChip> onTap;

  /// Why it is there and how to be rid of it, after a long press.
  final ValueChanged<UsualChip> onMore;

  static const _gap = 10.0;

  static String _nameOf(Texts texts, UsualChip chip) => chip.usual.label.isEmpty
      ? categoryName(
          texts,
          name: chip.category.name,
          builtIn: chip.category.builtIn,
        )
      : chip.usual.label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final texts = Texts.of(context);
    final format = ref.watch(moneyFormatProvider);
    final styles = TextStyles.of(context);
    final columns = hasLargeText(context) ? 1 : 2;
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - _gap * (columns - 1)) / columns;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [
            for (final chip in chips)
              SizedBox(
                key: ValueKey(chip.usual.key),
                width: width,
                child: MergeSemantics(
                  child: Semantics(
                    button: true,
                    label: usualLabel(texts, chip, format),
                    customSemanticsActions: {
                      CustomSemanticsAction(label: texts.more): () =>
                          onMore(chip),
                    },
                    child: TapCard(
                      radius: 18,
                      onTap: () => onTap(chip),
                      onLongPress: () => onMore(chip),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 60),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: ExcludeSemantics(
                            child: Row(
                              children: [
                                IconPicture(
                                  categoryIcon(
                                    icon: chip.category.icon,
                                    builtIn: chip.category.builtIn,
                                  ),
                                  size: 34,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      WholeWords(
                                        _nameOf(texts, chip),
                                        styles.rowTitle,
                                        child: Text(
                                          _nameOf(texts, chip),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: styles.rowTitle,
                                        ),
                                      ),
                                      if (chip.usual.amount case final amount?
                                          when !format.isHidden)
                                        Text(
                                          format(amount),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: styles.bodySoft,
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
