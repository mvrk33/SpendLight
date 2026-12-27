import 'package:material_ui/material_ui.dart';

import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/list_row.dart';
import '../../ui/palette.dart';
import '../../ui/sheet.dart';

/// One of several values, with words below its name that help to choose.
typedef Choice<T> = ({T value, String name, String? details});

/// Asks for one of [choices]. Null when the sheet is closed without choosing,
/// and in a record, because the chosen value may be null itself.
Future<(T,)?> chooseOne<T>(
  BuildContext context, {
  required String title,
  required List<Choice<T>> choices,
  required T chosen,
}) => showModalBottomSheet<(T,)>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  barrierColor: DialogTheme.of(context).barrierColor,
  constraints: const BoxConstraints(maxWidth: 560),
  sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
      ? AnimationStyle.noAnimation
      : null,
  builder: (context) => SheetBody(
    title: title,
    children: [
      GroupedList(
        margin: EdgeInsets.zero,
        lineStart: 17,
        children: [
          for (final choice in choices)
            // Name, details and whether it is chosen, all at once.
            MergeSemantics(
              child: Semantics(
                inMutuallyExclusiveGroup: true,
                selected: choice.value == chosen,
                child: ListRow(
                  title: choice.name,
                  details: choice.details,
                  padding: const EdgeInsets.symmetric(horizontal: 17),
                  trailing: SizedBox(
                    width: 22,
                    child: choice.value == chosen
                        ? LineIcon(
                            AppIcon.check,
                            size: 22,
                            stroke: 2.4,
                            color: Palette.of(context).link,
                          )
                        : null,
                  ),
                  onTap: () {
                    // A second tap would close the page below as well.
                    if (ModalRoute.of(context)?.isCurrent ?? false) {
                      Navigator.pop(context, (choice.value,));
                    }
                  },
                ),
              ),
            ),
        ],
      ),
    ],
  ),
);
