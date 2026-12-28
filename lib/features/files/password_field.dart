import 'package:material_ui/material_ui.dart';

import '../../domain/cloud_rules.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/cards.dart';
import '../../ui/icons.dart';
import '../../ui/large_text.dart';
import '../../ui/problem_text.dart';

/// Hidden until the eye is tapped. The phone must not swap a typed quote or dash
/// for a nicer one, or the password would be another one on the next phone.
class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.label,
    this.isNew = false,
    this.helper,
    this.validator,
    this.action,
    this.onSubmitted,
    this.autofocus = false,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final bool isNew;
  final String? helper;
  final FormFieldValidator<String>? validator;

  /// The key at the corner of the keyboard.
  final TextInputAction? action;
  final VoidCallback? onSubmitted;
  final bool autofocus;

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
      autofocus: widget.autofocus,
      scrollPadding: widget.action == TextInputAction.next
          ? const EdgeInsets.all(20)
          : roomForButton(context),
      obscureText: !_isShown,
      enableSuggestions: false,
      enableIMEPersonalizedLearning: false,
      autocorrect: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      autofillHints: [
        widget.isNew ? AutofillHints.newPassword : AutofillHints.password,
      ],
      textInputAction: widget.action,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      autovalidateMode: AutovalidateMode.onUserInteractionIfError,
      validator: widget.validator,
      decoration: InputDecoration(
        // Large text gets a little smaller rather than losing its end.
        label: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.label)),
        helperText: widget.helper,
        // As many as large text needs on a small phone.
        helperMaxLines: 6,
        errorMaxLines: 6,
        suffixIcon: IconButton(
          onPressed: () => setState(() => _isShown = !_isShown),
          icon: LineIcon(_isShown ? AppIcon.eyeOff : AppIcon.eye),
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
    required this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final VoidCallback onSubmitted;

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
          action: TextInputAction.next,
          validator: (text) =>
              isGoodBackupPassword(text ?? '') ? null : texts.cloudPasswordWeak,
        ),
        const SizedBox(height: 12),
        PasswordField(
          controller: _repeat,
          label: texts.passwordRepeat,
          isNew: true,
          action: TextInputAction.done,
          onSubmitted: widget.onSubmitted,
          validator: (text) =>
              text == widget.controller.text ? null : texts.passwordDiffers,
        ),
      ],
    );
  }
}

/// A password and what is done with it, right below. The button scrolls with
/// the fields, so that both can be reached above the keyboard.
class PasswordCard extends StatelessWidget {
  const PasswordCard({
    required this.child,
    required this.button,
    this.problem,
    super.key,
  });

  final Widget child;
  final Widget button;
  final String? problem;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          child,
          const SizedBox(height: 16),
          if (problem case final problem?) ProblemText(problem),
          button,
        ],
      ),
    ),
  );
}
