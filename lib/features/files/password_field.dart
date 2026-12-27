import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Hidden until the eye is tapped. The phone must not swap a typed quote or dash
/// for a nicer one, or the password would be another one on the next phone.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.label,
    this.isNew = false,
    this.helper,
    this.validator,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool isNew;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  var _isShown = false;

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return TextFormField(
      controller: widget.controller,
      obscureText: !_isShown,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      autocorrect: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.label,
        helperText: widget.helper,
        helperMaxLines: 3,
        errorMaxLines: 3,
        suffixIcon: IconButton(
          onPressed: () => setState(() => _isShown = !_isShown),
          icon: Icon(
            _isShown
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
          ),
          tooltip: _isShown ? texts.passwordHide : texts.passwordShow,
        ),
      ),
    );
  }
}

/// A new password, typed twice.
class NewPasswordFields extends StatefulWidget {
  const NewPasswordFields({
    required this.controller,
    required this.label,
    required this.check,
    super.key,
  });

  final TextEditingController controller;
  final String label;

  /// Says what is wrong with it.
  final String? Function(String password) check;

  @override
  State<NewPasswordFields> createState() => _NewPasswordFieldsState();
}

class _NewPasswordFieldsState extends State<NewPasswordFields> {
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final texts = Texts.of(context);
    return Column(
      children: [
        PasswordField(
          controller: widget.controller,
          label: widget.label,
          isNew: true,
          helper: texts.passwordHint,
          validator: (text) => widget.check(text ?? ''),
        ),
        const SizedBox(height: 16),
        PasswordField(
          controller: _repeat,
          label: texts.passwordRepeat,
          isNew: true,
          validator: (text) =>
              text == widget.controller.text ? null : texts.passwordDiffers,
        ),
      ],
    );
  }
}
