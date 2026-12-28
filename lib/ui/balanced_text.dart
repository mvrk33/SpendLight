import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Makes the lines of the text in it about as long as each other, so that no
/// word is left alone on the last one. It takes the same room as the text alone.
/// For sentences, not for names in a row.
class Balanced extends SingleChildRenderObjectWidget {
  const Balanced({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderBalanced();
}

class _RenderBalanced extends RenderShiftedBox {
  _RenderBalanced() : super(null);

  /// The narrowest width in which the text is as high as in all of the room.
  BoxConstraints _fit(
    BoxConstraints constraints,
    double Function(BoxConstraints room) heightIn,
  ) {
    final room = constraints.loosen();
    final child = this.child!;
    final whole = room.maxWidth;
    if (!whole.isFinite ||
        child.getMaxIntrinsicWidth(double.infinity) <= whole) {
      return room;
    }
    final height = heightIn(room);
    if (!height.isFinite) return room;
    var most = whole;
    // Below this, words would be broken.
    var least = child.getMinIntrinsicWidth(double.infinity);
    while (most - least > 3) {
      final half = (least + most) / 2;
      if (heightIn(room.copyWith(maxWidth: half)) <= height) {
        most = half;
      } else {
        least = half;
      }
    }
    // Letters stay sharper on whole pixels.
    return room.copyWith(maxWidth: math.min(most.ceilToDouble(), whole));
  }

  /// The text itself, which knows more than its size.
  RenderParagraph? get _text {
    RenderObject? found = child;
    while (found != null && found is! RenderParagraph) {
      RenderObject? next;
      found.visitChildren((inner) => next ??= inner);
      found = next;
    }
    return found as RenderParagraph?;
  }

  @override
  void performLayout() {
    final child = this.child!;
    double? width;
    child.layout(
      _fit(constraints, (room) {
        child.layout(room, parentUsesSize: true);
        width ??= child.size.width;
        // Cut off, it would always be as high.
        final isCut = _text?.didExceedMaxLines ?? false;
        return isCut ? double.infinity : child.size.height;
      }),
      parentUsesSize: true,
    );
    size = constraints.constrain(
      Size(width ?? child.size.width, child.size.height),
    );
    final free = size.width - child.size.width;
    final text = _text;
    final isMirrored = text?.textDirection == TextDirection.rtl;
    (child.parentData! as BoxParentData).offset = Offset(
      text?.textAlign == TextAlign.center
          ? (free / 2).floorToDouble()
          : isMirrored
          ? free
          : 0,
      0,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(child!.getDryLayout(constraints.loosen()));
}
