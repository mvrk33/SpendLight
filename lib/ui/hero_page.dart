import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'nav_bar.dart';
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
    this.liftsFooter = false,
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

  /// The short form of [hero]. It slides out below the title row once most of
  /// the hero has left the screen.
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

  /// Keeps [footer] above the keyboard, for a page with one field to save.
  /// Where that leaves too little of the page, the keyboard covers it.
  final bool liftsFooter;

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

class _HeroPageState extends State<HeroPage> with TickerProviderStateMixin {
  final _page = GlobalKey();
  final _header = GlobalKey();
  final _content = GlobalKey();
  final _folded = GlobalKey();
  final _footer = GlobalKey();

  final _offset = ValueNotifier<double>(0);
  final _pulled = ValueNotifier<double>(0);
  final _fold = ValueNotifier<double>(0);

  /// On a low screen the hero reaches down behind the buttons.
  final _isFooterOnHero = ValueNotifier(false);

  /// How far [HeroPage.folded] is out. Not tied to the finger, or it would stay
  /// half hidden wherever the page comes to rest.
  late final _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  );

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
    _slide.dispose();
    _offset.dispose();
    _pulled.dispose();
    _fold.dispose();
    _isFooterOnHero.dispose();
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
    _isFooterOnHero.value =
        _pageBelowHero(metrics.viewportDimension) < _heightOf(_footer) / 2;
    final isOut = _fold.value > 0.7;
    if (isOut != _slide.isForwardOrCompleted) {
      isOut ? _slide.forward() : _slide.reverse();
    }
    return false;
  }

  /// How much of the page shows on a screen of this height.
  double _pageBelowHero(double height) =>
      height -
      _heightOf(_header) -
      _heightOf(_content) -
      _below +
      _offset.value;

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
    final footer = widget.footer;
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;
    final isLifted = widget.liftsFooter && isTyping;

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
            bottomNavigationBar: footer == null || isLifted
                ? null
                : ValueListenableBuilder(
                    valueListenable: _isFooterOnHero,
                    builder: (context, isOnHero, child) =>
                        isOnHero ? HeroColours(child: child!) : child!,
                    child: _Footer(key: _footer, child: footer),
                  ),
            body: LayoutBuilder(
              builder: (context, box) {
                final side = _sideOf(context, box.maxWidth);
                final below = MediaQuery.paddingOf(context).bottom;
                // Without a way back it is a page of the bar, and nothing of it
                // shows behind the tabs.
                final behindBar = NavBar.heightOf(context);
                final isAboveBar = !hasBack && below > behindBar - 1;
                final (fade, solidAt) = isAboveBar
                    ? (behindBar, NavBar.fade / behindBar)
                    : (60.0, 0.8);
                // The keyboard ends the page, and a fade would lie on the field.
                final fades =
                    footer == null && !isTyping && (hasBack || isAboveBar);
                final page = Stack(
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
                                below + (fades && hasBack ? 52 : 24),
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
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: IgnorePointer(
                          child: CustomPaint(
                            size: Size(box.maxWidth, fade),
                            painter: _LowFade(
                              palette: palette,
                              solidAt: solidAt,
                              pageBelowHero: () =>
                                  _pageBelowHero(box.maxHeight),
                              repaint: Listenable.merge([_offset, _cardSize]),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
                // Always in a column, so that the field stays the same one and
                // keeps the keyboard it has opened.
                return Column(
                  children: [
                    Expanded(child: page),
                    if (footer != null && isLifted && box.maxHeight >= 320)
                      _Footer(room: 12, child: footer),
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
            slide: _slide,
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
                  valueListenable: _slide,
                  // Not even its light is there before it comes out.
                  builder: (context, slide, child) => ClipRect(
                    clipper: _FoldedClip(slide),
                    child: Opacity(
                      opacity: slide > 0 ? 1 : 0,
                      child: FractionalTranslation(
                        translation: Offset(0, slide - 1),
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

/// Free at both sides. The same on both, so that a camera at one side of a phone
/// that lies on its side does not push the page out of the middle.
double _sideOf(BuildContext context, double width) {
  final sides = MediaQuery.paddingOf(context);
  return [
    (width - HeroPage.widest) / 2,
    sides.left,
    sides.right,
  ].reduce(math.max);
}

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
    required this.slide,
  }) : super(repaint: Listenable.merge([offset, slide, ground.scene?.repaint]));

  final _Ground ground;
  final GlobalKey page;
  final GlobalKey content;
  final ValueGetter<double> folded;
  final ValueGetter<double> below;
  final ValueListenable<double> offset;
  final ValueListenable<double> slide;

  @override
  void paint(Canvas canvas, Size size) {
    if (offset.value <= 0) return;
    final palette = ground.palette;
    final whole = size.height + _heightOf(content) + below();
    final folded = this.folded();
    final left = size.height + folded;
    final hasGone = whole - offset.value <= left;
    final shown = size.height + folded * (hasGone ? 1 : slide.value);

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
      // The page has taken care of the sides.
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
  const _Footer({required this.child, this.room = 22, super.key});

  final Widget child;

  /// Between the buttons and what is below them.
  final double room;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      gradient: Palette.of(context).bottomFade(solidAt: 0.3),
    ),
    child: SafeArea(
      left: false,
      right: false,
      top: false,
      minimum: EdgeInsets.only(bottom: room),
      child: LayoutBuilder(
        builder: (context, box) {
          final side = _sideOf(context, box.maxWidth) + 20;
          return Padding(
            padding: EdgeInsets.fromLTRB(side, 24, side, 0),
            child: child,
          );
        },
      ),
    ),
  );
}

/// Lets the page end softly. On a low screen the hero can reach down here. Its
/// part then fades into the dark, because a light page would lie on it like fog.
class _LowFade extends CustomPainter {
  _LowFade({
    required this.palette,
    required this.solidAt,
    required this.pageBelowHero,
    required Listenable repaint,
  }) : super(repaint: repaint);

  final Palette palette;

  /// Where nothing of the page can be seen any more, from 0 at the top.
  final double solidAt;

  /// How much of the page shows between the hero and the end of the screen.
  final ValueGetter<double> pageBelowHero;

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    void fade(Palette palette) => canvas.drawRect(
      whole,
      Paint()
        ..shader = palette.bottomFade(solidAt: solidAt).createShader(whole),
    );

    final end = size.height - pageBelowHero();
    if (end <= 0 || palette.isDark) return fade(palette);
    const corner = Radius.circular(Radii.hero);
    final hero = RRect.fromLTRBAndCorners(
      0,
      -2 * Radii.hero,
      size.width,
      end,
      bottomLeft: corner,
      bottomRight: corner,
    );
    canvas
      ..clipRect(whole)
      ..save()
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(hero.outerRect.expandToInclude(whole))
          ..addRRect(hero),
      );
    fade(palette);
    canvas
      ..restore()
      ..clipRRect(hero);
    fade(palette.hero);
  }

  @override
  bool shouldRepaint(_LowFade old) => true;
}
