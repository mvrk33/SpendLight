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

/// The tabs on a card of their own above the lower edge, each with a picture,
/// and Add in their middle. Add is an action, not a place, so it is not a tab.
///
/// Belongs in a [Scaffold] with `extendBody`, because the pages scroll on beneath
/// it.
class NavBar extends StatelessWidget {
  const NavBar({
    required this.tabs,
    required this.selected,
    required this.onSelected,
    required this.onAdd,
    this.isLeftHanded = false,
    super.key,
  });

  /// Two to four.
  final List<NavTab> tabs;
  final int selected;
  final ValueChanged<int> onSelected;
  final VoidCallback onAdd;
  final bool isLeftHanded;

  static const _height = 76.0;
  static const _add = 58.0;

  /// A phone on its side has little height to give away.
  static bool _isLow(BuildContext context) =>
      MediaQuery.sizeOf(context).height < 480;

  /// On a tablet the tabs would otherwise lie far apart.
  static const _widest = 460.0;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final edge = MediaQuery.paddingOf(context).bottom;
    final isLow = _isLow(context);
    final height = isLow ? 58.0 : _height;
    final above = isLow ? 4.0 : 10.0;
    final below = math.max(edge, isLow ? 6.0 : 12.0);
    final whole = above + height + below;
    // In the middle, or under the left thumb.
    final before = isLeftHanded ? 0 : (tabs.length + 1) ~/ 2;
    return Stack(
      children: [
        // What scrolls beneath the bar fades out, and is not cut off.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  // Behind the bar itself. Half a line above it would be too
                  // faint to read, and nothing shows below it.
                  stops: [
                    (above + height * 0.3) / whole,
                    (above + height * 0.9) / whole,
                  ],
                  colors: [
                    palette.background.withValues(alpha: 0),
                    palette.background,
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(14, above, 14, below),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _widest),
                child: DecoratedBox(
                  decoration: palette.barBox,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: SizedBox(
                      height: height,
                      child: LayoutBuilder(
                        builder: (context, size) =>
                            _content(context, size.maxWidth, before),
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
  }

  Widget _content(BuildContext context, double width, int before) {
    final isLow = _isLow(context);
    final size = isLow ? 48.0 : _add;
    final gap = size + 12;
    final scale = _nameScale(context, width - gap);
    final places = MaterialLocalizations.of(context);
    Widget tab(int i) => Expanded(
      child: _Tab(
        tab: tabs[i],
        place: places.tabLabel(tabIndex: i + 1, tabCount: tabs.length),
        isSelected: i == selected,
        nameScale: scale,
        onTap: () => onSelected(i),
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        Material(
          type: MaterialType.transparency,
          child: Semantics(
            role: SemanticsRole.tabBar,
            explicitChildNodes: true,
            child: Row(
              children: [
                for (var i = 0; i < before; i++) tab(i),
                SizedBox(width: gap),
                for (var i = before; i < tabs.length; i++) tab(i),
              ],
            ),
          ),
        ),
        // Not one of the tabs, also for a screen reader.
        PositionedDirectional(
          top: ((isLow ? 58 : _height) - size) / 2,
          start: (width - gap) * before / tabs.length + (gap - size) / 2,
          child: _AddButton(size: size, onPressed: onAdd),
        ),
      ],
    );
  }

  /// The bar keeps its height, so names grow to about one and a half times at
  /// most.
  double _wantedScale(BuildContext context) =>
      (MediaQuery.textScalerOf(context).scale(13) / 13).clamp(
        0.8,
        _isLow(context) ? 1.2 : 1.46,
      );

  /// How large the names can be so that the longest one fits its tab. All get
  /// the same size.
  double _nameScale(BuildContext context, double width) {
    final room = width / tabs.length - 6;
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
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 1,
            vertical: NavBar._isLow(context) ? 3 : 6,
          ),
          child: Material(
            color: isSelected
                ? Palette.of(context).tonal
                : Palette.of(context).tonal.withValues(alpha: 0),
            borderRadius: BorderRadius.circular(22),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 1,
                children: [
                  IconPicture(tab.icon, size: NavBar._isLow(context) ? 24 : 30),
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
        ),
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton({required this.size, required this.onPressed});

  final double size;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    onPressed: onPressed,
    style: ButtonStyle(
      fixedSize: WidgetStatePropertyAll(Size.square(size)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      shadowColor: WidgetStatePropertyAll(Palette.of(context).accent),
      elevation: const WidgetStatePropertyAll(8),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(21)),
        ),
      ),
      // Otherwise the colour of icons on a page wins over that of the button.
      foregroundColor: WidgetStatePropertyAll(Palette.of(context).onAccent),
    ),
    icon: const LineIcon(AppIcon.plus, size: 26),
    tooltip: Texts.of(context).add,
  );
}
