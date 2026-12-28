import 'package:material_ui/material_ui.dart';

import 'balanced_text.dart';
import 'palette.dart';

/// What went wrong, also read out by a screen reader.
class ProblemText extends StatelessWidget {
  const ProblemText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Semantics(
      liveRegion: true,
      child: Balanced(
        child: Text(
          text,
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: Palette.of(context).over),
        ),
      ),
    ),
  );
}
