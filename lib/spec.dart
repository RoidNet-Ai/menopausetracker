import 'package:material_ui/material_ui.dart';

enum FieldKind { scale, number, text, choice }

class Source {
  const Source(this.label, this.url, {this.labelAr = ''});
  final String label;
  final String url;

  /// The body's name in Arabic, when it has one people recognise. Empty means
  /// the Arabic screens name the body from its domain instead of printing an
  /// English sentence in the middle of an Arabic page.
  final String labelAr;
}

class Item {
  const Item({
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    this.source,
  });
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final Source? source;

  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
  String body(String lang) => lang == 'ar' ? bodyAr : bodyEn;
}

class Section {
  const Section({
    required this.id,
    required this.titleEn,
    required this.titleAr,
    required this.items,
    this.subtitleEn = '',
    this.subtitleAr = '',
  });
  final String id;
  final String titleEn;
  final String titleAr;
  final String subtitleEn;
  final String subtitleAr;
  final List<Item> items;

  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
  String subtitle(String lang) => lang == 'ar' ? subtitleAr : subtitleEn;
}

class PlanStep {
  const PlanStep(this.titleEn, this.titleAr);
  final String titleEn;
  final String titleAr;
  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
}

class Week {
  const Week({
    required this.titleEn,
    required this.titleAr,
    required this.steps,
  });
  final String titleEn;
  final String titleAr;
  final List<PlanStep> steps;
  String title(String lang) => lang == 'ar' ? titleAr : titleEn;
}

class Choice {
  const Choice(this.value, this.labelEn, this.labelAr);
  final String value;
  final String labelEn;
  final String labelAr;

  String label(String lang) => lang == 'ar' ? labelAr : labelEn;
}

class LogField {
  const LogField({
    required this.key,
    required this.labelEn,
    required this.labelAr,
    this.kind = FieldKind.scale,
    this.choices = const [],
    this.min = 1,
    this.max = 10,
    this.cardLabelEn = '',
    this.cardLabelAr = '',
  });
  final String key;
  final String labelEn;
  final String labelAr;

  /// The label for a card of averages over weeks, when the day's own label
  /// would promise the wrong thing: "Hot flushes today" over a four-week
  /// average is untrue. Empty means the day's label is used as it is.
  final String cardLabelEn;
  final String cardLabelAr;

  String cardLabel(String lang) {
    final text = lang == 'ar' ? cardLabelAr : cardLabelEn;
    return text.isEmpty ? (lang == 'ar' ? labelAr : labelEn) : text;
  }

  final FieldKind kind;
  final List<Choice> choices;
  final int min;
  final int max;

  String label(String lang) => lang == 'ar' ? labelAr : labelEn;
}

class FoodEntry {
  const FoodEntry({
    required this.nameEn,
    required this.nameAr,
    required this.group,
    required this.noteEn,
    required this.noteAr,
    this.portionEn = '',
    this.portionAr = '',
    this.sourceName = '',
    this.sourceUrl = '',
  });

  final String nameEn;
  final String nameAr;

  /// One of the FODMAP group ids the reintroduction board uses, or 'free'.
  final String group;
  final String noteEn;
  final String noteAr;

  /// The amount a published source gives for this food, empty when that source
  /// gives none. Never a number this app made up.
  final String portionEn;
  final String portionAr;

  /// The source the portion comes from: named, with the page it was read from.
  final String sourceName;
  final String sourceUrl;

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
  String note(String lang) => lang == 'ar' ? noteAr : noteEn;
  String portion(String lang) => lang == 'ar' ? portionAr : portionEn;
  bool get hasPortion => portionEn.isNotEmpty || portionAr.isNotEmpty;
}

class AppSpec {
  const AppSpec({
    required this.id,
    required this.packageId,
    required this.nameEn,
    required this.nameAr,
    required this.taglineEn,
    required this.taglineAr,
    required this.seedColor,
    required this.introEn,
    required this.introAr,
    required this.sections,
    required this.sources,
    required this.disclaimerEn,
    required this.disclaimerAr,
    this.weeks = const [],
    this.logFields = const [],
    this.redFlags = const [],
    this.reportTitleEn = 'Summary',
    this.hasSignature = false,
    this.strings = const {},
    this.signatureTitleEn = '',
    this.signatureTitleAr = '',
    this.reportTitleAr = 'الملخص',
    this.foods = const [],
    this.foodTitleEn = '',
    this.foodTitleAr = '',
    this.hasSound = false,
    this.hasMedicines = false,
    this.hasPatterns = false,
    this.hasTrends = false,
    this.trendCountKey = '',
    this.trendTagKey = '',
    this.trendSideKeys = const [],
    this.trendTitleEn = '',
    this.trendTitleAr = '',
    this.proHeadlineEn = '',
    this.proHeadlineAr = '',
    this.proBenefitsEn = const [],
    this.proBenefitsAr = const [],
    this.sheetIntroEn = '',
    this.sheetIntroAr = '',
    this.feminine = false,
  });

  final String id;
  final String packageId;
  final String nameEn;
  final String nameAr;
  final String taglineEn;
  final String taglineAr;
  final Color seedColor;
  final String introEn;
  final String introAr;
  final List<Section> sections;
  final List<Week> weeks;
  final List<LogField> logFields;
  final List<Item> redFlags;
  final List<Source> sources;
  final String disclaimerEn;
  final String disclaimerAr;
  final bool hasSignature;

  /// Chrome this app adds to the shared table, key -> [en, ar]. Ported from the
  /// engine's kit for the feminine twins, which no longer live in the table
  /// every app carries.
  final Map<String, List<String>> strings;
  final String signatureTitleEn;
  final String signatureTitleAr;
  final String reportTitleEn;
  final String reportTitleAr;
  final List<FoodEntry> foods;
  final String foodTitleEn;
  final String foodTitleAr;
  final bool hasSound;
  final bool hasMedicines;

  /// True for the apps whose log carries a scored symptom and a food, and so
  /// can rank the foods logged on the worse days.
  final bool hasPatterns;

  /// True for the apps whose log carries a counted symptom and a note, and so
  /// can draw a fortnight trend of the count and rank the notes written on the
  /// worse days.
  final bool hasTrends;
  final String trendCountKey;
  final String trendTagKey;
  final List<String> trendSideKeys;
  final String trendTitleEn;
  final String trendTitleAr;

  /// What Pro is for this app, in this app's own terms, and the one line the
  /// appointment sheet opens with. Both come from the spec, so the paywall and
  /// the sheet say something true about this app rather than a shared slogan.
  final String proHeadlineEn;
  final String proHeadlineAr;
  final List<String> proBenefitsEn;
  final List<String> proBenefitsAr;
  final String sheetIntroEn;
  final String sheetIntroAr;

  /// The app addresses a woman: postpartum recovery and the menopause tracker.
  /// Every Arabic imperative in the shared chrome follows it.
  final bool feminine;

  String foodTitle(String lang) => lang == 'ar' ? foodTitleAr : foodTitleEn;

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
  String tagline(String lang) => lang == 'ar' ? taglineAr : taglineEn;
  String intro(String lang) => lang == 'ar' ? introAr : introEn;
  String disclaimer(String lang) => lang == 'ar' ? disclaimerAr : disclaimerEn;
  String reportTitle(String lang) => lang == 'ar' ? reportTitleAr : reportTitleEn;
  String proHeadline(String lang) => lang == 'ar' ? proHeadlineAr : proHeadlineEn;
  List<String> proBenefits(String lang) =>
      lang == 'ar' ? proBenefitsAr : proBenefitsEn;
  String sheetIntro(String lang) => lang == 'ar' ? sheetIntroAr : sheetIntroEn;

  int get stepCount => weeks.fold(0, (sum, week) => sum + week.steps.length);
  int get itemCount => sections.fold(0, (sum, section) => sum + section.items.length);
}
