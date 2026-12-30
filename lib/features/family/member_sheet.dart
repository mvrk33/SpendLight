import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../state/family.dart';
import '../../ui/buttons.dart';
import '../../ui/field_label.dart';
import '../../ui/person_field.dart';
import '../../ui/sheet.dart';

/// Adds somebody to the family, or changes their name.
class MemberSheet extends ConsumerStatefulWidget {
  const MemberSheet({this.memberId, super.key});

  final String? memberId;

  @override
  ConsumerState<MemberSheet> createState() => _MemberSheetState();
}

class _MemberSheetState extends ConsumerState<MemberSheet> with SavesOnce {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  late var _isReady = widget.memberId == null;

  @override
  void initState() {
    super.initState();
    if (!_isReady) _load();
  }

  Future<void> _load() async {
    final all = await ref.read(memberStoreProvider).all();
    if (!mounted) return;
    final member = all.where((one) => one.id == widget.memberId).firstOrNull;
    if (member == null) return closeSheet(context);
    _name.text = member.name;
    setState(() => _isReady = true);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!isComplete(_form)) return;
    final store = ref.read(memberStoreProvider);
    saveOnce(
      () => switch (widget.memberId) {
        final id? => store.rename(id, _name.text),
        null => store.add(_name.text),
      },
    ).ignore();
  }

  Future<void> _remove(String id) async {
    final texts = Texts.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(memberStoreProvider);
    await store.remove(id);
    showUndo(
      messenger,
      texts,
      texts.familyRemoved(_name.text.trim()),
      () => store.restore(id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    if (!_isReady) return const SizedBox(height: 200);
    final id = widget.memberId;
    return Form(
      key: _form,
      child: SheetBody(
        title: id == null ? texts.familyAdd : texts.debtRename,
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
          if (id != null)
            Center(
              child: LinkButton(
                texts.delete,
                onPressed: isSaving ? null : () => saveOnce(() => _remove(id)),
              ),
            ),
        ],
      ),
    );
  }
}
