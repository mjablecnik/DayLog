// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get app_name => 'DayLog';

  @override
  String get app_splashLoading => 'Nástěnka se připravuje…';

  @override
  String get app_tabQuests => 'Questy';

  @override
  String get app_tabMissions => 'Mise';

  @override
  String get app_tabSettings => 'Nastavení';

  @override
  String app_postedMissions(String names) {
    return 'Vyvěšeno: $names';
  }

  @override
  String get app_reconcileFailed =>
      'Pravidelné mise se nepodařilo zkontrolovat.';

  @override
  String get common_cancel => 'Zrušit';

  @override
  String get common_delete => 'Smazat';

  @override
  String get common_edit => 'Upravit';

  @override
  String get common_save => 'Uložit';

  @override
  String get common_retry => 'Zkusit znovu';

  @override
  String get common_close => 'Zavřít';

  @override
  String get common_continue => 'Pokračovat';

  @override
  String get common_back => 'Zpět';

  @override
  String get common_discard => 'Zahodit';

  @override
  String common_plusXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '+$xpString XP';
  }

  @override
  String common_questCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questů',
      few: '$count questy',
      one: '$count quest',
    );
    return '$_temp0';
  }

  @override
  String get common_today => 'dnes';

  @override
  String get common_yesterday => 'včera';

  @override
  String hero_level(int level) {
    return 'Úroveň $level';
  }

  @override
  String hero_nameAndLevel(String name, int level) {
    return '$name · Úroveň $level';
  }

  @override
  String hero_xpProgress(int current, int threshold) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat thresholdNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String thresholdString = thresholdNumberFormat.format(threshold);

    return '$currentString / $thresholdString XP';
  }

  @override
  String hero_xpRemaining(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'ještě $xpString';
  }

  @override
  String hero_levelBadgeLabel(int level) {
    return 'Úroveň $level';
  }

  @override
  String hero_progressLabel(int current, int threshold) {
    final intl.NumberFormat currentNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String currentString = currentNumberFormat.format(current);
    final intl.NumberFormat thresholdNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String thresholdString = thresholdNumberFormat.format(threshold);

    return 'Postup úrovně: $currentString z $thresholdString XP';
  }

  @override
  String get board_title => 'Nástěnka';

  @override
  String board_subtitle(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count otevřených',
      few: '$count otevřené',
      one: '$count otevřený',
    );
    return '$_temp0 · $date';
  }

  @override
  String get board_todaySection => 'Dnes';

  @override
  String get board_todoSection => 'Todo';

  @override
  String get board_todayEmpty =>
      'Přetáhni sem quest, na který se dnes chceš soustředit.';

  @override
  String get board_todoEmpty => 'Nové questy se vyvěsí sem.';

  @override
  String get quest_boardLabel => 'Nástěnka';

  @override
  String get quest_boardNone => 'Mimo nástěnku';

  @override
  String get board_doneSection => 'Splněno dnes';

  @override
  String board_doneSummary(int count, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questů',
      few: '$count questy',
      one: '$count quest',
    );
    return '$_temp0 · $xpString XP';
  }

  @override
  String get board_emptyTitle => 'Nástěnka je prázdná';

  @override
  String get board_emptyBody =>
      'Questy, které patří do mise, najdeš v záložce Mise. Klepni na tlačítko + a vyvěs vlastní quest — třeba něco, co jsi dnes stejně chtěl udělat. Za každý splněný získáš XP.';

  @override
  String get board_swipeHint =>
      'Tažením doleva upravíš nebo smažeš · klepnutím na kroužek splníš';

  @override
  String board_rewardWithdrawn(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Vráceno $xpString XP';
  }

  @override
  String board_rewardWithdrawnMissionReopened(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Vráceno $xpString XP · mise je znovu otevřená';
  }

  @override
  String quest_completedTodayAt(String time) {
    return 'dnes $time';
  }

  @override
  String get quest_completedYesterday => 'včera';

  @override
  String quest_completedOn(String date) {
    return '$date';
  }

  @override
  String get quest_deadlineLabel => 'Termín';

  @override
  String get quest_deadlineNone => 'Bez termínu';

  @override
  String get quest_deadlineLinkedHint =>
      'Quest se zobrazí v kalendáři jako událost.';

  @override
  String quest_dueOn(String date) {
    return 'Termín $date';
  }

  @override
  String quest_overdueOn(String date) {
    return 'Po termínu: $date';
  }

  @override
  String get quest_effortMoment => 'Chvilka';

  @override
  String get quest_effortHour => 'Hodinka';

  @override
  String get quest_effortPart => 'Část dne';

  @override
  String get quest_effortDay => 'Celý den';

  @override
  String get quest_effortMomentTime => 'do ~30 min';

  @override
  String get quest_effortHourTime => 'do ~2 h';

  @override
  String get quest_effortPartTime => '2–4 h';

  @override
  String get quest_effortDayTime => 'celý den';

  @override
  String get quest_effortHint =>
      'Zvol podle toho, kolik času ti to zabere. Cesta, čekání nebo něco nepříjemného? Klidně o stupeň výš — za námahu patří víc XP.';

  @override
  String get a11y_addQuest => 'Vyvěsit quest';

  @override
  String get a11y_addMission => 'Zahájit misi';

  @override
  String a11y_completeQuest(String name) {
    return 'Splnit quest $name';
  }

  @override
  String a11y_reopenQuest(String name) {
    return 'Znovu otevřít quest $name';
  }

  @override
  String get a11y_dragHint => 'Podrž a táhni';

  @override
  String a11y_editQuest(String name) {
    return 'Upravit quest $name';
  }

  @override
  String a11y_deleteQuest(String name) {
    return 'Smazat quest $name';
  }

  @override
  String a11y_editMission(String name) {
    return 'Upravit misi $name';
  }

  @override
  String a11y_deleteMission(String name) {
    return 'Smazat misi $name';
  }

  @override
  String a11y_openMission(String name) {
    return 'Otevřít misi $name';
  }

  @override
  String get a11y_missionMenu => 'Nabídka mise';

  @override
  String a11y_effort(int step, int total) {
    return 'Námaha $step ze $total';
  }

  @override
  String a11y_missionProgress(int done, int total) {
    return 'Splněno $done z $total questů';
  }

  @override
  String a11y_questCompleted(String name, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Quest $name splněn, +$xpString XP';
  }

  @override
  String a11y_questReopened(String name) {
    return 'Quest $name je znovu otevřený';
  }

  @override
  String a11y_missionCompleted(String name, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Mise $name splněna, bonus +$xpString XP';
  }

  @override
  String a11y_missionReopened(String name) {
    return 'Mise $name je znovu otevřená';
  }

  @override
  String a11y_levelUp(int level) {
    return 'Nová úroveň $level';
  }

  @override
  String get a11y_dismissReward => 'Zavřít odměnu';

  @override
  String get a11y_removeRow => 'Odebrat řádek';

  @override
  String get a11y_pickPostingDay => 'Vybrat den vyvěšení';

  @override
  String get quest_sheetCreateTitle => 'Nový quest';

  @override
  String get quest_sheetEditTitle => 'Upravit quest';

  @override
  String get quest_nameLabel => 'Co je třeba vykonat';

  @override
  String get quest_namePlaceholder => 'Pověsit prádlo';

  @override
  String get quest_effortLabel => 'Námaha';

  @override
  String get quest_missionLabel => 'Součást mise';

  @override
  String get quest_missionNone => 'Bez mise';

  @override
  String quest_addedToMission(String name) {
    return 'Přidáno do mise $name';
  }

  @override
  String get quest_noteLabel => 'Poznámka';

  @override
  String get quest_notePlaceholder =>
      'Nepovinné — kde, jak, na co nezapomenout…';

  @override
  String get quest_createAction => 'Vyvěsit quest';

  @override
  String get quest_doneLockedHint =>
      'U splněného questu jde změnit jen název a poznámku.';

  @override
  String get quest_deleteTitle => 'Smazat quest?';

  @override
  String quest_deleteBody(String name) {
    return 'Quest „$name“ bude smazán.';
  }

  @override
  String quest_deleteDoneBody(String name) {
    return 'Quest „$name“ bude smazán. Už získané XP ti zůstanou.';
  }

  @override
  String get sheet_discardTitle => 'Zahodit změny?';

  @override
  String get sheet_discardBody => 'Co jsi zadal, se neuloží.';

  @override
  String get sheet_keepEditing => 'Pokračovat v úpravách';

  @override
  String get reward_questComplete => 'QUEST SPLNĚNO';

  @override
  String get reward_levelUp => 'NOVÁ ÚROVEŇ';

  @override
  String get reward_missionComplete => 'MISE SPLNĚNA';

  @override
  String reward_levelUpBody(int level) {
    return 'Dosáhl jsi úrovně $level';
  }

  @override
  String reward_levelNumber(int level) {
    return '$level';
  }

  @override
  String reward_missionLine(String name) {
    return 'Mise · $name';
  }

  @override
  String reward_missionProgress(int done, int total) {
    return '$done z $total questů';
  }

  @override
  String reward_missionRemaining(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Zbývá $xpString XP';
  }

  @override
  String reward_missionBonusHint(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Dokončení mise přinese dalších +$xpString XP';
  }

  @override
  String get reward_missionReady =>
      'Všechny questy jsou splněné — dokonči misi a získej bonus.';

  @override
  String get reward_completeMission => 'Dokončit misi';

  @override
  String get missions_title => 'Mise';

  @override
  String missions_openCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rozehraných',
      few: '$count rozehrané',
      one: '$count rozehraná',
    );
    return '$_temp0';
  }

  @override
  String missions_doneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dokončených',
      few: '$count dokončené',
      one: '$count dokončená',
    );
    return '$_temp0';
  }

  @override
  String get missions_sectionOpen => 'Rozehrané';

  @override
  String get missions_sectionDoneToday => 'Dokončeno dnes';

  @override
  String missions_remaining(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Zbývá: $xpString XP';
  }

  @override
  String get missions_bonusCaption => 'za dokončení';

  @override
  String get missions_earnedCaption => 'získáno';

  @override
  String get missions_readyToComplete => 'Připraveno k dokončení';

  @override
  String missions_completedLine(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questů',
      few: '$count questy',
      one: '$count quest',
    );
    return '$_temp0 · dokončeno dnes v $time';
  }

  @override
  String get missions_emptyTitle => 'Zatím žádné mise';

  @override
  String get missions_emptyBody =>
      'Mise je větší cíl složený z questů. Za její dokončení získáš bonusové XP.';

  @override
  String get missions_emptyAction => 'Zahájit misi';

  @override
  String get missions_recurringCaption => 'Pravidelná mise';

  @override
  String get mission_sheetCreateTitle => 'Nová mise';

  @override
  String get mission_sheetEditTitle => 'Upravit misi';

  @override
  String get mission_nameLabel => 'Název mise';

  @override
  String get mission_namePlaceholder => 'Velký podzimní úklid';

  @override
  String get mission_bonusLabel => 'Odměna za dokončení';

  @override
  String get mission_bonusSmall => 'Malá';

  @override
  String get mission_bonusMedium => 'Střední';

  @override
  String get mission_bonusLarge => 'Velká';

  @override
  String get mission_bonusHelp => 'Navíc k XP za jednotlivé questy.';

  @override
  String mission_questsLabel(int count) {
    return 'Questy v misi · $count';
  }

  @override
  String get mission_questNamePlaceholder => 'Název questu';

  @override
  String get mission_addQuest => 'Přidat quest';

  @override
  String get mission_createAction => 'Zahájit misi';

  @override
  String get mission_editBonusNote => 'Už získaný bonus se nezmění.';

  @override
  String get mission_editQuestsNote =>
      'Questy mise se upravují na jejím detailu.';

  @override
  String get time_reminderEveryDay => 'Každý den';

  @override
  String get mission_progressLabel => 'Postup';

  @override
  String mission_progressText(int done, int total) {
    return '$done z $total questů splněno';
  }

  @override
  String mission_bonusOnCompletion(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return '+$xpString XP za dokončení';
  }

  @override
  String get mission_sectionRemaining => 'Zbývá';

  @override
  String get mission_sectionDone => 'Splněno';

  @override
  String mission_sectionSummary(int count, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questů',
      few: '$count questy',
      one: '$count quest',
    );
    return '$_temp0 · $xpString XP';
  }

  @override
  String get mission_menuEdit => 'Upravit misi';

  @override
  String get mission_menuAddQuest => 'Přidat quest';

  @override
  String get mission_menuDelete => 'Smazat misi';

  @override
  String get mission_addQuestToMission => 'Přidat quest do mise';

  @override
  String get mission_completeAction => 'Dokončit misi';

  @override
  String get mission_completedTitle => 'Mise splněna';

  @override
  String mission_completedBonus(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Získán bonus +$xpString XP';
  }

  @override
  String mission_completedOn(String date) {
    return 'Dokončeno $date';
  }

  @override
  String get mission_bonusWithdrawn =>
      'Bonus byl odebrán, mise je znovu otevřená.';

  @override
  String get mission_emptyTitle => 'Mise zatím nemá žádné questy';

  @override
  String get mission_emptyBody =>
      'Klepni na „Přidat quest“ a vyvěs první krok.';

  @override
  String get mission_deleteTitle => 'Smazat misi?';

  @override
  String mission_deleteBody(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mise „$name“ bude smazána včetně $count questů. Už získané XP ti zůstanou.',
      one:
          'Mise „$name“ bude smazána včetně $count questu. Už získané XP ti zůstanou.',
      zero: 'Mise „$name“ bude smazána. Už získané XP ti zůstanou.',
    );
    return '$_temp0';
  }

  @override
  String get settings_title => 'Nastavení';

  @override
  String get settings_groupProfile => 'Profil';

  @override
  String get settings_groupLanguage => 'Jazyk';

  @override
  String get settings_groupAppearance => 'Vzhled';

  @override
  String get settings_groupRules => 'Pravidelné mise';

  @override
  String get settings_licenses => 'Licence';

  @override
  String get settings_groupAbout => 'O aplikaci';

  @override
  String get settings_heroNameLabel => 'Jméno hrdiny';

  @override
  String get settings_heroNamePlaceholder => 'Jak ti máme říkat?';

  @override
  String settings_heroNameCounter(int current, int max) {
    return '$current / $max';
  }

  @override
  String settings_totalXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Celkem $xpString XP';
  }

  @override
  String get settings_languageCs => 'Čeština';

  @override
  String get settings_languageEn => 'English';

  @override
  String get settings_themeLight => 'Světlý';

  @override
  String get settings_themeDark => 'Tmavý';

  @override
  String get settings_themeSystem => 'Systém';

  @override
  String settings_version(String version) {
    return 'verze $version';
  }

  @override
  String settings_rulesActive(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aktivních',
      few: '$count aktivní',
      one: '$count aktivní',
    );
    return '$_temp0';
  }

  @override
  String get rule_addRow => 'Přidat pravidelnou misi';

  @override
  String get rule_addHint =>
      'Ručně vyvěšená mise nahradí nejbližší automatickou.';

  @override
  String get rule_postNow => 'Vyvěsit teď';

  @override
  String get rule_posted => 'Vyvěšeno';

  @override
  String get rule_cadenceDaily => 'Denně';

  @override
  String get rule_cadenceWeekly => 'Týdně';

  @override
  String get rule_cadenceBiweekly => 'Každé 2 týdny';

  @override
  String get rule_cadenceMonthly => 'Měsíčně';

  @override
  String get rule_cadenceQuarterly => 'Čtvrtletně';

  @override
  String get rule_cadenceYearly => 'Ročně';

  @override
  String rule_line(String cadence, int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questů',
      few: '$count questy',
      one: '$count quest',
    );
    return '$cadence · $_temp0 · příště $date';
  }

  @override
  String rule_postedMessage(String name) {
    return 'Mise „$name“ vyvěšena.';
  }

  @override
  String get rule_postedSkippedNote =>
      'Nejbližší plánované vyvěšení se přeskočí.';

  @override
  String get rule_postedClosedNote =>
      'Nedokončená předchozí mise byla uzavřena bez bonusu.';

  @override
  String get rule_sheetTitle => 'Pravidelná mise';

  @override
  String get rule_sheetEditTitle => 'Upravit pravidlo';

  @override
  String get rule_nameLabel => 'Název mise';

  @override
  String get rule_cadenceLabel => 'Opakování';

  @override
  String get rule_postingDayLabel => 'Vyvěsit vždy';

  @override
  String rule_postingMonthDay(int day) {
    return '$day. den v měsíci';
  }

  @override
  String get rule_postingDayWeekdayTitle => 'Den v týdnu';

  @override
  String get rule_postingDayMonthTitle => 'Den v měsíci';

  @override
  String get rule_postingDayDateTitle => 'Datum';

  @override
  String get rule_helpNoCarryOver =>
      'Nedokončené questy z minulého období se nepřenášejí. Ruční vyvěšení (v Nastavení) nahradí nejbližší automatické.';

  @override
  String get rule_editNote => 'Změny se projeví až u příště vyvěšené mise.';

  @override
  String get rule_saveAction => 'Uložit pravidlo';

  @override
  String get rule_deleteAction => 'Smazat pravidlo';

  @override
  String get rule_deleteTitle => 'Smazat pravidlo?';

  @override
  String rule_deleteBody(String name) {
    return 'Právě vyvěšená mise zůstane, ale podle pravidla „$name“ se už další mise vyvěšovat nebudou.';
  }

  @override
  String get error_nameRequired => 'Zadej název.';

  @override
  String get error_nameTooLong => 'Název může mít nejvýše 80 znaků.';

  @override
  String get error_noteTooLong => 'Poznámka může mít nejvýše 500 znaků.';

  @override
  String get error_heroNameTooLong => 'Jméno může mít nejvýše 40 znaků.';

  @override
  String get error_noQuestTemplate => 'Přidej alespoň jeden quest s názvem.';

  @override
  String get error_missionNotOpen =>
      'Tato mise už není otevřená. Vyber jinou, nebo žádnou.';

  @override
  String get error_validation => 'Zadaná hodnota není platná.';

  @override
  String get error_itemChanged =>
      'Položka se mezitím změnila. Seznam jsme obnovili.';

  @override
  String get error_storage => 'Data se nepodařilo uložit. Nic se nezměnilo.';

  @override
  String get error_unknown => 'Něco se pokazilo.';

  @override
  String get app_tabCalendar => 'Kalendář';

  @override
  String get calendar_today => 'Dnes';

  @override
  String get calendar_prevMonth => 'Předchozí měsíc';

  @override
  String get calendar_nextMonth => 'Další měsíc';

  @override
  String get calendar_pickMonth => 'Vybrat měsíc a rok';

  @override
  String get calendar_search => 'Hledat události';

  @override
  String get calendar_filter => 'Filtrovat podle typu';

  @override
  String get calendar_add => 'Přidat událost';

  @override
  String calendar_cellLabel(String date, int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString událostí',
      few: '$countString události',
      one: '1 událost',
      zero: 'žádné události',
    );
    return '$date, $_temp0';
  }

  @override
  String calendar_moreEvents(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '+$countString';
  }

  @override
  String get calendar_monthPickerTitle => 'Měsíc a rok';

  @override
  String get calendar_prevYear => 'Předchozí rok';

  @override
  String get calendar_nextYear => 'Další rok';

  @override
  String get calendar_filterTitle => 'Typy událostí';

  @override
  String get calendar_filterDone => 'Hotovo';

  @override
  String get calendar_filterShowAll => 'Zobrazit všechny typy';

  @override
  String get calendar_filterHidesAll => 'Filtr schovává všechny události.';

  @override
  String get calendar_typeDance => 'Tanec';

  @override
  String get calendar_typeWork => 'Práce';

  @override
  String get calendar_typeBirthday => 'Narozeniny';

  @override
  String get calendar_typeNameDay => 'Jmeniny';

  @override
  String get calendar_typePublicHoliday => 'Státní svátek';

  @override
  String get calendar_typeNotableDay => 'Významný den';

  @override
  String get calendar_typeGaming => 'Hraní her';

  @override
  String get calendar_typeDoctor => 'Doktor';

  @override
  String get calendar_typeOffice => 'Úřad';

  @override
  String get calendar_typeHairdresser => 'Kadeřnice';

  @override
  String get calendar_typeMeeting => 'Meeting';

  @override
  String get calendar_typeSeminar => 'Seminář';

  @override
  String get calendar_typeLesson => 'Lekce';

  @override
  String get calendar_typeQuest => 'Quest';

  @override
  String get calendar_allDay => 'Celý den';

  @override
  String calendar_dayEvents(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString událostí',
      few: '$countString události',
      one: '1 událost',
      zero: 'Žádné události',
    );
    return '$_temp0';
  }

  @override
  String get calendar_dayEmpty => 'Žádné události';

  @override
  String get calendar_start => 'Začátek';

  @override
  String get calendar_end => 'Konec';

  @override
  String get calendar_notes => 'Podrobnosti';

  @override
  String get calendar_repeat => 'Opakovat';

  @override
  String get calendar_location => 'Adresa';

  @override
  String get calendar_notSet => 'Nenastaveno';

  @override
  String calendar_completedAt(String time, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Splněno v $time · +$xpString XP';
  }

  @override
  String get calendar_edit => 'Upravit';

  @override
  String get calendar_duplicate => 'Duplikovat';

  @override
  String get calendar_menu => 'Další akce';

  @override
  String get calendar_locationCopied => 'Adresa zkopírována';

  @override
  String get calendar_eventGone => 'Událost už neexistuje.';

  @override
  String get calendar_repeatNever => 'Nikdy';

  @override
  String get calendar_repeatDaily => 'Každý den';

  @override
  String get calendar_repeatWeekly => 'Každý týden';

  @override
  String get calendar_repeatMonthly => 'Každý měsíc';

  @override
  String get calendar_repeatYearly => 'Každý rok';

  @override
  String get calendar_repeatEaster => 'Každý rok podle Velikonoc';

  @override
  String get calendar_repeatNth => 'Každý rok podle dne v týdnu';

  @override
  String get calendar_repeatDescDaily => 'každý den';

  @override
  String calendar_repeatDescWeekly(String weekday) {
    return '$weekday každý týden';
  }

  @override
  String calendar_repeatDescMonthly(int day) {
    final intl.NumberFormat dayNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String dayString = dayNumberFormat.format(day);

    return 'každý měsíc $dayString.';
  }

  @override
  String calendar_repeatDescYearly(String date) {
    return 'každý rok $date';
  }

  @override
  String get calendar_repeatDescEaster => 'každý rok podle Velikonoc';

  @override
  String calendar_repeatDescNth(String ordinal, String weekday, String month) {
    return 'každý rok, $ordinal $weekday ($month)';
  }

  @override
  String calendar_repeatUntil(String repeat, String date) {
    return '$repeat, do $date';
  }

  @override
  String get calendar_repeatEnds => 'Konec opakování';

  @override
  String get calendar_repeatNoEnd => 'Bez konce';

  @override
  String get calendar_formCreateTitle => 'Nová událost';

  @override
  String get calendar_formEditTitle => 'Upravit událost';

  @override
  String get calendar_formNameHint => 'Název události';

  @override
  String get calendar_formNoteHint => 'Přidat podrobnosti';

  @override
  String get calendar_formLocationHint => 'Adresa';

  @override
  String get calendar_formType => 'Typ události';

  @override
  String get calendar_onBoard => 'Na nástěnku';

  @override
  String calendar_onBoardXp(int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Za splnění: +$xpString XP';
  }

  @override
  String calendar_addressSuggestion(String address) {
    return 'Použít adresu $address';
  }

  @override
  String get calendar_errorName => 'Zadej název události.';

  @override
  String get calendar_errorNameLong => 'Název je příliš dlouhý.';

  @override
  String get calendar_errorEnd => 'Konec nemůže být před začátkem.';

  @override
  String get calendar_errorRepeatEnd =>
      'Konec opakování nemůže být před začátkem.';

  @override
  String get calendar_errorNoteLong => 'Podrobnosti jsou příliš dlouhé.';

  @override
  String get calendar_errorLocationLong => 'Adresa je příliš dlouhá.';

  @override
  String get calendar_saveFailed => 'Uložení se nepovedlo. Zkus to znovu.';

  @override
  String get calendar_deleteTitle => 'Smazat událost?';

  @override
  String calendar_deleteBody(String name) {
    return 'Událost „$name“ se smaže.';
  }

  @override
  String calendar_deleteRepeatBody(String name) {
    return 'Událost „$name“ se opakuje. Co chceš smazat?';
  }

  @override
  String get calendar_deleteOnlyThis => 'Jen tuto událost';

  @override
  String get calendar_deleteThisAndFollowing => 'Tuto a všechny další';

  @override
  String get calendar_deleteAll => 'Všechny události v sérii';

  @override
  String calendar_deleted(String name) {
    return 'Událost „$name“ smazána';
  }

  @override
  String get calendar_undo => 'Zpět';

  @override
  String get calendar_deleteFailed => 'Smazání se nepovedlo.';

  @override
  String get calendar_searchPrompt => 'Napiš název, podrobnosti nebo místo.';

  @override
  String get calendar_searchNone => 'Nic nenalezeno';

  @override
  String a11y_completeEvent(String name) {
    return 'Splnit událost $name';
  }

  @override
  String a11y_reopenEvent(String name) {
    return 'Vrátit událost $name';
  }

  @override
  String a11y_eventCompleted(String name, int xp) {
    final intl.NumberFormat xpNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String xpString = xpNumberFormat.format(xp);

    return 'Událost $name splněna, +$xpString XP';
  }

  @override
  String get calendar_taskAllDay => 'Celý den';

  @override
  String get calendar_clearRepeatEnd => 'Zrušit konec opakování';

  @override
  String get app_tabNotes => 'Poznámky';

  @override
  String get notes_title => 'Poznámky';

  @override
  String notes_folderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count složek',
      few: '$count složky',
      one: '$count složka',
    );
    return '$_temp0';
  }

  @override
  String notes_noteCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count poznámek',
      few: '$count poznámky',
      one: '$count poznámka',
    );
    return '$_temp0';
  }

  @override
  String get notes_folderEmpty => 'Prázdná složka';

  @override
  String get notes_sectionFolders => 'Složky';

  @override
  String get notes_sectionNotes => 'Poznámky';

  @override
  String get notes_emptyTitle => 'Zatím tu nic není';

  @override
  String get notes_emptyBody => 'Přidej poznámku nebo složku tlačítkem plus.';

  @override
  String get notes_addTitle => 'Přidat';

  @override
  String get notes_addNote => 'Nová poznámka';

  @override
  String get notes_addNoteHint => 'Prázdná stránka s editorem';

  @override
  String get notes_addFolder => 'Nová složka';

  @override
  String get notes_addFolderHint => 'Pro třídění poznámek a dalších složek';

  @override
  String notes_addWhere(String place) {
    return 'Vytvoří se ve složce $place';
  }

  @override
  String get notes_createFolder => 'Vytvořit složku';

  @override
  String get notes_nameLabel => 'Název';

  @override
  String get notes_renameTitle => 'Přejmenovat';

  @override
  String get notes_moveTitle => 'Přesunout';

  @override
  String notes_moveNote(String name) {
    return 'Poznámka „$name“';
  }

  @override
  String notes_moveFolder(String name) {
    return 'Složka „$name“';
  }

  @override
  String get notes_moveRootTag => 'nejvyšší úroveň';

  @override
  String get notes_moveCurrentTag => 'současné umístění';

  @override
  String notes_moveConfirm(String name) {
    return 'Přesunout do složky $name';
  }

  @override
  String get notes_actionRename => 'Přejmenovat';

  @override
  String get notes_actionMove => 'Přesunout';

  @override
  String get notes_actionDelete => 'Smazat';

  @override
  String get notes_actionTrash => 'Přesunout do koše';

  @override
  String notes_deleteFolderTitle(String name) {
    return 'Přesunout složku $name do koše?';
  }

  @override
  String notes_deleteFolderBody(String contents) {
    return 'Složka obsahuje $contents. Přesunou se do koše i s celým obsahem a po 30 dnech se smažou navždy.';
  }

  @override
  String notes_joinAnd(String first, String second) {
    return '$first a $second';
  }

  @override
  String get notes_deleteConfirm => 'Přesunout do koše';

  @override
  String get notes_movedToTrash => 'Přesunuto do koše';

  @override
  String get notes_untitled => 'Bez názvu';

  @override
  String get notes_errorGeneric => 'Nepodařilo se to provést.';

  @override
  String get notes_trashButton => 'Koš';

  @override
  String get trash_title => 'Koš';

  @override
  String trash_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek',
      few: '$count položky',
      one: '$count položka',
    );
    return '$_temp0';
  }

  @override
  String get trash_info =>
      'Položky zůstávají v koši 30 dní a pak se smažou navždy. Složka se obnoví i s obsahem.';

  @override
  String get trash_section => 'Smazané';

  @override
  String trash_noteLine(String from, String when) {
    return 'z $from · $when';
  }

  @override
  String trash_folderLine(String notes, String from, String when) {
    return 'složka, $notes · z $from · $when';
  }

  @override
  String trash_daysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      few: '$days dny',
      one: '1 den',
    );
    return 'smaže se za $_temp0';
  }

  @override
  String get trash_restore => 'Obnovit';

  @override
  String get trash_forever => 'Navždy';

  @override
  String get trash_emptyAction => 'Vysypat koš';

  @override
  String get trash_emptyStateTitle => 'Koš je prázdný';

  @override
  String get trash_emptyStateBody =>
      'Smazané poznámky a složky tu zůstanou 30 dní.';

  @override
  String get trash_foreverTitle => 'Smazat navždy?';

  @override
  String trash_foreverBody(String name) {
    return '$name se smaže natrvalo i s obsahem a nepůjde vrátit.';
  }

  @override
  String get trash_foreverConfirm => 'Smazat navždy';

  @override
  String get trash_emptyTitle => 'Vysypat koš?';

  @override
  String trash_emptyBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count položek se smaže',
      few: '$count položky se smažou',
      one: '$count položka se smaže',
    );
    return '$_temp0 natrvalo i s obsahem a nepůjde vrátit.';
  }

  @override
  String get trash_restored => 'Obnoveno';

  @override
  String get trash_openHint => 'Klepnutím otevřete náhled';

  @override
  String get trash_previewEmpty => 'Prázdná poznámka';

  @override
  String get trash_deleted => 'Smazáno navždy';

  @override
  String get trash_emptied => 'Koš je vysypaný';

  @override
  String get editor_done => 'Hotovo';

  @override
  String get editor_hint => 'Začni psát…';

  @override
  String get editor_titleHint => 'Název';

  @override
  String get editor_saveFailed => 'Poznámku se nepodařilo uložit.';

  @override
  String get editor_tooLong =>
      'Poznámka je příliš dlouhá, nejvýše 100 000 znaků.';

  @override
  String get editor_fmtBold => 'Tučně';

  @override
  String get editor_fmtItalic => 'Kurzíva';

  @override
  String get editor_fmtHeading => 'Nadpis';

  @override
  String get editor_fmtList => 'Odrážky';

  @override
  String get editor_fmtChecklist => 'Úkoly';

  @override
  String get editor_fmtQuote => 'Citace';

  @override
  String get editor_fmtCode => 'Kód';

  @override
  String get editor_fmtLink => 'Odkaz';

  @override
  String get editor_linkLabel => 'Adresa';

  @override
  String get editor_linkApply => 'Použít odkaz';

  @override
  String get a11y_nodeMenu => 'Nabídka položky';

  @override
  String a11y_openFolder(String name) {
    return 'Otevřít složku $name';
  }

  @override
  String a11y_openNote(String name) {
    return 'Otevřít poznámku $name';
  }

  @override
  String a11y_renameNode(String name) {
    return 'Přejmenovat $name';
  }

  @override
  String a11y_moveNode(String name) {
    return 'Přesunout $name';
  }

  @override
  String a11y_trashNode(String name) {
    return 'Smazat $name';
  }

  @override
  String a11y_restoreNode(String name) {
    return 'Obnovit $name';
  }

  @override
  String a11y_foreverNode(String name) {
    return 'Smazat $name navždy';
  }

  @override
  String a11y_breadcrumbTo(String name) {
    return 'Přejít na $name';
  }

  @override
  String get a11y_taskToggle => 'Přepnout splněno';

  @override
  String get settings_shortcutTitle => 'Zkratka na ploše';

  @override
  String get settings_shortcutSubtitle =>
      'Otevři DayLog jedním klepnutím rovnou na vybrané obrazovce.';

  @override
  String get settings_shortcutPickLabel => 'Kam má ikona otevřít aplikaci?';

  @override
  String get settings_shortcutCopyLink => 'Zkopírovat odkaz';

  @override
  String get settings_shortcutCopied => 'Odkaz zkopírován';

  @override
  String get settings_shortcutStep1 => 'Zkopíruj odkaz výše.';

  @override
  String get settings_shortcutStep2 =>
      'Otevři na iPhonu aplikaci Zkratky a klepni na +.';

  @override
  String get settings_shortcutStep3 =>
      'Klepni na Přidat akci, vyhledej Otevřít URL a vyber ji.';

  @override
  String get settings_shortcutStep4 =>
      'Do pole s adresou vlož zkopírovaný odkaz.';

  @override
  String get settings_shortcutStep5 =>
      'Klepni na ikonu sdílení a zvol Přidat na plochu.';

  @override
  String get settings_shortcutStep6 =>
      'Pojmenuj zkratku, případně změň ikonu, a potvrď tlačítkem Přidat.';

  @override
  String get settings_shortcutNote =>
      'Funguje jen na iPhonu. Hotovou ikonu pak můžeš přesunout i do složky.';

  @override
  String get settings_groupData => 'Data';

  @override
  String get settings_exportTitle => 'Exportovat data';

  @override
  String get settings_exportSubtitle =>
      'Uloží všechna data do jednoho souboru, který přeneseš jinam.';

  @override
  String get settings_exportFailed =>
      'Export se nepodařil. Zkus to prosím znovu.';

  @override
  String get shell_tabTimer => 'Časovač';

  @override
  String get shell_destinationHistory => 'Historie';

  @override
  String get shell_destinationStatistics => 'Statistiky';

  @override
  String get shell_groupTime => 'Čas';

  @override
  String get shell_groupPlanning => 'Plánování';

  @override
  String get shell_openMenu => 'Menu';

  @override
  String get time_commonCancel => 'Zrušit';

  @override
  String get time_commonBack => 'Zpět';

  @override
  String get time_commonSave => 'Uložit';

  @override
  String get time_commonDelete => 'Smazat';

  @override
  String get time_commonSubmit => 'Uložit';

  @override
  String get time_commonSkip => 'Přeskočit';

  @override
  String get time_commonReset => 'Resetovat';

  @override
  String get time_errorDatabaseUnavailable =>
      'Databáze není dostupná. Zkuste to prosím znovu.';

  @override
  String get time_errorSaveEntryFailed =>
      'Uložení záznamu se nezdařilo. Zkuste to prosím znovu.';

  @override
  String get time_errorSaveFailed =>
      'Uložení se nezdařilo. Zkuste to prosím znovu.';

  @override
  String get time_errorDescriptionEmpty => 'Popis nesmí být prázdný.';

  @override
  String get time_errorEndBeforeStart => 'Konec musí být po začátku.';

  @override
  String get time_errorOverlapEdit => 'Upravit ten záznam';

  @override
  String time_errorOverlap(String start, String end) {
    return 'Čas se kryje se záznamem $start–$end. Nejdřív upravte ten.';
  }

  @override
  String get time_errorGeneric => 'Něco se pokazilo. Zkuste to prosím znovu.';

  @override
  String get time_projectNameHint => 'Název projektu...';

  @override
  String get time_descriptionHint => 'Popiš, na čem jsi pracoval/a...';

  @override
  String get time_dayFieldStart => 'Den začátku';

  @override
  String get time_dayFieldEnd => 'Den konce';

  @override
  String get time_timeFieldStart => 'Začátek';

  @override
  String get time_timeFieldEnd => 'Konec';

  @override
  String time_durationMinutesLabel(int minutes) {
    return '$minutes min';
  }

  @override
  String time_durationMinutesOnly(int minutes) {
    return '${minutes}m';
  }

  @override
  String time_durationHoursOnly(int hours) {
    return '${hours}h';
  }

  @override
  String time_durationHoursMinutes(int hours, int minutes) {
    return '${hours}h ${minutes}m';
  }

  @override
  String get time_weekdayMon => 'Po';

  @override
  String get time_weekdayTue => 'Út';

  @override
  String get time_weekdayWed => 'St';

  @override
  String get time_weekdayThu => 'Čt';

  @override
  String get time_weekdayFri => 'Pá';

  @override
  String get time_weekdaySat => 'So';

  @override
  String get time_weekdaySun => 'Ne';

  @override
  String get time_activityWork => 'Práce';

  @override
  String get time_activityHousework => 'Domácí práce';

  @override
  String get time_activityCommute => 'Cestování';

  @override
  String get time_activityEntertainment => 'Zábava';

  @override
  String get time_activityExercise => 'Cvičení';

  @override
  String get time_activitySelfDevelopment => 'Seberozvoj';

  @override
  String get time_activityRest => 'Odpočinek';

  @override
  String get time_activityHygiene => 'Hygiena';

  @override
  String get time_activityMeal => 'Jídlo';

  @override
  String get time_activityMeeting => 'Meeting';

  @override
  String get time_activityCommunication => 'Komunikace';

  @override
  String get time_activityDance => 'Tanec';

  @override
  String get time_activityCourse => 'Kurz';

  @override
  String get time_activityIdle => 'Nicnedělání';

  @override
  String get time_activityOther => 'Ostatní';

  @override
  String get time_subtypePaid => 'Placená';

  @override
  String get time_subtypeUnpaid => 'Neplacená';

  @override
  String get time_subtypeEntertainmentActive => 'Aktivní zábava';

  @override
  String get time_subtypeEntertainmentPassive => 'Pasivní zábava';

  @override
  String get time_subtypeWalk => 'Procházka';

  @override
  String get time_subtypeRunning => 'Běhání';

  @override
  String get time_subtypeGym => 'Posilovna';

  @override
  String get time_subtypeBooks => 'Čtení knih';

  @override
  String get time_subtypeStudy => 'Studium';

  @override
  String get time_subtypeAi => 'Konzultace';

  @override
  String get time_subtypeRestActive => 'Aktivní odpočinek';

  @override
  String get time_subtypeRestPassive => 'Pasivní odpočinek';

  @override
  String get time_subtypeGeneral => 'Obecná';

  @override
  String get time_subtypeToilet => 'Toaleta';

  @override
  String get time_subtypeBreakfast => 'Snídaně';

  @override
  String get time_subtypeLunch => 'Oběd';

  @override
  String get time_subtypeDinner => 'Večeře';

  @override
  String get time_subtypeSnack => 'Svačina';

  @override
  String get time_subtypeShopping => 'Nákup';

  @override
  String get time_pickerTypeCaption => 'Typ';

  @override
  String time_pickerSubtypeHeading(String type) {
    return 'Upřesni: $type';
  }

  @override
  String get time_pickerSubtypeHint => 'Vyber jednu možnost';

  @override
  String get time_customNameHint => 'Co jsi dělal?';

  @override
  String get time_statsByCustomName => 'Ostatní podle názvu';

  @override
  String get time_timerPhaseReady => 'PŘIPRAVENO';

  @override
  String get time_timerPhaseFocus => 'SOUSTŘEDĚNÍ';

  @override
  String get time_timerPhasePaused => 'PAUZA';

  @override
  String get time_timerPhaseTimeUp => 'ČAS VYPRŠEL';

  @override
  String get time_timerPhaseLogging => 'UKLÁDÁNÍ';

  @override
  String get time_timerResetTitle => 'Resetovat časovač?';

  @override
  String get time_timerResetBody => 'Opravdu chcete resetovat časovač?';

  @override
  String get time_timerTimeUpTitle => 'Čas vypršel!';

  @override
  String get time_ringingDismiss => 'Zavřít';

  @override
  String get time_descriptionClearFormTooltip => 'Vymazat formulář';

  @override
  String get time_descriptionTitle => 'Co se ti podařilo?';

  @override
  String get time_editSheetTitle => 'Upravit popis';

  @override
  String get time_manualEntryTitle => 'Přidat záznam';

  @override
  String get time_historyTitle => 'Historie';

  @override
  String get time_historyLoadError => 'Načtení záznamů se nezdařilo.';

  @override
  String time_historyEntryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count záznamů',
      few: '$count záznamy',
      one: '$count záznam',
    );
    return '$_temp0';
  }

  @override
  String time_historyTotalLabel(String duration) {
    return 'Celkem: $duration';
  }

  @override
  String get time_historyDeleteEntryTitle => 'Smazat záznam?';

  @override
  String get time_historyDeleteEntryBody => 'Tuto akci nelze vrátit zpět.';

  @override
  String get time_historyDbUnavailableShort => 'Databáze není dostupná.';

  @override
  String get time_historyDeleteEntryFailed => 'Smazání záznamu se nezdařilo.';

  @override
  String get time_historyEmptyTitle => 'Pro tento den nejsou žádné záznamy';

  @override
  String get time_historyEmptySubtitle =>
      'Spusť časovač a začni sledovat svou práci';

  @override
  String get time_dayToday => 'Dnes';

  @override
  String get time_dayYesterday => 'Včera';

  @override
  String get time_statsTitle => 'Statistiky';

  @override
  String get time_statsPeriodDay => 'Den';

  @override
  String get time_statsPeriodWeek => 'Týden';

  @override
  String get time_statsLoadFailed => 'Nepodařilo se načíst statistiky.';

  @override
  String get time_statsThisWeek => 'Tento týden';

  @override
  String get time_statsNoEntriesPeriod => 'Žádné záznamy pro toto období';

  @override
  String get time_statsByActivityType => 'Podle typu aktivity';

  @override
  String get time_statsByProject => 'Podle projektu';

  @override
  String get time_statsTotalTracked => 'Celkem sledováno';

  @override
  String get time_statsUntrackedTime => 'Nesledovaný čas';

  @override
  String get time_settingsRemindersSection => 'Připomínky';

  @override
  String get time_settingsRecurringRemindersLabel => 'Opakované připomínky';

  @override
  String get time_settingsTestingSection => 'Testování';

  @override
  String get time_settingsTestNotificationButton =>
      'Testovací notifikace (za 5 s)';

  @override
  String get time_settingsShowModalDebugButton =>
      'Zobrazit modal přímo (debug)';

  @override
  String get time_settingsNoRemindersYet =>
      'Nejdříve vytvořte alespoň jednu opakovanou připomínku.';

  @override
  String time_settingsTestNotificationTitle(String name) {
    return '🧪 Test: $name';
  }

  @override
  String get time_settingsTestNotificationScheduled =>
      'Testovací notifikace přijde za 5 sekund.';

  @override
  String get time_settingsNoReminder => 'Žádná připomínka.';

  @override
  String get time_reminderDeleteTitle => 'Smazat připomínku?';

  @override
  String time_reminderDeleteBody(String name) {
    return 'Připomínka „$name“ bude trvale smazána.';
  }

  @override
  String get time_reminderDeleteFailed => 'Smazání připomínky se nezdařilo.';

  @override
  String get time_remindersEmptyTitle => 'Zatím nemáte žádné připomínky';

  @override
  String get time_remindersEmptySubtitle =>
      'Klepnutím na + vytvoř první připomínku';

  @override
  String get time_remindersLoadFailed => 'Nepodařilo se načíst připomínky.';

  @override
  String get time_reminderSnooze => 'Odložit';

  @override
  String get time_reminderDone => 'Hotovo';

  @override
  String get time_reminderCompletionUpdateFailed =>
      'Nepodařilo se aktualizovat stav dokončení.';

  @override
  String get time_reminderActiveToggleFailed =>
      'Nepodařilo se aktualizovat připomínku.';

  @override
  String time_reminderCapacityError(int available, int required) {
    return 'Nedostatek volných oznámení: k dispozici $available, potřeba $required.';
  }

  @override
  String get time_reminderDiscardTitle => 'Zahodit změny?';

  @override
  String get time_reminderDiscardBody => 'Neuložené změny budou ztraceny.';

  @override
  String get time_reminderDiscardConfirm => 'Zahodit';

  @override
  String get time_reminderEditTitle => 'Upravit připomínku';

  @override
  String get time_reminderNewTitle => 'Nová připomínka';

  @override
  String get time_reminderNameHint => 'Název';

  @override
  String get time_reminderFromLabel => 'Od';

  @override
  String get time_reminderToLabel => 'Do';

  @override
  String get time_reminderOvernightNote =>
      'Okno přesahuje přes půlnoc do dalšího dne.';

  @override
  String get time_reminderIntervalLabel => 'Interval opakování';

  @override
  String get time_reminderActiveDaysLabel => 'Aktivní dny';

  @override
  String get time_reminderActiveLabel => 'Aktivní';

  @override
  String get time_reminderEditBarrierLabel => 'Dialog pro úpravu připomínky';

  @override
  String get time_recurringReminderDefaultNotificationBody =>
      'Klepni pro otevření';

  @override
  String get time_durationDecreaseLabel => 'Zkrátit časovač';

  @override
  String get time_durationIncreaseLabel => 'Prodloužit časovač';

  @override
  String get time_timerStartLabel => 'Spustit časovač';

  @override
  String get time_timerPauseLabel => 'Pozastavit časovač';

  @override
  String get time_timerResumeLabel => 'Pokračovat v časovači';

  @override
  String get time_timerStopLabel => 'Zastavit a zapsat';

  @override
  String get time_timerFinishLabel => 'Dokončit hned';

  @override
  String get settings_importTitle => 'Importovat data';

  @override
  String get settings_importSubtitle =>
      'Načte soubor exportu z QuestLogu, TimeLogu nebo ze DayLogu.';

  @override
  String get settings_importConfirmTitle => 'Nahradit data?';

  @override
  String settings_importConfirmBody(
    String source,
    String version,
    String date,
    String summary,
  ) {
    return 'Soubor $source $version z $date nahradí tyto tabulky (řádků v souboru, řádků teď):\n$summary';
  }

  @override
  String settings_importSummaryLine(String table, int rows, int current) {
    return '$table: $rows / $current';
  }

  @override
  String get settings_importConfirmAction => 'Nahradit';

  @override
  String get settings_importDoneTitle => 'Import hotov';

  @override
  String settings_importDoneBody(int rows, int tables) {
    return 'Načteno $rows řádků do $tables tabulek.';
  }

  @override
  String get settings_importPreferencesFailed =>
      'Nastavení časovače a připomínek se nepodařilo uložit; data jsou načtená.';

  @override
  String get settings_importFailedNotJson =>
      'Soubor není export dat (není to platný JSON).';

  @override
  String get settings_importFailedWrongFormat =>
      'Tento soubor není export z QuestLogu, TimeLogu ani ze DayLogu.';

  @override
  String get settings_importFailedNewerFormat =>
      'Soubor je z novější verze, kterou tato aplikace neumí číst.';

  @override
  String settings_importFailedMissingSection(String detail) {
    return 'V souboru chybí část „$detail“.';
  }

  @override
  String settings_importFailedUnknownTable(String detail) {
    return 'Soubor obsahuje tabulku „$detail“, kterou aplikace nezná. Nic se nezměnilo.';
  }

  @override
  String settings_importFailedUnknownColumn(String detail) {
    return 'Soubor obsahuje sloupec „$detail“, který aplikace nezná. Nic se nezměnilo.';
  }

  @override
  String settings_importFailedForeignKey(String detail) {
    return 'Data v souboru na sebe neodkazují správně (tabulka „$detail“). Nic se nezměnilo.';
  }

  @override
  String settings_importFailedCountMismatch(String detail) {
    return 'Počet řádků nesedí ($detail). Nic se nezměnilo.';
  }

  @override
  String get settings_importFailedGeneric =>
      'Import se nepodařil. Nic se nezměnilo.';

  @override
  String get time_timerCompleteNotificationBody => 'Časovač doběhl!';

  @override
  String get time_liveActivityCompleted => 'Časovač doběhl!';

  @override
  String get time_liveActivityDone => 'Hotovo!';

  @override
  String get time_liveActivityPaused => 'pozastaveno';

  @override
  String get time_historySwipeHint =>
      'Klepnutím upravíš · tažením doleva smažeš';

  @override
  String time_historyGap(String duration) {
    return 'pauza $duration';
  }

  @override
  String get time_reminderSwipeHint =>
      'Klepnutím upravíš · tažením doleva smažeš · kroužkem označíš jako hotové';

  @override
  String get time_timerLogCaption => 'Zapsat';

  @override
  String get time_timerFinishCaption => 'Dokončit';

  @override
  String get settings_groupAppearanceLanguage => 'Vzhled a jazyk';

  @override
  String get settings_groupPlanning => 'Plánování';

  @override
  String get settings_groupDeviceData => 'Zařízení a data';

  @override
  String get settings_editHeroName => 'Upravit jméno';

  @override
  String get settings_languageCsShort => 'CZ';

  @override
  String get settings_languageEnShort => 'EN';

  @override
  String get time_statsTracked => 'Sledováno';

  @override
  String get time_statsUntracked => 'Nesledováno';

  @override
  String get time_reminderMinutesUnit => 'minut';

  @override
  String time_reminderWindow(String from, String to, int minutes) {
    return '$from–$to · každých $minutes min';
  }

  @override
  String get time_previousPeriod => 'Předchozí období';

  @override
  String get time_nextPeriod => 'Následující období';

  @override
  String get shell_modulesTitle => 'Moduly';

  @override
  String get shell_launcherHint =>
      'Tip: přejetím po tlačítku modulu se vrátíš na předchozí modul';

  @override
  String get shell_drawerSectionActivity => 'Aktivita';

  @override
  String get shell_drawerSectionTasks => 'Úkoly a cíle';

  @override
  String get shell_drawerSectionOffice => 'Kancelář';

  @override
  String get shell_moduleOffice => 'Kancelář';

  @override
  String shell_moduleButtonLabel(String module) {
    return '$module, přepnout modul';
  }

  @override
  String get shell_previousModule => 'Předchozí modul';

  @override
  String get settings_groupExperiments => 'Experimenty';

  @override
  String get settings_moduleButtonSide => 'Tlačítko modulů';

  @override
  String get settings_moduleButtonLeft => 'Vlevo';

  @override
  String get settings_moduleButtonRight => 'Vpravo';

  @override
  String get settings_drawerEnabled => 'Boční menu';

  @override
  String get settings_historyTagStyle => 'Štítek typu v Historii';

  @override
  String get settings_historyTagPill => 'Štítek';

  @override
  String get settings_historyTagSmall => 'Malý';

  @override
  String get settings_historyTagDot => 'Tečka';

  @override
  String get settings_historyTagText => 'Text';

  @override
  String get settings_titleWeight => 'Tloušťka nadpisů';

  @override
  String get energy_moduleName => 'Energie';

  @override
  String get energy_drawerSection => 'Energie';

  @override
  String get energy_tabRecord => 'Záznam';

  @override
  String get energy_tabDay => 'Den';

  @override
  String get energy_tabHistory => 'Historie';

  @override
  String get energy_recordTitle => 'Energie';

  @override
  String energy_lastCaption(String time) {
    return 'Naposledy · $time';
  }

  @override
  String get energy_agoNow => 'právě teď';

  @override
  String energy_agoMinutes(int minutes) {
    return 'před $minutes min';
  }

  @override
  String energy_agoHours(int hours) {
    return 'před $hours h';
  }

  @override
  String energy_agoDays(int days) {
    return 'před $days d';
  }

  @override
  String energy_moodValue(int mood) {
    return '$mood / 5';
  }

  @override
  String get energy_moodLabel => 'nálada';

  @override
  String energy_focusChip(int focus) {
    return 'soustředění $focus %';
  }

  @override
  String get energy_emptyCardTitle => 'Zatím žádný záznam';

  @override
  String get energy_emptyCardBody => 'Zapiš, jak se právě cítíš.';

  @override
  String energy_nextReminder(String time) {
    return 'Další připomínka v $time';
  }

  @override
  String get energy_noNextReminder => 'Dnes už žádná připomínka';

  @override
  String get energy_remindersOff => 'Připomínky vypnuté';

  @override
  String get energy_notificationsDenied =>
      'Notifikace nejsou povolené v nastavení iPhonu';

  @override
  String energy_intervalEveryMinutes(int minutes) {
    return 'každých $minutes min';
  }

  @override
  String get energy_intervalEveryHour => 'každou hodinu';

  @override
  String energy_windowSummary(String interval, String from, String to) {
    return '$interval, $from–$to';
  }

  @override
  String energy_todayRow(int count, int average) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dnes $count záznamů',
      few: 'Dnes $count záznamy',
      one: 'Dnes $count záznam',
    );
    return '$_temp0 · Ø $average %';
  }

  @override
  String get energy_todayRowEmpty => 'Dnes zatím bez záznamu';

  @override
  String energy_todaySleep(String length) {
    return 'spánek $length';
  }

  @override
  String get energy_newEntry => 'Nový záznam';

  @override
  String get energy_note => 'Poznámka';

  @override
  String get energy_goToSleep => 'Jdu spát';

  @override
  String get energy_wakeUp => 'Vstávám · ranní záznam';

  @override
  String get energy_cancelSleep => 'Zrušit spánek';

  @override
  String get energy_nightTitle => 'Dobrou noc';

  @override
  String energy_nightBody(String time) {
    return 'Usínáš ve $time. Připomínky jsou do rána ztlumené.';
  }

  @override
  String get energy_asleepSince => 'Spíš od';

  @override
  String get energy_entryTitle => 'Jak se teď cítíš?';

  @override
  String get energy_editTitle => 'Upravit záznam';

  @override
  String get energy_energy => 'Energie';

  @override
  String get energy_energyMin => '0 · úplně bez energie';

  @override
  String get energy_energyMax => '100 · plná energie';

  @override
  String get energy_mood => 'Nálada';

  @override
  String get energy_moodMin => '1 · mizerná';

  @override
  String get energy_moodMax => '5 · skvělá';

  @override
  String get energy_focus => 'Soustředění';

  @override
  String get energy_optional => 'nepovinné';

  @override
  String get energy_focusMin => '0 · nesoustředím se';

  @override
  String get energy_focusMax => '100 · plně soustředěný';

  @override
  String get energy_unset => 'nevyplněno';

  @override
  String get energy_clearValue => 'Odebrat hodnotu';

  @override
  String energy_lastTick(int value) {
    return 'naposledy $value %';
  }

  @override
  String energy_percent(int value) {
    return '$value %';
  }

  @override
  String get energy_entryNoteHint => 'Co se změnilo?';

  @override
  String get energy_unchanged => 'Beze změny';

  @override
  String get energy_save => 'Uložit';

  @override
  String get energy_delete => 'Smazat';

  @override
  String get energy_morningTitle => 'Dobré ráno';

  @override
  String get energy_sleepQuality => 'Kvalita spánku';

  @override
  String get energy_sleepQualityHint => '1 mizerně · 5 výborně';

  @override
  String get energy_sleepQualityMin => 'mizerně';

  @override
  String get energy_sleepQualityMax => 'výborně';

  @override
  String get energy_nightWakeups => 'Vzbudil ses v noci';

  @override
  String energy_wakeupsValue(int count) {
    return '$count×';
  }

  @override
  String get energy_sleepAdd => 'Doplnit';

  @override
  String get energy_sleepStartChip => 'Usnutí';

  @override
  String get energy_wakeChip => 'Probuzení';

  @override
  String energy_durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String energy_durationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get energy_morningNoteHint => 'Jak se dnes cítíš?';

  @override
  String get energy_saveMorning => 'Uložit ráno';

  @override
  String get energy_noteTitle => 'Poznámka';

  @override
  String get energy_noteHint => 'Co máš na mysli?';

  @override
  String get energy_saveNote => 'Uložit poznámku';

  @override
  String get energy_sleepDialogTitle => 'Jdeš spát?';

  @override
  String get energy_sleepDialogBody =>
      'Uložím čas usnutí a do rána ti nepřijde žádná připomínka.';

  @override
  String get energy_goodNight => 'Dobrou noc';

  @override
  String energy_timeChip(String time) {
    return 'Čas $time';
  }

  @override
  String get energy_errorFuture => 'Čas nemůže být v budoucnu';

  @override
  String get energy_errorSleepOrder => 'Usnutí musí být před probuzením';

  @override
  String get energy_errorMorningExists =>
      'Ranní záznam pro tento den už existuje';

  @override
  String get energy_errorWindow => 'Konec musí být po začátku';

  @override
  String get energy_entrySaved => 'Záznam uložen';

  @override
  String get energy_noteSaved => 'Poznámka uložena';

  @override
  String get energy_entryDeleted => 'Záznam smazán';

  @override
  String get energy_undo => 'Zpět';

  @override
  String get energy_deleteTitle => 'Smazat záznam?';

  @override
  String get energy_deleteBody => 'Záznam se smaže i s jeho štítky.';

  @override
  String get energy_deleteMorningBody => 'Smaže se i s ním spojený spánek.';

  @override
  String get energy_tagsRow => 'Štítky';

  @override
  String get energy_tagsRowEmpty => 'Štítky · nepovinné';

  @override
  String energy_tagsMore(int count) {
    return '+$count';
  }

  @override
  String get energy_tagPickerTitle => 'Štítky';

  @override
  String energy_tagPickerDone(int count) {
    return 'Hotovo · $count';
  }

  @override
  String get energy_groupFood => 'Jídlo a pití';

  @override
  String get energy_groupMovement => 'Pohyb';

  @override
  String get energy_groupBody => 'Tělo';

  @override
  String get energy_groupWork => 'Práce a lidi';

  @override
  String get energy_groupLeisure => 'Volno';

  @override
  String get energy_tagCoffee => 'Káva';

  @override
  String get energy_tagTea => 'Čaj';

  @override
  String get energy_tagEnergyDrink => 'Energetický nápoj';

  @override
  String get energy_tagMeal => 'Jídlo';

  @override
  String get energy_tagSnack => 'Svačina';

  @override
  String get energy_tagSweets => 'Sladké';

  @override
  String get energy_tagWater => 'Voda';

  @override
  String get energy_tagAlcohol => 'Alkohol';

  @override
  String get energy_tagFitness => 'Fitness';

  @override
  String get energy_tagSport => 'Sport';

  @override
  String get energy_tagDance => 'Tanec';

  @override
  String get energy_tagWalk => 'Procházka / venku';

  @override
  String get energy_tagNap => 'Šlofík';

  @override
  String get energy_tagPain => 'Bolest / nemoc';

  @override
  String get energy_tagRest => 'Odpočinek';

  @override
  String get energy_tagDeepWork => 'Soustředěná práce';

  @override
  String get energy_tagMeeting => 'Schůzka';

  @override
  String get energy_tagFriends => 'Setkání s přáteli';

  @override
  String get energy_tagStress => 'Stres';

  @override
  String get energy_tagTv => 'TV';

  @override
  String get energy_tagPcGames => 'Hry na PC';

  @override
  String get energy_tagPhone => 'Mobil / sociální sítě';

  @override
  String get energy_dayToday => 'Dnes';

  @override
  String get energy_prevDay => 'Předchozí den';

  @override
  String get energy_nextDay => 'Další den';

  @override
  String get energy_addEntry => 'Přidat záznam';

  @override
  String energy_summaryEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'záznamů',
      few: 'záznamy',
      one: 'záznam',
    );
    return '$_temp0';
  }

  @override
  String get energy_summaryAverage => 'Ø energie';

  @override
  String get energy_summaryMaxMin => 'max / min';

  @override
  String get energy_summaryMood => 'Ø nálada';

  @override
  String energy_sleepLine(String length, int quality, int wakeups) {
    return '$length spánku · kvalita $quality · $wakeups× vzhůru';
  }

  @override
  String energy_sleepLineUnknown(int quality, int wakeups) {
    return 'Spánek · kvalita $quality · $wakeups× vzhůru';
  }

  @override
  String get energy_legendEnergy => 'Energie';

  @override
  String get energy_legendMood => 'Nálada';

  @override
  String get energy_legendMeeting => 'Schůzka';

  @override
  String get energy_legendNote => 'Poznámka';

  @override
  String energy_fewEntriesHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count záznamů nemusí vystihnout celý den.',
      few: '$count záznamy nemusí vystihnout celý den.',
      one: '$count záznam nemusí vystihnout celý den.',
    );
    return '$_temp0';
  }

  @override
  String get energy_dayEmptyTitle => 'Tento den nemá záznamy';

  @override
  String get energy_dayEmptyBody =>
      'Přidej záznam zpětně, čas jde nastavit ručně.';

  @override
  String energy_chartPoint(String time, int energy, int mood) {
    return '$time, energie $energy %, nálada $mood';
  }

  @override
  String energy_chartNoteMarker(String time) {
    return '$time, poznámka';
  }

  @override
  String energy_chartMeeting(String from, String to) {
    return 'Schůzka $from–$to';
  }

  @override
  String energy_popoverValues(int energy, int mood) {
    return 'energie $energy %, nálada $mood';
  }

  @override
  String get energy_historyPrevMonth => 'Předchozí měsíc';

  @override
  String get energy_historyNextMonth => 'Další měsíc';

  @override
  String get energy_settingsReminders => 'Energie · připomínky';

  @override
  String get energy_settingsData => 'Energie · data';

  @override
  String get energy_settingsRemindersRow => 'Připomínky';

  @override
  String get energy_settingsWindow => 'Aktivní okno';

  @override
  String get energy_settingsWindowStart => 'Začátek okna';

  @override
  String get energy_settingsWindowEnd => 'Konec okna';

  @override
  String get energy_settingsInterval => 'Interval';

  @override
  String get energy_interval30 => '30 min';

  @override
  String get energy_interval45 => '45 min';

  @override
  String get energy_interval60 => '1 h';

  @override
  String get energy_interval90 => '1,5 h';

  @override
  String get energy_interval120 => '2 h';

  @override
  String get energy_settingsMeetings => 'Nerušit při schůzkách';

  @override
  String get energy_settingsMeetingsSub => 'události z Kalendáře s časem';

  @override
  String get energy_settingsSound => 'Zvuk připomínky';

  @override
  String get energy_soundName => 'Kapka';

  @override
  String get energy_settingsExport => 'Exportovat do CSV';

  @override
  String get energy_exportEmpty => 'Zatím nejsou žádné záznamy';

  @override
  String get energy_exportFailed => 'Export se nepodařil';

  @override
  String get energy_notificationTitle => 'Jak se teď cítíš?';

  @override
  String energy_notificationBody(int energy, String time) {
    return 'Naposledy $energy % ($time). Co se změnilo?';
  }

  @override
  String get energy_notificationMorningTitle => 'Dobré ráno';

  @override
  String get energy_notificationMorningBody =>
      'Jak ses vyspal? Přidej ranní záznam.';

  @override
  String get energy_actionUnchanged => 'Beze změny';

  @override
  String get energy_actionWrite => 'Zapsat';

  @override
  String energy_nightChange(String time) {
    return '$time · změnit';
  }

  @override
  String get energy_remindersMuted => 'Připomínky ztlumené';

  @override
  String get energy_remindersMutedSub => 'znovu po ranním záznamu';

  @override
  String energy_listCaption(int count) {
    return 'Záznamy · $count';
  }

  @override
  String energy_listCaptionNotes(int count, int notes) {
    String _temp0 = intl.Intl.pluralLogic(
      notes,
      locale: localeName,
      other: '$notes poznámek',
      few: '$notes poznámky',
      one: '$notes poznámka',
    );
    return 'Záznamy · $count + $_temp0';
  }

  @override
  String get energy_historyLegend =>
      'delší a sytější proužek = vyšší průměrná energie';

  @override
  String energy_historySummary(int count, int average, String mood) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count záznamů',
      few: '$count záznamy',
      one: '$count záznam',
    );
    return '$_temp0 · Ø energie $average % · Ø nálada $mood';
  }

  @override
  String get energy_historyNoEntries => 'bez záznamů';

  @override
  String get energy_sleepDialogTime => 'Usínám v';

  @override
  String get energy_settingsExportSub => 'všechny záznamy a poznámky';

  @override
  String get energy_settingsDataHint =>
      'Zálohu Energie obsahuje i běžný export DayLogu.';

  @override
  String energy_entryMorningLabel(String length) {
    return 'Ráno · spánek $length';
  }

  @override
  String get energy_entryMorningLabelShort => 'Ráno';

  @override
  String energy_focusShort(int focus) {
    return 'soustř. $focus %';
  }

  @override
  String get energy_noteLabel => 'Poznámka';

  @override
  String energy_moodShort(int mood) {
    return 'nálada $mood';
  }

  @override
  String get energy_sleepSemantic => 'Spánek';

  @override
  String get energy_timePickerHelp => 'Čas';

  @override
  String get energy_noValues => '—';
}
