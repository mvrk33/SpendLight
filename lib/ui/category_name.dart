import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'category_look.dart';
import 'icons.dart';
import 'palette.dart';

/// A category in a list to choose from, with its icon.
class CategoryName extends StatelessWidget {
  const CategoryName(this.category, {super.key});

  final CategoryLook category;

  @override
  Widget build(BuildContext context) {
    final (:name, :icon, :builtIn, :bucket) = category;
    return Row(
      spacing: 12,
      children: [
        LineIcon(
          categoryIcon(icon: icon, builtIn: builtIn),
          size: 22,
          color: categoryTint(
            bucket: bucket,
            builtIn: builtIn,
          ).ink(Palette.of(context)),
        ),
        Expanded(
          child: Text(
            categoryName(Texts.of(context), name: name, builtIn: builtIn),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
