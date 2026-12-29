import 'package:material_ui/material_ui.dart';

/// What a field is for. Smaller rather than cut off, with large text on a small
/// phone.
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {this.spoken, super.key});

  final String text;

  /// Read out in place of [text].
  final String? spoken;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(text, semanticsLabel: spoken),
  );
}
