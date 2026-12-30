import 'package:material_ui/material_ui.dart';

import '../domain/family.dart';
import '../l10n/app_localizations.dart';
import 'icons.dart';
import 'palette.dart';
import 'text_styles.dart';

/// White reads well on all of them, in light and dark.
const _colours = [
  Color(0xFF0B6B4B),
  Color(0xFFA83A12),
  Color(0xFF7A3E9D),
  Color(0xFF8A5800),
  Color(0xFF0F6A8C),
  Color(0xFFA62A5C),
  Color(0xFF55601B),
  Color(0xFF5B4A9E),
];

Color memberColour(Face? member, Palette palette) =>
    member == null ? palette.need : _colours[member.colour % _colours.length];

/// The first letter of somebody on their colour, or everyone.
class MemberFace extends StatelessWidget {
  const MemberFace(
    this.member, {
    this.size = 46,
    this.isChosen = false,
    super.key,
  });

  /// Null for everyone.
  final Face? member;
  final double size;
  final bool isChosen;

  @override
  Widget build(BuildContext context) {
    final palette = Palette.of(context);
    final member = this.member;
    final face = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: member == null
            ? palette.needTile
            : memberColour(member, palette),
      ),
      child: member == null
          ? IconPicture(AppIcon.people, size: size * 0.58)
          : Text(
              member.name.characters.first.toUpperCase(),
              textScaler: TextScaler.noScaling,
              style: TextStyles.of(context).rowTitle.copyWith(
                color: Colors.white,
                fontSize: size * 0.42,
                height: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
    );
    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            width: 2.5,
            color: isChosen ? palette.link : Colors.transparent,
          ),
        ),
        child: face,
      ),
    );
  }
}

/// Everyone and each of the family beside each other, one of them chosen.
class FamilyFaces extends StatelessWidget {
  const FamilyFaces({
    required this.family,
    required this.chosen,
    required this.onChanged,
    super.key,
  });

  final List<Face> family;

  /// Null for everyone.
  final String? chosen;
  final ValueChanged<String?>? onChanged;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    final styles = TextStyles.of(context);
    final palette = Palette.of(context);
    final known = family.any((one) => one.id == chosen) ? chosen : null;
    return LayoutBuilder(
      builder: (context, box) {
        final count = family.length + 1;
        // All of them in sight where that is possible, and else half of one, so
        // that everybody sees that there are more.
        final width = box.maxWidth / count >= 58
            ? box.maxWidth / count
            : box.maxWidth / 5.5;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final one in <Face?>[null, ...family])
                SizedBox(
                  width: width,
                  child: MergeSemantics(
                    child: Semantics(
                      button: true,
                      selected: one?.id == known,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: onChanged == null
                            ? null
                            : () => onChanged!(one?.id),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            spacing: 2,
                            children: [
                              MemberFace(
                                one,
                                size: 40,
                                isChosen: one?.id == known,
                              ),
                              Text(
                                one?.name ?? texts.everyone,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: styles.categoryName.copyWith(
                                  color: one?.id == known
                                      ? palette.link
                                      : palette.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
