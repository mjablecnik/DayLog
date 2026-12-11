import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/forms/app_text_field.dart';

/// "Nálada" with the value as "4 / 5" in the mood colour.
class ScaleHeader extends StatelessWidget {
  const ScaleHeader({super.key, required this.label, this.value, this.valueText, this.color});

  final String label;
  final int? value;
  final String? valueText;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.s6),
      child: Row(
        children: [
          Text(label, style: context.bodyText.titleLarge),
          const Spacer(),
          if (valueText != null || value != null)
            Text(
              valueText ?? AppLocalizations.of(context).energy_moodValue(value!),
              style: context.displayText.titleLarge?.copyWith(color: color ?? p.mood),
            ),
        ],
      ),
    );
  }
}

/// The multiline note field of the forms: two lines high, growing to six, with Enter as a new line.
class NoteField extends StatelessWidget {
  const NoteField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => AppTextField(
    fieldKey: const ValueKey<String>('energy-note-field'),
    controller: controller,
    hint: hint,
    onChanged: onChanged,
    multiline: true,
    multilineMaxLines: 6,
    autofocus: autofocus,
    textInputAction: TextInputAction.newline,
    prefix: Padding(
      padding: const EdgeInsets.only(left: Space.s14, right: Space.s8),
      child: Align(
        alignment: Alignment.topCenter,
        widthFactor: 1,
        heightFactor: 1,
        child: Padding(
          padding: const EdgeInsets.only(top: Space.s12),
          child: AppIcon(IconAsset.edit, color: context.palette.textDim),
        ),
      ),
    ),
  );
}

/// The row of buttons at the bottom of a sheet.
class SheetActions extends StatelessWidget {
  const SheetActions({super.key, required this.children, this.flex = const []});

  final List<Widget> children;

  /// The share of each child; equal when empty.
  final List<int> flex;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.s20, Space.s4, Space.s20, Space.s12),
    child: Row(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: Space.s12),
          Expanded(flex: i < flex.length ? flex[i] : 1, child: children[i]),
        ],
      ],
    ),
  );
}

/// An inline error under a form, announced by screen readers.
class FormError extends StatelessWidget {
  const FormError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.s8),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: context.bodyText.bodySmall?.copyWith(color: context.palette.destructiveText),
      ),
    ),
  );
}
