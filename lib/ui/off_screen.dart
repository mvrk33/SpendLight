import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'palette.dart';
import 'scripts.dart';
import 'theme.dart';

/// A drawn page: four bytes for each point, and what a screen reader would say.
typedef DrawnPage = ({Uint8List rgba, int width, int height, String words});

/// Draws widgets for paper, where nobody sees it: in light colours, and with
/// letters of the usual size, whatever this phone is set to.
///
/// It has nothing of the page it was made on but the language, so a widget in it
/// cannot use a provider.
class OffScreen {
  OffScreen(BuildContext context)
    : _view = View.of(context),
      _locale = Localizations.localeOf(context),
      _direction = Directionality.of(context);

  final ui.FlutterView _view;
  final Locale _locale;
  final TextDirection _direction;
  late final _theme = themeFor(
    Palette.day,
    script: Script.of(_locale.languageCode),
  );

  /// How high [child] is on paper as wide as [width].
  double heightOf(Widget child, double width) {
    final tree = _Tree(this, child, BoxConstraints.tightFor(width: width));
    try {
      return tree.size.height;
    } finally {
      tree.dispose();
    }
  }

  /// [sharpness] is how many points there are for each of [size].
  Future<DrawnPage> draw(
    Widget page, {
    required Size size,
    required double sharpness,
  }) async {
    final tree = _Tree(
      this,
      ColoredBox(color: const Color(0xFFFFFFFF), child: page),
      BoxConstraints.tight(size),
    );
    try {
      final words = tree.words();
      final image = await tree.toImage(sharpness);
      try {
        final bytes = await image.toByteData();
        return (
          rgba: Uint8List.sublistView(bytes!),
          width: image.width,
          height: image.height,
          words: words,
        );
      } finally {
        image.dispose();
      }
    } finally {
      tree.dispose();
    }
  }

  Widget _around(Widget child, BoxConstraints constraints) => MediaQuery(
    data: MediaQueryData(
      size: Size(constraints.maxWidth, constraints.constrainHeight(1123)),
      disableAnimations: true,
    ),
    child: Localizations(
      locale: _locale,
      delegates: Texts.localizationsDelegates,
      child: Directionality(
        textDirection: _direction,
        child: Theme(
          data: _theme,
          child: Material(type: MaterialType.transparency, child: child),
        ),
      ),
    ),
  );
}

/// Widgets with everything that builds, lays out and paints them, apart from
/// that of the app.
class _Tree {
  _Tree(OffScreen room, Widget child, BoxConstraints constraints) {
    _root = RenderView(
      view: room._view,
      configuration: ViewConfiguration(
        logicalConstraints: constraints,
        physicalConstraints: constraints,
      ),
      child: _paper,
    );
    _pipeline.rootNode = _root;
    _root.prepareInitialFrame();
    _element = _show(room._around(child, constraints));
    _pipeline
      ..flushLayout()
      ..flushCompositingBits()
      ..flushPaint();
  }

  final _focus = FocusManager();
  late final _owner = BuildOwner(focusManager: _focus);
  final _pipeline = PipelineOwner(
    // Read from the tree itself, and never told to the phone.
    onSemanticsUpdate: (update) => update.dispose(),
  );
  final _paper = RenderRepaintBoundary();
  late final RenderView _root;
  late final RenderObjectToWidgetElement<RenderBox> _element;

  Size get size => _paper.size;

  RenderObjectToWidgetElement<RenderBox> _show(
    Widget child, [
    RenderObjectToWidgetElement<RenderBox>? element,
  ]) {
    final shown = RenderObjectToWidgetAdapter<RenderBox>(
      container: _paper,
      child: child,
    ).attachToRenderTree(_owner, element);
    _owner
      ..buildScope(shown)
      ..finalizeTree();
    return shown;
  }

  Future<ui.Image> toImage(double sharpness) =>
      _paper.toImage(pixelRatio: sharpness);

  /// Line by line, in the order it is read.
  String words() {
    _pipeline.attach(_AsForReader());
    try {
      _root.scheduleInitialSemantics();
      _pipeline.flushSemantics();
      final lines = <String>[];
      bool read(SemanticsNode node) {
        final label = node.label.trim();
        if (label.isNotEmpty) lines.add(label.replaceAll('\n', ', '));
        node.visitChildren(read);
        return true;
      }

      if (_pipeline.semanticsOwner?.rootSemanticsNode case final root?) {
        read(root);
      }
      return lines.join('\n');
    } finally {
      _pipeline.detach();
    }
  }

  void dispose() {
    // So that every widget in it is told.
    _show(const SizedBox.shrink(), _element);
    _pipeline.rootNode = null;
    _root.dispose();
    _paper.dispose();
    _pipeline.dispose();
    _focus.dispose();
  }
}

/// Makes a tree describe itself as for a screen reader, also when none is on.
class _AsForReader extends ChangeNotifier implements PipelineManifold {
  @override
  bool get semanticsEnabled => true;

  @override
  void requestVisualUpdate() {}
}
