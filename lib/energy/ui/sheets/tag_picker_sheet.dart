import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/controls/choice_chip.dart' show tintFill, tintInk;
import '../../../ui_kit/layout/section_headers.dart';
import '../../../ui_kit/sheet/app_sheet.dart';
import '../../domain/tag_catalog.dart';

/// Opens the Tag_Picker over a form; returns the selection or null when it is closed without "Hotovo".
Future<Set<String>?> showTagPicker(BuildContext context, Set<String> initial) =>
    showAppSheet<Set<String>>(context, builder: (_) => TagPickerSheet(initial: initial));

/// Every Tag of the catalog under its group caption, no collapsing.
class TagPickerSheet extends StatefulWidget {
  const TagPickerSheet({super.key, required this.initial});

  final Set<String> initial;

  @override
  State<TagPickerSheet> createState() => _TagPickerSheetState();
}

class _TagPickerSheetState extends State<TagPickerSheet> {
  late final Set<String> _selected = {...widget.initial};

  void _toggle(String key) => setState(() {
    if (!_selected.remove(key)) _selected.add(key);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AppSheet(
      title: l.energy_tagPickerTitle,
      primaryLabel: l.energy_tagPickerDone(_selected.length),
      primaryIcon: IconAsset.check,
      onPrimary: () async => AppSheet.close(context, {..._selected}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final group in tagCatalog) ...[
            Padding(
              padding: const EdgeInsets.only(top: Space.s8, bottom: Space.s4),
              child: SectionLabel(group.label(l)),
            ),
            Wrap(
              spacing: Space.s8,
              children: [
                for (final tag in group.tags)
                  _TagChip(
                    key: ValueKey<String>('tag-${tag.key}'),
                    label: '${tag.emoji} ${tag.label(l)}',
                    selected: _selected.contains(tag.key),
                    onTap: () => _toggle(tag.key),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// A 36 px chip inside a 44 px touch box.
class _TagChip extends StatelessWidget {
  const _TagChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: Metrics.touchTarget,
          child: Center(
            widthFactor: 1,
            child: Container(
              height: Metrics.chipHeight,
              padding: const EdgeInsets.symmetric(horizontal: Space.s12),
              decoration: BoxDecoration(
                color: selected ? tintFill(p.brass, p.card, 0.2) : p.card,
                borderRadius: BorderRadius.circular(Radii.control),
                border: Border.all(
                  color: selected ? p.brass.withValues(alpha: 0.5) : p.boardLine,
                  width: Metrics.hairline,
                ),
              ),
              // The chip is as wide as its label: a Container with an alignment would fill the row.
              child: Center(
                widthFactor: 1,
                child: Text(
                  label,
                  style: context.bodyText.labelLarge?.copyWith(
                    color: selected ? tintInk(p.brass, p.text, 0.45) : p.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
