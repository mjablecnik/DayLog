import '../../l10n/app_localizations.dart';

/// One Tag of the fixed catalog, stored by its stable [key].
class EnergyTag {
  const EnergyTag(this.key, this.emoji, this.label);

  final String key;
  final String emoji;
  final String Function(AppLocalizations) label;
}

class TagGroup {
  const TagGroup(this.key, this.emoji, this.label, this.tags);

  final String key;
  final String emoji;
  final String Function(AppLocalizations) label;
  final List<EnergyTag> tags;
}

/// The 23 Tags in five groups, in display order.
final List<TagGroup> tagCatalog = [
  TagGroup('food', '🍽', (l) => l.energy_groupFood, [
    EnergyTag('coffee', '☕', (l) => l.energy_tagCoffee),
    EnergyTag('tea', '🍵', (l) => l.energy_tagTea),
    EnergyTag('energy_drink', '🥤', (l) => l.energy_tagEnergyDrink),
    EnergyTag('meal', '🍽', (l) => l.energy_tagMeal),
    EnergyTag('snack', '🥪', (l) => l.energy_tagSnack),
    EnergyTag('sweets', '🍰', (l) => l.energy_tagSweets),
    EnergyTag('water', '💧', (l) => l.energy_tagWater),
    EnergyTag('alcohol', '🍺', (l) => l.energy_tagAlcohol),
  ]),
  TagGroup('movement', '🏃', (l) => l.energy_groupMovement, [
    EnergyTag('fitness', '🏋️', (l) => l.energy_tagFitness),
    EnergyTag('sport', '🏃', (l) => l.energy_tagSport),
    EnergyTag('dance', '💃', (l) => l.energy_tagDance),
    EnergyTag('walk', '🚶', (l) => l.energy_tagWalk),
  ]),
  TagGroup('body', '🧍', (l) => l.energy_groupBody, [
    EnergyTag('nap', '😴', (l) => l.energy_tagNap),
    EnergyTag('pain', '🤕', (l) => l.energy_tagPain),
    EnergyTag('rest', '🧘', (l) => l.energy_tagRest),
  ]),
  TagGroup('work', '💼', (l) => l.energy_groupWork, [
    EnergyTag('deep_work', '💻', (l) => l.energy_tagDeepWork),
    EnergyTag('thinking', '🤔', (l) => l.energy_tagThinking),
    EnergyTag('meeting', '👥', (l) => l.energy_tagMeeting),
    EnergyTag('friends', '🫂', (l) => l.energy_tagFriends),
    EnergyTag('stress', '😤', (l) => l.energy_tagStress),
  ]),
  TagGroup('leisure', '🎮', (l) => l.energy_groupLeisure, [
    EnergyTag('tv', '📺', (l) => l.energy_tagTv),
    EnergyTag('pc_games', '🎮', (l) => l.energy_tagPcGames),
    EnergyTag('phone', '📱', (l) => l.energy_tagPhone),
  ]),
];

/// Every Tag by key.
final Map<String, EnergyTag> tagsByKey = {
  for (final group in tagCatalog)
    for (final tag in group.tags) tag.key: tag,
};
