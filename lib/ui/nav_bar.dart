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

/// The tabs over the full width, with Add standing out in their middle. Add is an
/// action, not a place, so it is not a tab.
///
/// Belongs in a [Scaffold] with `extendBody`, because the pages scroll beneath
/// Add.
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

  static const _height = 66.0;
  static const _add = 60.0;

  /// How far Add stands out above the bar.
  static const _rise = 22.0;

  /// On a tablet the tabs would otherwise lie far apart.
  static const _widest = 480.0;

  @override
  Widget build(BuildContext context) {
    final edge = MediaQuery.paddingOf(context).bottom;
    final add = _AddButton(onPressed: onAdd);
    if (tabs.length < 2) {
      return SafeArea(
        top: false,
        child: Align(
          alignment: isLeftHanded
              ? Alignment.bottomLeft
              : Alignment.bottomRight,
          heightFactor: 1,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
            child: add,
          ),
        ),
      );
    }
    // In the middle, or under the left thumb.
    final before = isLeftHanded ? 0 : (tabs.length + 1) ~/ 2;
    return Stack(
      children: [
        Positioned.fill(
          top: _rise,
          child: DecoratedBox(decoration: Palette.of(context).barBox),
        ),
        SafeArea(
          top: false,
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(bottom: edge),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _widest),
                child: LayoutBuilder(
                  builder: (context, size) {
                    final scale = _nameScale(
                      context,
                      size.maxWidth - _add - 16,
                    );
                    Widget part(int from, int to) => Expanded(
                      flex: to - from,
                      child: Row(
                        children: [
                          for (var i = from; i < to; i++)
                            Expanded(
                              child: _Tab(
                                tab: tabs[i],
                                place: MaterialLocalizations.of(context)
                                    .tabLabel(
                                      tabIndex: i + 1,
                                      tabCount: tabs.length,
                                    ),
                                isSelected: i == selected,
                                nameScale: scale,
                                onTap: () => onSelected(i),
                              ),
                            ),
                        ],
                      ),
                    );
                    const gap = _add + 16;
                    return SizedBox(
                      height: _height + _rise,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Material(
                            type: MaterialType.transparency,
                            child: Semantics(
                              role: SemanticsRole.tabBar,
                              explicitChildNodes: true,
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (before > 0) part(0, before),
                                  const SizedBox(width: gap),
                                  if (before < tabs.length)
                                    part(before, tabs.length),
                                ],
                              ),
                            ),
                          ),
                          // Not one of the tabs, also for a screen reader.
                          PositionedDirectional(
                            top: 0,
                            start:
                                (size.maxWidth - gap) * before / tabs.length +
                                8,
                            child: add,
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// The bar keeps its height, so names grow to about one and a half times at
  /// most.
  double _wantedScale(BuildContext context) =>
      (MediaQuery.textScalerOf(context).scale(13) / 13).clamp(0.8, 1.46);

  /// How large the names can be so that the longest one fits its tab. All get
  /// the same size.
  double _nameScale(BuildContext context, double width) {
    final room = width / tabs.length - 10;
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
          padding: const EdgeInsets.only(top: NavBar._rise),
          child: SizedBox(
            height: NavBar._height,
            child: InkWell(
              onTap: onTap,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 1,
                children: [
                  LineIcon(
                    tab.icon,
                    size: 24,
                    color: style.color,
                    isSolid: isSelected,
                  ),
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
  const _AddButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton.filled(
    onPressed: onPressed,
    style: ButtonStyle(
      fixedSize: const WidgetStatePropertyAll(Size.square(NavBar._add)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      shadowColor: WidgetStatePropertyAll(Palette.of(context).accent),
      elevation: const WidgetStatePropertyAll(8),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(22)),
        ),
      ),
      // Otherwise the colour of icons on a page wins over that of the button.
      foregroundColor: WidgetStatePropertyAll(Palette.of(context).onAccent),
    ),
    icon: const LineIcon(AppIcon.plus, size: 26),
    tooltip: Texts.of(context).add,
  );
}
