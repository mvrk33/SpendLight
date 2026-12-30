import 'package:flutter/widgets.dart';

import '../domain/models.dart';
import 'icons.dart';
import 'money_card.dart';
import 'occasion_look.dart';
import 'palette.dart';

/// The picture and the colour of what is kept in view.
typedef LiveLook = ({AppIcon picture, Color colour});

/// In place of its own colour once more was spent than planned. White can be
/// read on it, also when it is small.
const liveOverColour = Color(0xFFC23A12);

/// Without a [kind] it is about shopping. With [isHidden] it is the same one for
/// everything.
LiveLook liveLook(OccasionKind? kind, {required bool isHidden}) {
  final blue = Palette.header.background;
  if (isHidden) return (picture: AppIcon.wallet, colour: blue);
  if (kind == null) return (picture: AppIcon.bag, colour: blue);
  return (
    picture: occasionIcon(kind),
    colour: switch (kind) {
      OccasionKind.festival || OccasionKind.wedding => CardColours.over,
      OccasionKind.trip => CardColours.goals,
      OccasionKind.party || OccasionKind.other => blue,
    },
  );
}
