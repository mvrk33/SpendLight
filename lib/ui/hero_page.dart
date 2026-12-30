import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'money_card.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';
import 'theme.dart';

/// Marks the pages of the bar. They have a button for the settings where others
/// have the one that goes back.
class TabPlace extends InheritedWidget {
  const TabPlace({required super.child, super.key});

  static bool isAround(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TabPlace>() != null;

  @override
  bool updateShouldNotify(TabPlace old) => false;
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton();

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: () => context.push('/settings'),
    icon: const LineIcon(AppIcon.sliders),
    tooltip: Texts.of(context).settings,
  );
}

/// A page with a title, a coloured card with what it is about, and white cards
/// below that.
///
/// The title row stays at the top while the rest scrolls.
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
    this.space = 18,
    this.colour,
    this.hasOwnCard = false,
    this.isFlooded = false,
    this.before,
    this.after,
    this.onTitle,
    this.folded,
    this.overlapping,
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

  /// At the end of the title row.
  final List<Widget> actions;

  /// In place of the back button.
  final Widget? leading;

  /// What the page is about, below the title row. It gets the dark colours by
  /// itself.
  final Widget? hero;

  /// Between the end of [hero] and the end of its card.
  final double space;

  /// The colour of the card, see `CardColours`.
  final Color? colour;

  /// Whether [hero] brings its own card, or several.
  final bool hasOwnCard;

  /// Fills the whole top of the page with the colour, the title row as well. The
  /// hero then has no card.
  final bool isFlooded;

  /// Right beside the title, such as the arrows for another month.
  final Widget? before;
  final Widget? after;

  /// Makes the title a button that opens a choice.
  final VoidCallback? onTitle;

  /// The short form of [hero]. It slides out below the title row once most of
  /// the hero has left the screen.
  final Widget? folded;

  /// A white card right below the coloured one. Once it is null it folds away,
  /// and what is below moves up.
  final Widget? overlapping;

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

class _HeroPageState extends State<HeroPage> with TickerProviderStateMixin {
  final _header = GlobalKey();
  final _content = GlobalKey();
  final _folded = GlobalKey();

  final _offset = ValueNotifier<double>(0);
  final _fold = ValueNotifier<double>(0);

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
    final way = _heightOf(_content) - _foldedHeight;
    _fold.value = way <= 0 ? 0 : (metrics.pixels / way).clamp(0.0, 1.0);
    final isOut = _fold.value > 0.7;
    if (isOut != _slide.isForwardOrCompleted) {
      isOut ? _slide.forward() : _slide.reverse();
    }
    return false;
  }

  /// A page can lose its short form while it is scrolled down, and what has just
  /// been taken away must not be measured.
  double get _foldedHeight => widget.folded == null ? 0 : _heightOf(_folded);

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final hasBack =
        widget.leading != null || (ModalRoute.canPopOf(context) ?? false);
    final ground = widget.isFlooded ? _flood(context) : palette.background;
    final footer = widget.footer;
    final isTyping = MediaQuery.viewInsetsOf(context).bottom > 0;
    final isLifted = widget.liftsFooter && isTyping;

    return AnnotatedRegion(
      // The filled top is dark in both themes.
      value: barIconsFor(widget.isFlooded ? Palette.night : palette),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scaffold(
            backgroundColor: palette.background,
            extendBody: true,
            bottomNavigationBar: footer == null || isLifted
                ? null
                : _Footer(child: footer),
            body: LayoutBuilder(
              builder: (context, box) {
                final side = _sideOf(context, box.maxWidth);
                final below = MediaQuery.paddingOf(context).bottom;
                final page = _Fold(
                  fold: _fold,
                  child: NotificationListener<Notification>(
                    onNotification: _follow,
                    child: CustomScrollView(
                      controller: widget.controller,
                      slivers: [
                        PinnedHeaderSliver(
                          child: _pinned(ground, side, hasBack),
                        ),
                        SliverToBoxAdapter(child: _hero(side)),
                        SliverPadding(
                          padding: EdgeInsets.fromLTRB(
                            side,
                            0,
                            side,
                            below + 24,
                          ),
                          // What is in it need not keep clear of the bar
                          // a second time.
                          sliver: MediaQuery.removePadding(
                            context: context,
                            removeBottom: true,
                            child: SliverMainAxisGroup(slivers: widget.slivers),
                          ),
                        ),
                      ],
                    ),
                  ),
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

  Color _flood(BuildContext context) =>
      widget.colour ?? Palette.of(context).hero.background;

  /// In the light colours where the top of the page is filled.
  Widget _coloured(Widget child) => widget.isFlooded
      ? HeroColours(isColoured: widget.colour != null, child: child)
      : child;

  Widget _pinned(Color ground, double side, bool hasBack) =>
      _coloured(_titleAndFolded(ground, side, hasBack));

  Widget _titleAndFolded(Color ground, double side, bool hasBack) => Stack(
    key: _header,
    clipBehavior: Clip.none,
    children: [
      Positioned.fill(
        child: CustomPaint(
          painter: _HeaderGround(
            ground: ground,
            content: _content,
            folded: () => _foldedHeight,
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
          before: !hasBack && TabPlace.isAround(context)
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [const _SettingsButton(), ?widget.before],
                )
              : widget.before,
          isFlooded: widget.isFlooded,
          after: widget.after,
          onTitle: widget.onTitle,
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
                  // Not there at all before it comes out.
                  builder: (context, slide, child) => ClipRect(
                    clipper: _FoldedClip(slide),
                    child: Opacity(
                      opacity: slide > 0 ? 1 : 0,
                      // Laid out all the same, because its height is needed.
                      child: Offstage(
                        offstage: slide == 0,
                        child: FractionalTranslation(
                          translation: Offset(0, slide - 1),
                          child: child,
                        ),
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

  Widget _hero(double side) {
    final hero = widget.hero;
    final sides = EdgeInsets.symmetric(
      horizontal: side + (widget.hasOwnCard || widget.isFlooded ? 0 : 16),
    );
    final content = Padding(
      key: _content,
      padding: sides.copyWith(top: hero == null ? 0 : 4),
      child: hero == null || widget.hasOwnCard || widget.isFlooded
          ? (hero == null ? null : _coloured(hero))
          : MoneyCard(
              colour: widget.colour,
              padding: EdgeInsets.fromLTRB(
                0,
                14,
                0,
                widget.space.clamp(16, 20),
              ),
              child: SizedBox(width: double.infinity, child: hero),
            ),
    );
    final card = AnimatedBuilder(
      animation: _cardSize,
      builder: (context, _) {
        final size = _cardSize.value;
        if (size == 0 || _card == null) return const SizedBox.shrink();
        return ClipRect(
          // Only while it folds. The shadow of the card is outside of it.
          clipBehavior: size < 1 ? Clip.hardEdge : Clip.none,
          child: Align(
            alignment: Alignment.bottomCenter,
            heightFactor: size,
            child: Padding(
              padding: EdgeInsets.fromLTRB(side, 14, side, 0),
              child: _card,
            ),
          ),
        );
      },
    );
    if (!widget.isFlooded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [content, card],
      );
    }
    final flood = _flood(context);
    // Behind the words it is filled. It fades into the page behind the white
    // card, or right below them.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(color: flood, child: content),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: const [0.3, 0.97],
              colors: [flood, Palette.of(context).background],
            ),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 26),
            child: card,
          ),
        ),
      ],
    );
  }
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

/// The ground behind the title row, and behind the short form of the hero once
/// that has come out.
class _HeaderGround extends CustomPainter {
  _HeaderGround({
    required this.ground,
    required this.content,
    required this.folded,
    required this.offset,
    required this.slide,
  }) : super(repaint: Listenable.merge([offset, slide]));

  final Color ground;
  final GlobalKey content;
  final ValueGetter<double> folded;
  final ValueListenable<double> offset;
  final ValueListenable<double> slide;

  @override
  void paint(Canvas canvas, Size size) {
    final folded = this.folded();
    final left = _heightOf(content) - offset.value;
    final shown = folded * (left <= folded ? 1 : slide.value);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height + shown),
      Paint()..color = ground,
    );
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
    required this.before,
    required this.isFlooded,
    required this.after,
    required this.onTitle,
    required this.actions,
  });

  final String title;
  final String? shortTitle;
  final String? note;
  final bool isLive;
  final Widget? leading;
  final Widget? before;
  final bool isFlooded;
  final Widget? after;
  final VoidCallback? onTitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final styles = TextStyles.of(context);
    Widget heading = Semantics(
      header: true,
      liveRegion: isLive,
      namesRoute: Theme.of(context).platform != TargetPlatform.iOS,
      child: _Title(
        title,
        short: shortTitle,
        style: leading == null ? styles.monthTitle : styles.pageTitle,
      ),
    );
    if (onTitle case final onTitle?) {
      heading = Semantics(
        button: true,
        child: InkWell(
          onTap: onTitle,
          borderRadius: BorderRadius.circular(Radii.button),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 5,
              children: [
                Flexible(child: heading),
                LineIcon(AppIcon.down, size: 18, color: styles.muted),
              ],
            ),
          ),
        ),
      );
    }
    final texts = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        heading,
        if (note case final note?)
          Text(
            note,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: styles.rowDetail,
          ),
      ],
    );
    return SafeArea(
      // The page has taken care of the sides.
      left: false,
      right: false,
      bottom: false,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: leading == null && before == null ? 22 : 16,
            end: 16,
          ),
          child: IconButtonTheme(
            data: IconButtonThemeData(
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(
                  isFlooded ? const Color(0x2EFFFFFF) : palette.card,
                ),
                fixedSize: const WidgetStatePropertyAll(Size.square(40)),
                minimumSize: const WidgetStatePropertyAll(Size.square(40)),
                padding: const WidgetStatePropertyAll(EdgeInsets.zero),
                iconSize: const WidgetStatePropertyAll(21),
                foregroundColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.disabled)
                      ? palette.quiet.withValues(alpha: 0.4)
                      : palette.ink,
                ),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      ?leading,
                      ?before,
                      if (leading != null || before != null)
                        const SizedBox(width: 6),
                      Flexible(
                        // It is large already, and has to leave room for the
                        // buttons.
                        child: MediaQuery.withClampedTextScaling(
                          maxScaleFactor: 1.5,
                          child: texts,
                        ),
                      ),
                      if (after case final after?) ...[
                        const SizedBox(width: 6),
                        after,
                      ],
                    ],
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

/// The buttons that stay at the bottom, on a bar of their own.
class _Footer extends StatelessWidget {
  const _Footer({required this.child, this.room = 22});

  final Widget child;

  /// Between the buttons and what is below them.
  final double room;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: Palette.of(context).footBox,
    child: SafeArea(
      left: false,
      right: false,
      top: false,
      minimum: EdgeInsets.only(bottom: math.min(room, 12)),
      child: LayoutBuilder(
        builder: (context, box) {
          final side = _sideOf(context, box.maxWidth) + 20;
          return Padding(
            padding: EdgeInsets.fromLTRB(side, 12, side, 0),
            child: child,
          );
        },
      ),
    ),
  );
}
