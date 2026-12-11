import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../domain/tag_catalog.dart';

/// A small chip with the emoji and the label of a Tag.
class TagBadge extends StatelessWidget {
  const TagBadge(this.tag, {super.key});

  final EnergyTag tag;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.s10, vertical: Space.s4),
      decoration: BoxDecoration(color: p.tone, borderRadius: BorderRadius.circular(Radii.tag)),
      child: Text(
        '${tag.emoji} ${tag.label(AppLocalizations.of(context))}',
        style: context.bodyText.bodySmall?.copyWith(fontWeight: FontWeight.w700, color: p.text),
      ),
    );
  }
}

/// The tags of an entry in catalog order, unknown keys dropped.
List<EnergyTag> selectedTags(Set<String> keys) => [
  for (final group in tagCatalog)
    for (final tag in group.tags)
      if (keys.contains(tag.key)) tag,
];

/// The single "Štítky" row of a form: the selected Tags (two at most, then
/// "+N") and a chevron; a tap opens the Tag_Picker.
class TagRow extends StatelessWidget {
  const TagRow({super.key, required this.selected, required this.onTap});

  final Set<String> selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final tags = selectedTags(selected);
    return Semantics(
      button: true,
      label: l.energy_tagsRow,
      value: tags.isEmpty ? l.energy_optional : tags.map((t) => t.label(l)).join(', '),
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          key: const ValueKey<String>('tag-row'),
          height: Metrics.tagRow,
          padding: const EdgeInsets.symmetric(horizontal: Space.s16),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(Radii.field),
            border: Border.all(color: p.boardLine, width: Metrics.hairline),
          ),
          child: Row(
            children: [
              AppIcon(IconAsset.tag, color: p.brassText),
              const SizedBox(width: Space.s12),
              Expanded(
                child: tags.isEmpty
                    ? Text.rich(
                        TextSpan(
                          text: l.energy_tagsRow,
                          style: context.bodyText.titleMedium,
                          children: [
                            TextSpan(
                              text: ' · ${l.energy_optional}',
                              style: context.bodyText.bodySmall?.copyWith(color: p.textDim),
                            ),
                          ],
                        ),
                      )
                    : Row(
                        children: [
                          for (final tag in tags.take(2)) ...[
                            Flexible(child: TagBadge(tag)),
                            const SizedBox(width: Space.s6),
                          ],
                          if (tags.length > 2)
                            Text(
                              l.energy_tagsMore(tags.length - 2),
                              style: context.bodyText.bodySmall?.copyWith(
                                color: p.textDim,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                        ],
                      ),
              ),
              AppIcon(IconAsset.chevronRight, size: Space.s20, color: p.textFaint),
            ],
          ),
        ),
      ),
    );
  }
}
