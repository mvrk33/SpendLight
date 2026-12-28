import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/month_range.dart';
import '../../domain/suggestions.dart';
import '../../l10n/app_localizations.dart';
import '../../state/month_hints.dart';
import '../../state/providers.dart';
import '../../state/suggestion_texts.dart';
import '../../state/suggestions.dart';
import '../../ui/buttons.dart';
import '../../ui/drawing.dart';
import '../../ui/icons.dart';
import '../../ui/lamp_colours.dart';
import '../../ui/money_text.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';
import '../../ui/text_styles.dart';
import '../../ui/balanced_text.dart';

/// Where the range at the foot of the ledger comes from.
class RangeSheet extends ConsumerStatefulWidget {
  const RangeSheet({super.key});

  @override
  ConsumerState<RangeSheet> createState() => _RangeSheetState();
}

class _RangeSheetState extends ConsumerState<RangeSheet> with SavesOnce {
  /// Kept while the sheet closes after it was turned off.
  MonthRange? _range;

  Future<void> _stop() async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final undo = await ref.read(suggestionActionsProvider).stop({
      SuggestionKind.range,
    });
    showUndo(messenger, texts, texts.suggestionsStopped, undo);
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final format = ref.watch(moneyFormatProvider);
    final data = ref.watch(shownMonthProvider).value;
    final range = _range = ref.watch(monthRangeProvider) ?? _range;
    if (range == null || data == null) {
      return SheetBody(
        title: texts.suggestRange,
        children: const [SizedBox(height: 120)],
      );
    }
    final (:lead, :text, :amounts) = rangeText(texts, range, format);
    final left = data.summary(ref.watch(todayProvider)).left;
    final details = rangeDetails(texts, range, format);
    return SheetBody(
      title: texts.suggestRange,
      spacing: 0,
      children: [
        const SizedBox(height: 6),
        Text(lead, textAlign: TextAlign.center, style: styles.label),
        const SizedBox(height: 4),
        MoneyText(
          text,
          strong: [amounts],
          textAlign: TextAlign.center,
          style: styles.label.copyWith(fontSize: 20, height: 26 / 20),
        ),
        const SizedBox(height: 20),
        _RangeBar(low: range.low, high: range.high, left: left),
        const SizedBox(height: 7),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: MoneyText(
            texts.leftSoFar(format(left)),
            style: styles.rowDetail,
          ),
        ),
        const SizedBox(height: 18),
        for (final (index, detail) in details.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                LineIcon(
                  index == 0 ? AppIcon.history : AppIcon.flag,
                  size: 20,
                  color: styles.link,
                ),
                Expanded(
                  child: Balanced(child: MoneyText(detail, style: styles.body)),
                ),
              ],
            ),
          ),
        ?saveError,
        Center(
          child: LinkButton(
            texts.rangeStop,
            isQuiet: true,
            onPressed: isSaving ? null : () => saveOnce(_stop),
          ),
        ),
      ],
    );
  }
}

/// All that is left now, and the part of it that may still be there at the end.
/// What may be over lies before a line, striped.
class _RangeBar extends StatelessWidget {
  const _RangeBar({required this.low, required this.high, required this.left});

  final int low;
  final int high;
  final int left;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: const Size(double.infinity, 26),
      painter: _RangePainter(
        low: low,
        high: high,
        left: left,
        palette: Palette.of(context),
        isRightToLeft: Directionality.of(context) == TextDirection.rtl,
      ),
    ),
  );
}

class _RangePainter extends CustomPainter {
  const _RangePainter({
    required this.low,
    required this.high,
    required this.left,
    required this.palette,
    required this.isRightToLeft,
  });

  final int low;
  final int high;
  final int left;
  final Palette palette;
  final bool isRightToLeft;

  static const _height = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (isRightToLeft) {
      canvas
        ..translate(size.width, 0)
        ..scale(-1, 1);
    }
    final from = math.min(low, 0);
    final to = math.max(left, math.max(high, 1));
    double at(int amount) => (amount - from) / (to - from) * size.width;
    const top = 3.0;
    RRect bar(double start, double end) => RRect.fromLTRBR(
      start,
      top,
      end,
      top + _height,
      const Radius.circular(6),
    );

    canvas
      ..save()
      ..clipRRect(
        RRect.fromLTRBR(
          0,
          top,
          size.width,
          top + _height,
          const Radius.circular(_height / 2),
        ),
      )
      ..drawRect(Offset.zero & size, Paint()..color = palette.track);
    if (low < 0) {
      canvas.drawRRect(
        bar(at(low), math.max(at(math.min(high, 0)) - (high > 0 ? 2 : 0), 0)),
        Paint()
          ..shader = stripes(
            palette.link,
            palette.link.withValues(alpha: 0.12),
            on: 2,
          ),
      );
    }
    if (high > 0) {
      final start = at(math.max(low, 0)) + (low < 0 ? 2 : 0);
      final end = math.max(at(high), start + 8);
      final shape = bar(start, end);
      canvas.drawRRect(
        shape,
        Paint()
          ..shader = const LinearGradient(colors: LampColours.goldBeam)
              .createShader(shape.outerRect),
      );
    }
    canvas.restore();
    if (low < 0) {
      // Nothing left, and nothing over.
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(at(0), size.height / 2),
          width: 2,
          height: size.height,
        ),
        Paint()..color = palette.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_RangePainter old) =>
      old.low != low ||
      old.high != high ||
      old.left != left ||
      old.palette != palette ||
      old.isRightToLeft != isRightToLeft;
}
