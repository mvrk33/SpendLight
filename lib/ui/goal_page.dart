import 'package:material_ui/material_ui.dart';

import 'goal_picture.dart';
import 'hero_page.dart';
import 'money_format.dart';
import 'palette.dart';

/// The page of a goal: what is in it, and a bar that fills as money is set
/// aside. The bar says nothing the texts do not say, so screen readers skip it.
class GoalPage extends StatelessWidget {
  const GoalPage({
    required this.title,
    required this.saved,
    required this.target,
    required this.format,
    required this.amounts,
    required this.slivers,
    this.actions = const [],
    this.card,
    this.footer,
    super.key,
  });

  /// The name of the goal.
  final String title;
  final int saved;
  final int target;
  final MoneyFormat format;

  /// What is in the goal, in words.
  final Widget amounts;
  final List<Widget> actions;

  /// Lies over the end of the header, with how much the goal gets each month.
  final Widget? card;

  /// What is below the card.
  final List<Widget> slivers;

  /// The buttons that stay at the bottom.
  final Widget? footer;

  @override
  Widget build(BuildContext context) => HeroPage(
    title: title,
    actions: actions,
    overlapping: card,
    cardGap: 20,
    space: 24,
    footer: footer,
    slivers: slivers,
    hero: Padding(
      padding: const EdgeInsets.fromLTRB(22, 10, 22, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          amounts,
          const SizedBox(height: 16),
          ExcludeSemantics(
            child: TweenAnimationBuilder(
              tween: Tween<double>(end: goalPart(saved, target, format)),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, part, _) => ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: SizedBox(
                  height: 10,
                  child: LinearProgressIndicator(
                    value: part,
                    color: Palette.of(context).saving,
                    backgroundColor: Palette.of(context).track,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
