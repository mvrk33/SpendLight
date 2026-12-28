import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'palette.dart';
import 'surfaces.dart';
import 'text_styles.dart';

/// One place in the bar.
typedef NavTab = ({AppIcon icon, String name});

/// How much a page leaves free below its last line, so that it can be scrolled
/// clear of the bar. Pages without the bar get the usual end of a page.
double roomBelow(BuildContext context) =>
    math.max(24, MediaQuery.paddingOf(context).bottom);

/// The floating tabs with Add beside them. Add is an action, not a place, so it
/// is not a tab.
///
/// Belongs in a [Scaffold] with `extendBody`, because the pages scroll beneath
/// it. Its height includes [fade], where a `HeroPage` fades out: only the
/// page knows whether its light or its dark part has come to lie there.
class NavBar extends StatelessWidget {
  const NavBar({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    required this.onAdd,
    this.isLeftHanded = false,
    super.key,
  });

  /// One to four. A single one needs no bar, so only Add is shown then.
  final List<NavTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;
  final bool isLeftHanded;

  static const _height = 64.0;

  /// Where the page fades out, above the bar.
  static const fade = 20.0;

  static double _edge(double padding) => math.max(18, padding);

  /// From the end of the screen up to where a page begins to fade. Add can stand
  /// higher, with the page in sight beside it.
  ///
  /// Asks the view itself: a [Scaffold] with a bar tells its page nothing about
  /// the edge of the phone below it.
  static double heightOf(BuildContext context) {
    // The view does not say when it changes. The height of the bar does, which is
    // the padding that the page gets.
    MediaQuery.paddingOf(context);
    final view = View.of(context);
    return _edge(view.padding.bottom / view.devicePixelRatio) + _height + fade;
  }

  /// On a tablet the tabs would otherwise lie far apart.
  static const _widest = 480.0;

  @override
  Widget build(BuildContext context) {
    final edge = _edge(MediaQuery.paddingOf(context).bottom);

    return Stack(
      children: [
        // Nobody should press what the fade hides.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: edge + _height,
          child: const AbsorbPointer(child: SizedBox.expand()),
        ),
        SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(top: fade, bottom: edge),
            child: Center(
              heightFactor: 1,
              child: LayoutBuilder(builder: _content),
            ),
          ),
        ),
      ],
    );
  }

  Widget _content(BuildContext context, BoxConstraints size) {
    final side = size.maxWidth < 360 ? 12.0 : 20.0;
    final width = math.min(size.maxWidth - 2 * side, _widest);
    if (tabs.length < 2) {
      return SizedBox(
        width: width,
        child: _Shadow(
          child: FilledButton.icon(
            style: const ButtonStyle(
              minimumSize: WidgetStatePropertyAll(Size(64, _height)),
            ),
            onPressed: onAdd,
            icon: const LineIcon(AppIcon.plus, size: 28, stroke: 2.4),
            label: Text(Texts.of(context).add),
          ),
        ),
      );
    }

    final add = _Shadow(child: _AddButton(onPressed: onAdd));
    const gap = 12.0;
    final beside = _nameScale(context, width - _height - gap);
    // Never smaller than usual, and for large text not much smaller than wanted.
    // Add moves above the tabs where that takes too much of their room.
    final wanted = _wantedScale(context);
    if (beside >= math.max(1, wanted * 0.8)) {
      final bar = Expanded(
        child: _Tabs(bar: this, nameScale: beside),
      );
      return SizedBox(
        width: width,
        child: Row(
          textDirection: TextDirection.ltr,
          spacing: gap,
          children: isLeftHanded ? [add, bar] : [bar, add],
        ),
      );
    }
    return SizedBox(
      width: width,
      child: Column(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: isLeftHanded
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.end,
        spacing: gap,
        children: [
          add,
          _Tabs(bar: this, nameScale: _nameScale(context, width)),
        ],
      ),
    );
  }

  /// The bar keeps its height, so names grow to about one and a half times at
  /// most.
  double _wantedScale(BuildContext context) =>
      (MediaQuery.textScalerOf(context).scale(13) / 13).clamp(0.8, 1.46);

  /// How large the names can be so that the longest one fits its tab. All get
  /// the same size.
  double _nameScale(BuildContext context, double width) {
    // Clear of the round corners of the pill as well.
    final room = (width - 2 * _Tabs.padding) / tabs.length - 2 * _Tabs.gap - 8;
    final style = TextStyles.of(context).tabChosen.merge(
      MediaQuery.boldTextOf(context)
          ? const TextStyle(fontWeight: FontWeight.bold)
          : null,
    );
    var longest = 0.0;
    for (final tab in tabs) {
      final painter = TextPainter(
        text: TextSpan(text: tab.name, style: style),
        textDirection: Directionality.of(context),
      )..layout();
      longest = math.max(longest, painter.width);
      painter.dispose();
    }
    return math.min(_wantedScale(context), room / longest);
  }
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.bar, required this.nameScale});

  static const padding = 5.0;

  /// Half of what lies between two tabs.
  static const gap = 1.0;

  final NavBar bar;
  final double nameScale;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final count = bar.tabs.length;
    return Container(
      height: NavBar._height,
      padding: const EdgeInsets.all(padding),
      decoration: palette.barBox(),
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedAlign(
            alignment: AlignmentDirectional(
              -1 + 2 * bar.selected / (count - 1),
              0,
            ),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / count,
              heightFactor: 1,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: gap),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
                    color: palette.tonal,
                    shape: const StadiumBorder(),
                  ),
                ),
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: Semantics(
              role: SemanticsRole.tabBar,
              explicitChildNodes: true,
              child: Row(
                children: [
                  for (final (index, tab) in bar.tabs.indexed)
                    Expanded(
                      child: _Tab(
                        tab: tab,
                        place: MaterialLocalizations.of(context)
                            .tabLabel(tabIndex: index + 1, tabCount: count),
                        isSelected: index == bar.selected,
                        nameScale: nameScale,
                        onTap: () => bar.onSelected(index),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({
    required this.tab,
    required this.place,
    required this.isSelected,
    required this.nameScale,
    required this.onTap,
  });

  final NavTab tab;

  /// "Tab 1 of 3", for screen readers.
  final String place;
  final bool isSelected;
  final double nameScale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final styles = TextStyles.of(context);
    final style = isSelected ? styles.tabChosen : styles.tab;
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: isSelected,
        child: InkWell(
          onTap: onTap,
          customBorder: const StadiumBorder(),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 1,
            children: [
              LineIcon(tab.icon, size: 24, color: style.color),
              Text(
                tab.name,
                semanticsLabel: '${tab.name}\n$place',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.fade,
                textAlign: TextAlign.center,
                textScaler: TextScaler.linear(nameScale),
                style: style,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    onPressed: onPressed,
    style: ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size.square(NavBar._height)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      // Otherwise the colour of icons on a page wins over that of the button.
      foregroundColor: WidgetStatePropertyAll(Palette.of(context).onAccent),
    ),
    icon: const LineIcon(AppIcon.plus, size: 28, stroke: 2.4),
    tooltip: Texts.of(context).add,
  );
}

/// The same shadow as below the tabs.
class _Shadow extends StatelessWidget {
  const _Shadow({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      shadows: Palette.of(context).cardShadow,
    ),
    child: child,
  );
}
