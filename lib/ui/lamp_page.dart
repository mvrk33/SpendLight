import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'icons.dart';
import 'keypad.dart';
import 'lamp_colours.dart';
import 'large_text.dart';
import 'money_card.dart';
import 'palette.dart';
import 'svg_path.dart';
import 'text_styles.dart';
import 'theme.dart';
import 'balanced_text.dart';

/// The rupee sign of the app. Its second bar is the lamp, and the only yellow
/// that does not stand for money.
class LampSign extends StatelessWidget {
  const LampSign({required this.height, this.light = resting, super.key});

  /// The bar is pale.
  static const off = 0.0;

  /// On, and waiting for somebody.
  static const resting = 0.45;

  /// As bright as it gets.
  static const full = 1.65;

  /// With this many digits [of] a PIN: a little brighter with each.
  static double lightFor(int digits, {required int of}) =>
      resting + (full - resting) * digits / of;

  static double widthFor(double height) => height;

  final double height;

  /// From [off] to [full]. A change glides.
  final double light;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: TweenAnimationBuilder(
      tween: Tween(end: light),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      builder: (context, light, _) => MoneyCard(
        radius: height * 0.26,
        padding: EdgeInsets.all(height * 0.2),
        child: CustomPaint(
          size: Size.square(height * 0.6),
          painter: _SignPainter(light),
        ),
      ),
    ),
  );
}

/// The sign as large as a page has room for, on its coloured ground.
class RoomSign extends StatelessWidget {
  const RoomSign({required this.height, required this.light, super.key});

  final double height;
  final double light;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: TweenAnimationBuilder(
      tween: Tween(end: light),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      builder: (context, light, _) => SizedBox.square(
        dimension: height,
        child: Center(
          child: SignMark(height: height * 0.92, light: light),
        ),
      ),
    ),
  );
}

/// The sign alone, for a coloured card.
class SignMark extends StatelessWidget {
  const SignMark({required this.height, this.light = LampSign.full, super.key});

  final double height;
  final double light;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size(
      height * _SignPainter.box.width / _SignPainter.box.height,
      height,
    ),
    painter: _SignPainter(light),
  );
}

/// Draws the sign in the units it was designed in, a square of 512.
class _SignPainter extends CustomPainter {
  const _SignPainter(this.light);

  final double light;

  /// What the sign covers of that square, with its round ends.
  static const box = Rect.fromLTRB(108, 62, 404, 450);

  static final _bar = svgPath('M135 188H377');
  static final _rest = svgPath(
    'M135 89H377M206 89A99.5 99.5 0 0 1 206 288H149L313 423',
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate((size.width - size.height * box.width / box.height) / 2, 0)
      ..scale(size.height / box.height)
      ..translate(-box.left, -box.top);
    Paint line(double width, Color color) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    canvas
      ..drawPath(
        _bar,
        line(
          54,
          Color.lerp(
            SignColours.barOff,
            SignColours.bar,
            (light / LampSign.resting).clamp(0, 1),
          )!,
        ),
      )
      ..drawPath(_rest, line(54, SignColours.sign))
      ..restore();
  }

  @override
  bool shouldRepaint(_SignPainter old) => old.light != light;
}

/// Where the sign stands on a page with a PIN, on every size of phone. The same
/// wherever it is asked for, so that it stays in its place while one such page
/// follows another.
class LampPlace {
  const LampPlace._({
    required this.sign,
    required this.gap,
    required this.isBeside,
  });

  /// [more] is the height of what a page has beyond the words and keys of the
  /// lock, and [bar] that of a row with a back button.
  factory LampPlace.of(
    BuildContext context, {
    double more = 0,
    double bar = 0,
  }) {
    final size = MediaQuery.sizeOf(context);
    final clock = MediaQuery.paddingOf(context).top;
    final above = clock + bar + (bar > 0 ? 18 : 0);
    if (size.width > size.height && size.height < 560) {
      final sides = MediaQuery.paddingOf(context);
      final height = math.min(size.height * 0.3, _height);
      return LampPlace._(
        sign: _at(
          sides.left + (size.width - sides.horizontal) / 4,
          math.max(above, size.height * 0.14),
          height,
        ),
        gap: 14,
        isBeside: true,
      );
    }
    // Drawn for a phone that is 844 high: the sign begins at 95 and the words
    // at 262. Lower phones get a smaller sign, so that all keys are in sight.
    final larger = MediaQuery.textScalerOf(context).scale(10) / 10 - 1;
    final needs =
        222 +
        4 * (Keypad.pinKeyHeight(size.height) + 10) +
        LampPage.bottomOf(context) +
        more +
        math.max(larger, 0) * 110;
    var share = (size.height - needs) / 262;
    if (_top * share < above) {
      share = (size.height - needs - above) / (262 - _top);
    }
    // Below a row at the top there may be no room for it at all. The keys count
    // more. The lock itself always has its sign.
    if (bar > 0 && share < 0.4) share = 0;
    share = share == 0 ? 0 : share.clamp(0.4, 1.0);
    final lift = math.max(size.height - 844 - more, 0.0) * 0.35;
    return LampPlace._(
      sign: _at(
        size.width / 2,
        math.max(_top * share + lift, above),
        _height * share,
      ),
      gap: (262 - _top - _height) * share,
      isBeside: false,
    );
  }

  static const _top = 95.0;
  static const _height = 138.0;

  static Rect _at(double middle, double top, double height) {
    final width = LampSign.widthFor(height);
    return Rect.fromLTWH(middle - width / 2, top, width, height);
  }

  final Rect sign;

  /// Between the sign and the first words.
  final double gap;

  /// In landscape the keys stand beside the sign.
  final bool isBeside;
}

/// The coloured page with nothing but the sign. It lies over the app while something
/// else is in front, and until the first page is there.
class LampRoom extends StatelessWidget {
  const LampRoom({
    this.light = LampSign.resting,
    this.sign = const AlwaysStoppedAnimation(1),
    super.key,
  });

  final double light;

  /// How much of the sign is there. It can leave before the room does.
  final Animation<double> sign;

  @override
  Widget build(BuildContext context) {
    final place = LampPlace.of(context).sign;
    return Stack(
      fit: StackFit.expand,
      children: [
        const WaveGround(),
        Positioned.fromRect(
          rect: place,
          child: FadeTransition(
            opacity: sign,
            child: RoomSign(height: place.height, light: light),
          ),
        ),
      ],
    );
  }
}

/// A page of its own: the sign, a few words, and what to do. For whatever
/// stands before the app itself: the lock, the welcome, and data that cannot be
/// opened.
class LampPage extends StatelessWidget {
  const LampPage({
    required this.title,
    this.text,
    this.picture,
    this.light = LampSign.resting,
    this.content,
    this.link,
    this.footer,
    this.bar,
    this.barHeight = 52,
    this.more = 0,
    super.key,
  });

  static const _widest = 400.0;

  /// As wide as the title row of other pages.
  static const _widestBar = 720.0;

  /// Kept free below the last line.
  static double bottomOf(BuildContext context) => math.max(
    MediaQuery.paddingOf(context).bottom + 10,
    MediaQuery.sizeOf(context).height < 800 ? 16 : 34,
  );

  final String title;
  final String? text;

  /// In place of the sign of the app, for a PIN that is not that of the app.
  final AppIcon? picture;

  /// See [LampSign.light].
  final double light;

  /// Below the words, such as the keys for a PIN. Without it the sign and the
  /// words stand in the middle of the page.
  final Widget? content;

  /// Below the [content], and below the words where that stands beside them, so
  /// that the keys have the whole height of a phone on its side.
  final Widget? link;

  /// At the bottom of the page.
  final Widget? footer;

  /// Stays at the top, such as a [LampBar].
  final Widget? bar;
  final double barHeight;

  /// See [LampPlace.of].
  final double more;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: barIconsFor(Palette.of(context).hero),
    child: WaveGround(
      child: HeroColours(child: Builder(builder: _room)),
    ),
  );

  Widget _room(BuildContext context) {
    final styles = TextStyles.of(context);
    final padding = MediaQuery.paddingOf(context);
    final place = LampPlace.of(
      context,
      more: more,
      bar: bar == null ? 0 : barHeight,
    );
    final isBeside = place.isBeside;
    final isPlain = content == null && !isBeside;
    // On its own the sign can be as large as it was drawn.
    final height = isPlain
        ? (MediaQuery.sizeOf(context).height * 0.19).clamp(72.0, 170.0)
        : place.sign.height;

    final words = [
      if (height > 0) ...[
        if (picture case final picture?)
          SizedBox(
            height: height,
            child: Center(child: IconPicture(picture, size: height * 0.72)),
          )
        else
          RoomSign(height: height, light: light),
        SizedBox(height: isPlain ? 34 : place.gap),
      ],
      Semantics(
        header: true,
        // It is large already, and a long word would not fit in one line.
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.4,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: styles.lockTitle,
          ),
        ),
      ),
      if (text case final text?) ...[
        SizedBox(height: isPlain ? 10 : 2),
        Balanced(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: isPlain
                ? styles.label.copyWith(fontSize: 17, height: 24 / 17)
                : styles.label,
          ),
        ),
      ],
    ];
    Widget narrow(List<Widget> children) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _widest),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: children),
      ),
    );
    // The keys need more room than the words.
    Widget keys(Widget child) => ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _widest),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: child,
      ),
    );

    final Widget page;
    if (isBeside) {
      Widget half({required double top, required List<Widget> children}) =>
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: EdgeInsets.only(top: top, bottom: bottomOf(context)),
                child: Center(child: Column(children: children)),
              ),
            ),
          );
      page = Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          half(
            top: place.sign.top,
            children: [
              narrow([
                ...words,
                if (link case final link?) ...[const SizedBox(height: 6), link],
                if (footer case final footer? when content != null) ...[
                  const SizedBox(height: 10),
                  footer,
                ],
              ]),
            ],
          ),
          half(
            top: content == null
                ? place.sign.top + 6
                : math.max(padding.top, 10),
            children: [
              if (content case final content?)
                keys(content)
              else if (footer case final footer?)
                narrow([footer]),
            ],
          ),
        ],
      );
    } else {
      page = LayoutBuilder(
        builder: (context, box) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: box.maxHeight,
              minWidth: box.maxWidth,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isPlain)
                  SizedBox(
                    height: padding.top + (bar == null ? 24 : barHeight),
                  ),
                Padding(
                  padding: EdgeInsets.only(top: isPlain ? 0 : place.sign.top),
                  child: Column(
                    children: [
                      narrow(words),
                      if (content case final content?) keys(content),
                      ?link,
                    ],
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(top: 16, bottom: bottomOf(context)),
                  child: footer == null ? null : narrow([footer!]),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Padding(
            padding: EdgeInsets.only(left: padding.left, right: padding.right),
            child: page,
          ),
          if (bar case final bar?)
            Positioned(
              left: padding.left,
              right: isBeside
                  ? MediaQuery.sizeOf(context).width / 2
                  : padding.right,
              top: padding.top,
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: _widestBar),
                  child: bar,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The way back from a [LampPage].
class LampBar extends StatelessWidget {
  const LampBar({
    required this.onBack,
    required this.backLabel,
    this.title,
    this.action,
    super.key,
  });

  final VoidCallback? onBack;
  final String backLabel;
  final String? title;

  /// At the end, such as a way to skip the page.
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 8, end: 10),
    child: SizedBox(
      height: 52,
      child: Row(
        spacing: 2,
        children: [
          IconButton(
            onPressed: onBack,
            icon: const LineIcon(AppIcon.back),
            color: Palette.of(context).ink,
            tooltip: backLabel,
          ),
          if (title case final title?)
            Expanded(
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.5,
                // On one line, however large the text is.
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(title, style: TextStyles.of(context).pageTitle),
                ),
              ),
            ),
          // Large already, and cut off in some languages if it grew any more.
          if (action case final action?)
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: action,
            ),
        ],
      ),
    ),
  );
}

/// Quiet words at the bottom of such a page.
class LampWords extends StatelessWidget {
  const LampWords(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Balanced(
    child: Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyles.of(context).rowDetail,
    ),
  );
}

/// One quiet line with a lock, at the bottom of such a page.
class LampNote extends StatelessWidget {
  const LampNote(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    return Text.rich(
      TextSpan(
        children: [
          if (!hasLargeText(context))
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Padding(
                padding: const EdgeInsetsDirectional.only(end: 7, bottom: 3),
                child: LineIcon(AppIcon.lock, size: 18, color: styles.muted),
              ),
            ),
          TextSpan(text: text),
        ],
      ),
      textAlign: TextAlign.center,
      style: styles.bodySoft,
    );
  }
}
