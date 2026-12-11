import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../../../theme/app_theme.dart';
import '../../../theme/tokens.dart';
import '../../../ui_kit/common/app_icon.dart';
import '../../../ui_kit/layout/swipe_actions.dart';
import '../../../ui_kit/sheet/confirm_destructive.dart';
import '../../data/energy_models.dart';
import '../../domain/sleep_math.dart';
import '../sheets/entry_flow.dart';
import 'energy_format.dart';
import 'tag_row.dart';

/// Every Entry of the Energy_Day, oldest first, in one card. A tap edits an
/// entry; a swipe to the left reveals "Smazat", which asks first.
class EntryList extends ConsumerWidget {
  const EntryList({super.key, required this.entries});

  final List<EnergyEntry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final notes = entries.where((e) => !e.hasValues).length;
    final valued = entries.length - notes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Space.s8, top: Space.s4),
          child: Text(
            (notes == 0 ? l.energy_listCaption(valued) : l.energy_listCaptionNotes(valued, notes)).toUpperCase(),
            style: context.bodyText.labelSmall?.copyWith(color: p.textFaint),
          ),
        ),
        Container(
          key: const ValueKey<String>('entry-list'),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(Radii.group),
            border: Border.all(color: p.boardLine, width: Metrics.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < entries.length; i++) ...[
                if (i > 0) const Divider(height: Metrics.hairline),
                _EntryRow(entry: entries[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _EntryRow extends ConsumerWidget {
  const _EntryRow({required this.entry});

  final EnergyEntry entry;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final l = AppLocalizations.of(context);
    final confirmed = await confirmDestructive(
      context,
      title: l.energy_deleteTitle,
      body: entry.kind == EntryKind.morning ? l.energy_deleteMorningBody : l.energy_deleteBody,
      confirmLabel: l.energy_delete,
      cancelLabel: l.common_cancel,
    );
    if (confirmed && context.mounted) await deleteWithUndo(context, ref, entry);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final l = AppLocalizations.of(context);
    final text = context.bodyText;
    final tags = selectedTags(entry.tagKeys);
    final sleep = entry.sleep;
    final length = sleep?.wakeTime == null ? null : sleepLength(sleep!.sleepStart, sleep.wakeTime!);
    final kindLabel = switch (entry.kind) {
      EntryKind.morning => length == null ? l.energy_entryMorningLabelShort : l.energy_entryMorningLabel(durationText(l, length)),
      _ => null,
    };
    return SwipeActions(
      groupTag: 'energy-entries',
      actions: [
        SwipeActionSpec.delete(
          context,
          key: ValueKey<String>('entry-delete-${entry.id}'),
          onPressed: () => _delete(context, ref),
        ),
      ],
      child: Material(
        color: p.card,
        child: InkWell(
          key: ValueKey<String>('entry-row-${entry.id}'),
          onTap: () => openEdit(context, ref, entry),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s16, vertical: Space.s12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: Metrics.historyTimeWidth + Space.s12,
                  child: Text(
                    timeText(context, entry.recordedAt),
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (kindLabel != null)
                        Text(
                          kindLabel.toUpperCase(),
                          style: text.labelSmall?.copyWith(color: p.brassText),
                        ),
                      Wrap(
                        spacing: Space.s8,
                        runSpacing: Space.s6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (entry.hasValues) ...[
                            Text(
                              l.energy_percent(entry.energy!),
                              style: context.displayText.titleMedium?.copyWith(color: p.brassText),
                            ),
                            Text(
                              l.energy_moodShort(entry.mood!),
                              style: text.titleMedium?.copyWith(color: p.mood, fontWeight: FontWeight.w700),
                            ),
                            if (entry.focus != null)
                              Text(l.energy_focusShort(entry.focus!), style: text.bodySmall?.copyWith(color: p.textDim)),
                          ] else ...[
                            AppIcon(IconAsset.edit, size: Metrics.iconSmall, color: p.brassText),
                            Text(
                              l.energy_noteLabel,
                              style: text.titleMedium?.copyWith(color: p.brassText, fontWeight: FontWeight.w700),
                            ),
                          ],
                          for (final tag in tags) TagBadge(tag),
                        ],
                      ),
                      if (entry.hasNote)
                        Padding(
                          padding: const EdgeInsets.only(top: Space.s4),
                          child: Text(entry.note!, style: text.bodyLarge?.copyWith(color: p.textDim)),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
