import 'package:material_ui/material_ui.dart';

import '../../data/db/app_database.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/icons.dart';
import '../../ui/text_styles.dart';

/// What is paid for a card or a loan is a bill, which is ticked instead of being
/// counted once more.
bool isPaidByBill(CategoryRow? category) =>
    const {'cardBill', 'loans'}.contains(category?.builtIn);

/// The bills of such a category that nobody has paid yet, to tick one. Without
/// any bill for it there is a way to make one.
class OpenBills extends StatelessWidget {
  const OpenBills({
    required this.bills,
    required this.onTick,
    required this.onAdd,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final List<FixedItemRow> bills;
  final ValueChanged<FixedItemRow>? onTick;
  final VoidCallback? onAdd;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            bills.isEmpty ? texts.openBillsNone : texts.paysBillWhich,
            style: TextStyles.of(context).bodySoft,
          ),
          const SizedBox(height: 2),
          Wrap(
            spacing: 8,
            children: [
              for (final bill in bills)
                ActionChip(
                  avatar: const LineIcon(AppIcon.check, size: 18),
                  label: Text(
                    texts.billTick(bill.name),
                    overflow: TextOverflow.ellipsis,
                  ),
                  onPressed: onTick == null ? null : () => onTick!(bill),
                ),
              if (bills.isEmpty)
                ActionChip(
                  avatar: const LineIcon(AppIcon.plus, size: 18),
                  label: Text(texts.addBill),
                  onPressed: onAdd,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
