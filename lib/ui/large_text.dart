import 'package:material_ui/material_ui.dart';

/// Whether text is so large that things no longer fit beside each other.
bool hasLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 13;

/// The `scrollPadding` of the last field above a button. The keyboard then leaves
/// the button in sight as well, where the phone has room for both.
EdgeInsets roomForButton(BuildContext context) => EdgeInsets.fromLTRB(
  20,
  20,
  20,
  MediaQuery.heightOf(context) >= 560 && !hasLargeText(context) ? 100 : 20,
);

/// Where the [amount] of a list row goes: at its end, or below the name when the
/// text is large. Beside it, it would squeeze the name to a few letters.
({Widget? subtitle, Widget? trailing}) placeAmount(
  BuildContext context, {
  required Widget amount,
  Widget? subtitle,
}) => !hasLargeText(context)
    ? (subtitle: subtitle, trailing: amount)
    : (
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [?subtitle, amount],
        ),
        trailing: null,
      );
