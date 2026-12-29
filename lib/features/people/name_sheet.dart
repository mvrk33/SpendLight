import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/stores/debt_store.dart';
import '../../l10n/app_localizations.dart';
import '../../state/people.dart';
import '../../ui/buttons.dart';
import '../../ui/person_field.dart';
import '../../ui/sheet.dart';
import '../../ui/field_label.dart';

/// Another name for somebody.
class NameSheet extends ConsumerStatefulWidget {
  const NameSheet({required this.personId, super.key});

  final String personId;

  @override
  ConsumerState<NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends ConsumerState<NameSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  var _isReady = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final person = await ref.read(debtStoreProvider).person(widget.personId);
    if (!mounted) return;
    if (person == null || person.deletedAt != null) {
      closeSheet(context);
      return;
    }
    // With the cursor at the end, or its handle would lie on the button.
    _name.value = TextEditingValue(
      text: person.name,
      selection: TextSelection.collapsed(offset: person.name.length),
    );
    setState(() => _isReady = true);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  String? describeError(Object error) =>
      error is NameTakenException ? Texts.of(context).debtNameTaken : null;

  void _save() {
    if (!isComplete(_form)) return;
    saveOnce(
      () => ref.read(debtStoreProvider).rename(widget.personId, _name.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    if (!_isReady) return const SizedBox(height: 200);
    return Form(
      key: _form,
      child: SheetBody(
        title: texts.debtRename,
        problem: saveError,
        button: MainButton(texts.save, onPressed: isSaving ? null : _save),
        children: [
          TextFormField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            // Keyboards learn from what is typed. Names should stay private.
            enableSuggestions: false,
            autocorrect: false,
            enableIMEPersonalizedLearning: false,
            inputFormatters: [
              LengthLimitingTextInputFormatter(PersonField.longest),
            ],
            decoration: InputDecoration(label: FieldLabel(texts.name)),
            autovalidateMode: AutovalidateMode.onUserInteractionIfError,
            validator: (text) =>
                (text ?? '').trim().isEmpty ? texts.nameMissing : null,
          ),
        ],
      ),
    );
  }
}
