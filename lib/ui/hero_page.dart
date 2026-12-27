import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';
import 'theme.dart';

/// A page that starts with an ink room, in both themes, and has its cards below.
///
/// The title row stays at the top while the rest scrolls, and stays ink, so the
/// clock of the phone is always readable above it. Pages that can be left have a
/// back button and a smaller title.
class HeroPage extends StatefulWidget {
  const HeroPage({
    required this.title,
    required this.slivers,
    this.shortTitle,
    this.note,
    this.isTitleLive = false,
    this.actions = const [],
    this.leading,
    this.hero,
    this.space = 12,
    this.scene,
    this.folded,
    this.overlapping,
    this.overlap = 40,
    this.cardGap = 10,
    this.footer,
    this.controller,
    super.key,
  });

  /// No wider than this, on a tablet.
  static const widest = 720.0;

  final String title;

  /// Keeps the title on one line, for a page whose title changes while it is
  /// looked at. It shows where [title] would have to shrink a lot.
  final String? shortTitle;

  /// A second line below the title, such as the dates of the month.
  final String? note;

  /// Reads the title out when it changes, for pages with a button for another
  /// month.
  final bool isTitleLive;

  /// At the end of the title row. The settings are always the last one.
  final List<Widget> actions;

  /// In place of the back button.
  final Widget? leading;

  /// What the page is about, below the title row. It gets the dark colours by
  /// itself.
  final Widget? hero;

  /// Between the end of [hero] and the end of the ink.
  final double space;

  /// A picture over the whole ink, from the top of the phone, such as the
  /// sunset of a trip.
  final HeroScene? scene;

  /// The short form of [hero]. It slides out below the title row while the hero
  /// leaves the screen.
  final Widget? folded;

  /// A card of the page that lies over the end of the ink by [overlap]. It has
  /// the colours of the page. Once it is null it folds away, and what is below
  /// moves up.
  final Widget? overlapping;
  final double overlap;

  /// Between the end of [hero] and [overlapping].
  final double cardGap;

  /// Everything below the hero.
  final List<Widget> slivers;

  /// Buttons that stay at the bottom, for pages without the bar.
  final Widget? footer;

  final ScrollController? controller;

  /// How far the hero has been scrolled away: 0 when it is open and 1 when only
  /// the title row and [folded] are left. For what follows the finger.
  static ValueListenable<double> foldOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Fold>()?.fold ??
      const AlwaysStoppedAnimation(0);

  @override
  State<HeroPage> createState() => _HeroPageState();
}

/// Paints the ink of a [HeroPage]. The page rounds its corners.
abstract class HeroScene {
  const HeroScene();

  /// Tells when to paint again.
  Listenable? get repaint;

  /// [size] is the whole ink from the top of the phone. The hero begins at
  /// [top], below the row with the title.
  void paint(Canvas canvas, Size size, double top);
}

class _HeroPageState extends State<HeroPage>
    with SingleTickerProviderStateMixin {
  final _page = GlobalKey();
  final _header = GlobalKey();
  final _content = GlobalKey();
  final _folded = GlobalKey();

  final _offset = ValueNotifier<double>(0);
  final _pulled = ValueNotifier<double>(0);
  final _fold = ValueNotifier<double>(0);

  late final _cardSize = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 250),
    value: widget.overlapping == null ? 0 : 1,
  );

  /// Stays while it folds away.
  late Widget? _card = widget.overlapping;

  @override
  void didUpdateWidget(HeroPage old) {
    super.didUpdateWidget(old);
    if (widget.overlapping case final card?) _card = card;
    final end = widget.overlapping == null ? 0.0 : 1.0;
    if (MediaQuery.disableAnimationsOf(context)) {
      _cardSize.value = end;
    } else if ((widget.overlapping == null) != (old.overlapping == null)) {
      _cardSize.animateTo(end, curve: Curves.easeInOutCubic);
    }
  }

  @override
  void dispose() {
    _cardSize.dispose();
    _offset.dispose();
    _pulled.dispose();
    _fold.dispose();
    super.dispose();
  }

  bool _follow(Notification notification) {
    final metrics = switch (notification) {
      ScrollUpdateNotification(depth: 0, :final metrics) => metrics,
      ScrollMetricsNotification(depth: 0, :final metrics) => metrics,
      _ => null,
    };
    if (metrics == null || metrics.axis != Axis.vertical) return false;
    _offset.value = metrics.pixels;
    _pulled.value = math.max(-metrics.pixels, 0.0);
    final way = _heightOf(_content) + _below - _foldedHeight;
    _fold.value = way <= 0 ? 0 : (metrics.pixels / way).clamp(0.0, 1.0);
    return false;
  }

  /// How far the ink reaches below the hero, under the card.
  double get _below => widget.overlap * _cardSize.value;

  /// A page can lose its short form while it is scrolled down, and what has just
  /// been taken away must not be measured.
  double get _foldedHeight => widget.folded == null ? 0 : _heightOf(_folded);

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final hasBack =
        widget.leading != null || (ModalRoute.canPopOf(context) ?? false);
    final ground = _Ground(palette: palette, scene: widget.scene);

    return AnnotatedRegion(
      value: barIconsFor(palette.hero),
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            key: _page,
            child: CustomPaint(painter: PagePainter(palette)),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            bottomNavigationBar: widget.footer == null
                ? null
                : _Footer(child: widget.footer!),
            body: LayoutBuilder(
              builder: (context, box) {
                // Clear of the camera of a phone on its side.
                final edges = MediaQuery.paddingOf(context);
                final side = math.max(
                  (box.maxWidth - HeroPage.widest) / 2,
                  math.max(edges.left, edges.right),
                );
                final fades = widget.footer == null && hasBack;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    _Fold(
                      fold: _fold,
                      child: NotificationListener<Notification>(
                        onNotification: _follow,
                        child: CustomScrollView(
                          controller: widget.controller,
                          slivers: [
                            PinnedHeaderSliver(
                              child: HeroColours(
                                child: _pinned(ground, side, hasBack),
                              ),
                            ),
                            SliverToBoxAdapter(child: _hero(ground, side)),
                            SliverPadding(
                              padding: EdgeInsets.fromLTRB(
                                side,
                                0,
                                side,
                                MediaQuery.paddingOf(context).bottom +
                                    (fades ? 52 : 24),
                              ),
                              // What is in it need not keep clear of the bar
                              // a second time.
                              sliver: MediaQuery.removePadding(
                                context: context,
                                removeBottom: true,
                                child: SliverMainAxisGroup(
                                  slivers: widget.slivers,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (fades)
                      const Align(
                        alignment: Alignment.bottomCenter,
                        child: _LowFade(),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _pinned(_Ground ground, double side, bool hasBack) => Stack(
    key: _header,
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: CustomPaint(
          painter: _HeaderGround(
            ground: ground,
            page: _page,
            content: _content,
            folded: () => _foldedHeight,
            below: () => _below,
            offset: _offset,
            fold: _fold,
          ),
        ),
      ),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: side),
        child: _TitleRow(
          title: widget.title,
          shortTitle: widget.shortTitle,
          note: widget.note,
          isLive: widget.isTitleLive,
          leading: widget.leading ?? (hasBack ? const _BackButton() : null),
          actions: widget.actions,
        ),
      ),
      if (widget.folded case final folded?)
        Positioned(
          left: side,
          right: side,
          bottom: 0,
          child: FractionalTranslation(
            translation: const Offset(0, 1),
            // The hero already says all of this.
            child: ExcludeSemantics(
              child: IgnorePointer(
                child: ValueListenableBuilder(
                  valueListenable: _fold,
                  // Not even its light is there before it comes out.
                  builder: (context, fold, child) => ClipRect(
                    clipper: _FoldedClip(_slideOf(fold)),
                    child: Opacity(
                      opacity: _slideOf(fold) > 0 ? 1 : 0,
                      child: FractionalTranslation(
                        translation: Offset(0, _slideOf(fold) - 1),
                        child: child,
                      ),
                    ),
                  ),
                  child: KeyedSubtree(key: _folded, child: folded),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget _hero(_Ground ground, double side) => AnimatedBuilder(
    animation: _cardSize,
    builder: (context, _) {
      final size = _cardSize.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            key: _content,
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: _ScrollingGround(
                      ground: ground,
                      header: _header,
                      below: _below,
                      pulled: _pulled,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  side,
                  0,
                  side,
                  ui.lerpDouble(widget.space, widget.cardGap, size)!,
                ),
                child: HeroColours(
                  child: Material(
                    type: MaterialType.transparency,
                    child: SizedBox(width: double.infinity, child: widget.hero),
                  ),
                ),
              ),
            ],
          ),
          if (size > 0 && _card != null)
            ClipRect(
              // Only while it folds. The shadow of the card is outside of it.
              clipBehavior: size < 1 ? Clip.hardEdge : Clip.none,
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: size,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: side),
                  child: _card,
                ),
              ),
            ),
        ],
      );
    },
  );
}

double _heightOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject() as RenderBox?;
  return box != null && box.hasSize ? box.size.height : 0;
}

/// The short form only comes once most of the hero has gone.
double _slideOf(double fold) => ((fold - 0.55) / 0.45).clamp(0.0, 1.0);

/// Hides the short form behind the title row until it has come out. Its light
/// then reaches a little above it, or it would end in a straight line.
class _FoldedClip extends CustomClipper<Rect> {
  const _FoldedClip(this.slide);

  final double slide;

  @override
  Rect getClip(Size size) => Rect.fromLTRB(
    0,
    -30 * ((slide - 0.85) / 0.15).clamp(0.0, 1.0),
    size.width,
    size.height,
  );

  @override
  bool shouldReclip(_FoldedClip old) => old.slide != slide;
}

class _Fold extends InheritedWidget {
  const _Fold({required this.fold, required super.child});

  final ValueListenable<double> fold;

  @override
  bool updateShouldNotify(_Fold old) => old.fold != fold;
}

/// What a hero stands on. The part that scrolls and the title row that stays
/// both draw it, so that no seam shows between them.
class _Ground {
  const _Ground({required this.palette, required this.scene});

  final Palette palette;
  final HeroScene? scene;

  /// [top] is where the hero begins, below the title row. [veil] darkens a
  /// picture, so that the title is readable on every part of it.
  void paint(Canvas canvas, Size size, {required double top, double veil = 0}) {
    HeroPainter(palette).paint(canvas, size);
    final scene = this.scene;
    if (scene == null) return;
    canvas.save();
    if (!palette.isDark) {
      const corner = Radius.circular(Radii.hero);
      canvas.clipRRect(
        RRect.fromRectAndCorners(
          Offset.zero & size,
          bottomLeft: corner,
          bottomRight: corner,
        ),
      );
    }
    scene.paint(canvas, size, top);
    if (veil > 0) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = palette.hero.background.withValues(alpha: veil),
      );
    }
    canvas.restore();
  }
}

/// The ground behind the hero. It starts a title row higher than the hero, and
/// higher still while the page is pulled down.
class _ScrollingGround extends CustomPainter {
  _ScrollingGround({
    required this.ground,
    required this.header,
    required this.below,
    required this.pulled,
  }) : super(repaint: Listenable.merge([pulled, ground.scene?.repaint]));

  final _Ground ground;
  final GlobalKey header;
  final double below;
  final ValueListenable<double> pulled;

  @override
  void paint(Canvas canvas, Size size) {
    final above = _heightOf(header) + pulled.value;
    canvas
      ..save()
      ..translate(0, -above);
    ground.paint(
      canvas,
      Size(size.width, above + size.height + below),
      top: above,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ScrollingGround old) => true;
}

/// The same ground again behind the title row, once something scrolls below it.
/// When the hero has gone, its round lower edge stays here.
class _HeaderGround extends CustomPainter {
  _HeaderGround({
    required this.ground,
    required this.page,
    required this.content,
    required this.folded,
    required this.below,
    required this.offset,
    required this.fold,
  }) : super(repaint: Listenable.merge([offset, fold, ground.scene?.repaint]));

  final _Ground ground;
  final GlobalKey page;
  final GlobalKey content;
  final ValueGetter<double> folded;
  final ValueGetter<double> below;
  final ValueListenable<double> offset;
  final ValueListenable<double> fold;

  @override
  void paint(Canvas canvas, Size size) {
    if (offset.value <= 0) return;
    final palette = ground.palette;
    final whole = size.height + _heightOf(content) + below();
    final left = size.height + folded();
    final hasGone = whole - offset.value <= left;
    final shown = size.height + folded() * (hasGone ? 1 : _slideOf(fold.value));

    canvas.save();
    // Past the end only the shadow of the light theme follows.
    if (palette.isDark || !hasGone) {
      canvas.clipRect(Rect.fromLTWH(0, 0, size.width, shown));
    }
    if (palette.isDark) {
      PagePainter(palette).paint(canvas, Size(size.width, _heightOf(page)));
    }
    canvas.translate(0, -math.min(offset.value, math.max(whole - left, 0.0)));
    ground.paint(
      canvas,
      Size(size.width, math.max(whole, left)),
      top: size.height,
      veil: 0.55 * math.min(offset.value / 40, 1),
    );
    canvas.restore();

    // In the dark the ink has no edge of its own.
    if (palette.isDark) {
      final line = palette.hero.line;
      final seen = math.min(offset.value / 24, 1.0);
      canvas.drawRect(
        Rect.fromLTWH(0, shown - 1, size.width, 1),
        Paint()..color = line.withValues(alpha: line.a * seen),
      );
    }
  }

  @override
  bool shouldRepaint(_HeaderGround old) => true;
}

class _TitleRow extends StatelessWidget {
  const _TitleRow({
    required this.title,
    required this.shortTitle,
    required this.note,
    required this.isLive,
    required this.leading,
    required this.actions,
  });

  final String title;
  final String? shortTitle;
  final String? note;
  final bool isLive;
  final Widget? leading;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return SafeArea(
      // The page keeps clear of the sides itself.
      left: false,
      right: false,
      bottom: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: leading == null ? 22 : 8,
            end: 10,
          ),
          child: IconTheme.merge(
            data: IconThemeData(color: styles.ink),
            child: Row(
              children: [
                ?leading,
                if (leading != null) const SizedBox(width: 2),
                Expanded(
                  // It is large already, and has to leave room for the buttons.
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          liveRegion: isLive,
                          namesRoute:
                              Theme.of(context).platform != TargetPlatform.iOS,
                          child: _Title(
                            title,
                            short: shortTitle,
                            style: leading == null
                                ? styles.monthTitle
                                : styles.pageTitle,
                          ),
                        ),
                        if (note case final note?)
                          Text(
                            note,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: styles.rowDetail,
                          ),
                      ],
                    ),
                  ),
                ),
                ...actions,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text, {required this.short, required this.style});

  final String text;
  final String? short;
  final TextStyle style;

  bool _nearlyFits(BuildContext context, double width) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: MediaQuery.boldTextOf(context)
            ? style.copyWith(fontWeight: FontWeight.bold)
            : style,
      ),
      textScaler: MediaQuery.textScalerOf(context),
      textDirection: Directionality.of(context),
    )..layout();
    final wanted = painter.width;
    painter.dispose();
    return wanted * 0.8 <= width;
  }

  @override
  Widget build(BuildContext context) => short == null
      ? Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: style)
      : LayoutBuilder(
          builder: (context, size) => FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: _nearlyFits(context, size.maxWidth)
                ? Text(text, style: style)
                : Text(short!, semanticsLabel: text, style: style),
          ),
        );
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => Navigator.maybePop(context),
    icon: const LineIcon(AppIcon.back),
    tooltip: Texts.of(context).back,
  );
}

/// What scrolls fades out behind the buttons at the bottom.
class _Footer extends StatelessWidget {
  const _Footer({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: Palette.of(context).bottomFade(solidAt: 0.3),
    ),
    child: SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 22),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: HeroPage.widest),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
            child: child,
          ),
        ),
      ),
    ),
  );
}

class _LowFade extends StatelessWidget {
  const _LowFade();

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: Palette.of(context).bottomFade(solidAt: 0.8),
      ),
      child: const SizedBox(height: 60, width: double.infinity),
    ),
  );
}
