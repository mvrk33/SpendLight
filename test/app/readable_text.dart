import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Like [textContrastGuideline], with the same limits, but it also understands
/// text on a gradient.
///
/// That one compares the two most frequent colours. On a gradient nearly every
/// dot has a shade of its own, so the soft edge of the letters can be the most
/// frequent dark colour. Whether it is depends on how a computer draws letters.
/// So a text that fails is measured again, with shades that are nearly the same
/// counted as one, and only fails when it is hard to read both ways.
class ReadableText extends AccessibilityGuideline {
  const ReadableText();

  @override
  String get description => 'Text should stand out from what is behind it';

  @override
  Future<Evaluation> evaluate(WidgetTester tester) async {
    var result = const Evaluation.pass();
    for (final view in tester.binding.renderViews) {
      final layer = view.debugLayer! as OffsetLayer;
      final ratio = 1 / view.flutterView.devicePixelRatio;
      late ui.Image image;
      final bytes = await tester.binding.runAsync(() async {
        image = await layer.toImage(view.paintBounds, pixelRatio: ratio);
        return image.toByteData();
      });
      final root = view.owner!.semanticsOwner!.rootSemanticsNode!;
      result += _node(root, view, image, bytes!.buffer.asUint8List());
      image.dispose();
    }
    return result;
  }

  Evaluation _node(
    SemanticsNode node,
    RenderView view,
    ui.Image image,
    List<int> dots,
  ) {
    var result = const Evaluation.pass();
    final flags = node.flagsCollection;
    if (node.isInvisible ||
        node.isMergedIntoParent ||
        flags.isHidden ||
        flags.isEnabled == ui.Tristate.isFalse) {
      return result;
    }
    node.visitChildren((child) {
      result += _node(child, view, image, dots);
      return true;
    });
    final data = node.getSemanticsData();
    final text = data.label.isEmpty ? data.value : data.label;
    if (data.flagsCollection.scopesRoute || text.trim().isEmpty) return result;

    var place = node.rect;
    for (SemanticsNode? at = node; at != null; at = at.parent) {
      if (at.transform case final transform?) {
        place = MatrixUtils.transformRect(transform, place);
      }
    }
    final scale = view.flutterView.devicePixelRatio;
    for (final element in find.text(text).hitTestable().evaluate()) {
      final box = element.renderObject! as RenderBox;
      final toScreen = box.getTransformTo(null);
      final area = MatrixUtils.transformRect(toScreen, box.paintBounds);
      final onDevice = Rect.fromLTRB(
        area.left * scale,
        area.top * scale,
        area.right * scale,
        area.bottom * scale,
      );
      final shared = place.intersect(onDevice);
      if (shared.width <= 0 || shared.height <= 0) continue;
      final style = switch (element.widget) {
        Text(:final style) when style == null || style.inherit =>
          DefaultTextStyle.of(element).style.merge(style),
        Text(:final style) => style!,
        EditableText(:final style) => style,
        _ => const TextStyle(),
      };
      final size = style.fontSize ?? 12;
      final isLarge =
          size >= 18 || size >= 14 && style.fontWeight == FontWeight.bold;
      final least = isLarge ? 3.0 : 4.5;
      final contrast = contrastIn(
        dots,
        width: image.width,
        area: MatrixUtils.transformRect(toScreen, box.paintBounds.inflate(4))
            .intersect(
              Rect.fromLTWH(
                0,
                0,
                image.width.toDouble(),
                image.height.toDouble(),
              ),
            ),
      );
      if (contrast == null || contrast >= least - 0.01) continue;
      result += Evaluation.fail(
        '"$text" has a contrast of ${contrast.toStringAsFixed(2)} and needs '
        '$least at a size of $size.\n',
      );
    }
    return result;
  }

  /// The contrast between the most frequent light and dark colour of [area]. Null
  /// when nothing of it is in sight.
  @visibleForTesting
  static double? contrastIn(
    List<int> dots, {
    required int width,
    required Rect area,
  }) {
    if (area.width <= 0 || area.height <= 0) return null;
    // Neighbours of a gradient differ by one or two steps of 256.
    return max(
      _contrast(dots, width: width, area: area, step: 1),
      _contrast(dots, width: width, area: area, step: 16),
    );
  }

  static double _contrast(
    List<int> dots, {
    required int width,
    required Rect area,
    required int step,
  }) {
    final groups = <int, _Shades>{};
    for (var y = area.top.floor(); y < area.bottom.ceil(); y++) {
      for (var x = area.left.floor(); x < area.right.ceil(); x++) {
        final at = (y * width + x) * 4;
        final (r, g, b) = (dots[at], dots[at + 1], dots[at + 2]);
        final key = (r ~/ step) << 16 | (g ~/ step) << 8 | b ~/ step;
        (groups[key] ??= _Shades()).add(r, g, b);
      }
    }
    final count = groups.values.fold(0, (sum, group) => sum + group.count);
    final average =
        groups.values.fold(0.0, (sum, g) => sum + g.lightness * g.count) /
        count;
    _Shades? light;
    _Shades? dark;
    for (final group in groups.values) {
      if (group.lightness <= average) {
        if (group.count > (dark?.count ?? 0)) dark = group;
      } else if (group.count > (light?.count ?? 0)) {
        light = group;
      }
    }
    if (light == null || dark == null) return 1;
    return (light.colour.computeLuminance() + 0.05) /
        (dark.colour.computeLuminance() + 0.05);
  }
}

/// Colours that are nearly the same.
class _Shades {
  var count = 0;
  var _red = 0;
  var _green = 0;
  var _blue = 0;

  void add(int red, int green, int blue) {
    count++;
    _red += red;
    _green += green;
    _blue += blue;
  }

  Color get colour => Color.fromARGB(
    255,
    (_red / count).round(),
    (_green / count).round(),
    (_blue / count).round(),
  );

  late final lightness = HSLColor.fromColor(colour).lightness;
}
