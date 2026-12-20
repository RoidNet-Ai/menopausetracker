import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';
import '../../data/app_spec.dart';
import '../../spec.dart';

/// The four-week summary a person takes to their appointment.
///
/// The app already kept a diary; this turns it into the two or three things a
/// clinician actually asks for - how often, how bad, and is it getting better
/// or worse - without the person having to read 28 rows out loud. It is
/// arithmetic over their own entries and nothing else: no score is invented,
/// no symptom is weighted against another, and a day with no entry is not
/// counted as a good day.
class SymptomSummary {
  const SymptomSummary({
    required this.key,
    required this.labelEn,
    required this.labelAr,
    this.cardLabelEn = '',
    this.cardLabelAr = '',
    required this.daysLogged,
    required this.average,
    required this.worst,
    required this.recent,
    required this.previous,
    this.recentDays = 0,
    this.previousDays = 0,
  });

  final String key;
  final String labelEn;
  final String labelAr;

  /// The heading for a card of averages, when the day's label would promise
  /// the wrong thing. Empty means the day's label.
  final String cardLabelEn;
  final String cardLabelAr;

  /// How many days in the window carry a value for this symptom.
  final int daysLogged;

  /// Mean across those days, or null when there are none.
  final double? average;

  /// The worst single day in the window, or null when there are none.
  final double? worst;

  /// Mean over the newer half of the window, or null.
  final double? recent;

  /// Mean over the older half, or null.
  final double? previous;

  /// How many days each half of the window carries. A mean over ten days and a
  /// mean over two are not a comparison, and "improving" from that pair is a
  /// claim the data does not support.
  final int recentDays;
  final int previousDays;

  /// Under this many days on either side, the app says it cannot compare.
  static const int enoughDays = 3;

  String label(String lang) => lang == 'ar' ? labelAr : labelEn;

  String cardLabel(String lang) {
    final text = lang == 'ar' ? cardLabelAr : cardLabelEn;
    return text.isEmpty ? label(lang) : text;
  }


  /// Which way the symptom moved, when there is enough on both sides to say.
  /// Null means "not enough logged", which the screen states rather than
  /// drawing a flat line and implying steady.
  SymptomTrend? get trend {
    if (recent == null || previous == null) return null;
    if (recentDays < enoughDays || previousDays < enoughDays) return null;
    final change = recent! - previous!;
    if (change.abs() < 0.5) return SymptomTrend.steady;
    return change > 0 ? SymptomTrend.worse : SymptomTrend.better;
  }
}

enum SymptomTrend { better, steady, worse }

/// Every numeric symptom the diary holds, summarised over [days].
List<SymptomSummary> summariseSymptoms(
  List<LogEntry> entries, {
  required DateTime now,
  int days = 28,
}) {
  final today = DateTime(now.year, now.month, now.day);
  final start = today.subtract(Duration(days: days - 1));
  final middle = today.subtract(Duration(days: days ~/ 2));

  final out = <SymptomSummary>[];
  for (final field in spec.logFields) {
    if (field.kind == FieldKind.text || field.kind == FieldKind.choice) continue;
    final byDay = <String, double>{};
    for (final entry in entries) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      if (day.isBefore(start) || day.isAfter(today)) continue;
      final value = (entry.values[field.key] as num?)?.toDouble();
      if (value == null) continue;
      final key = day.toIso8601String();
      // The last entry of a day wins: a later score is the corrected one.
      byDay[key] = value;
    }
    if (byDay.isEmpty) {
      out.add(SymptomSummary(
        key: field.key,
        labelEn: field.labelEn,
        cardLabelEn: field.cardLabelEn,
        cardLabelAr: field.cardLabelAr,
        labelAr: field.labelAr,
        daysLogged: 0,
        average: null,
        worst: null,
        recent: null,
        previous: null,
      ));
      continue;
    }
    final values = byDay.values.toList();
    final recentValues = <double>[];
    final previousValues = <double>[];
    byDay.forEach((key, value) {
      final day = DateTime.parse(key);
      if (day.isAfter(middle)) {
        recentValues.add(value);
      } else {
        previousValues.add(value);
      }
    });
    out.add(SymptomSummary(
      key: field.key,
      labelEn: field.labelEn,
      labelAr: field.labelAr,
      cardLabelEn: field.cardLabelEn,
      cardLabelAr: field.cardLabelAr,
      daysLogged: byDay.length,
      average: _mean(values),
      worst: values.reduce((a, b) => a > b ? a : b),
      recent: _mean(recentValues),
      previous: _mean(previousValues),
      recentDays: recentValues.length,
      previousDays: previousValues.length,
    ));
  }
  return out;
}

double? _mean(List<double> values) {
  if (values.isEmpty) return null;
  final sum = values.fold<double>(0, (a, b) => a + b);
  return sum / values.length;
}

String _oneDecimal(double value) => lat(value.toStringAsFixed(1));

/// The text that goes into the clipboard, or into the email the person writes
/// themselves. Numbers first, then the questions the guideline says are worth
/// asking, so the appointment starts where it should.
List<String> visitSummaryLines({
  required List<SymptomSummary> summary,
  required List<LogEntry> entries,
  required String lang,
  required DateTime now,
  int days = 28,
}) {
  final ar = lang == 'ar';
  final lines = <String>[];
  lines.add('${spec.name(lang)} - ${spec.reportTitle(lang)}');
  lines.add(ar
      ? 'آخر $days يوماً حتى ${readableDate(now, lang)}'
      : 'The last $days days, to ${readableDate(now, lang)}');
  final logged = entries.where((entry) {
    final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
    return !day.isBefore(DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: days - 1)));
  }).length;
  lines.add(ar ? 'أيام سُجّلت: ${lat(logged)}' : 'Days logged: ${lat(logged)}');
  lines.add('');

  for (final item in summary) {
    if (item.daysLogged == 0) continue;
    final trend = switch (item.trend) {
      SymptomTrend.better => ar ? 'يتحسن' : 'improving',
      SymptomTrend.worse => ar ? 'يسوء' : 'worsening',
      SymptomTrend.steady => ar ? 'مستقر' : 'steady',
      null => ar ? 'لا يكفي للمقارنة' : 'not enough to compare',
    };
    // The copied summary is the same four-week average the card shows, so it
    // takes the same heading: the day's label says "today" over 28 days.
    final heading = item.cardLabel(lang);
    lines.add(ar
        ? '$heading: متوسط ${_oneDecimal(item.average!)} · أسوأ يوم ${_oneDecimal(item.worst!)} · ${lat(item.daysLogged)} يوماً (${lat(item.previousDays)} + ${lat(item.recentDays)}) · $trend'
        : '$heading: average ${_oneDecimal(item.average!)} · worst day ${_oneDecimal(item.worst!)} · ${lat(item.daysLogged)} days (${lat(item.previousDays)} + ${lat(item.recentDays)}) · $trend');
  }
  if (lines.last == '') {
    lines.add(ar ? 'لا توجد أرقام مسجلة بعد.' : 'No numbers logged yet.');
  }
  lines.add('');
  lines.add(ar ? 'أسئلة لهذا الموعد:' : 'Questions for this appointment:');
  for (final question in visitQuestions(lang)) {
    lines.add('- $question');
  }
  return lines;
}

/// The questions the guideline says the conversation should cover. Each one is
/// a question for the clinician, never advice from the app.
List<String> visitQuestions(String lang) {
  final ar = lang == 'ar';
  return [
    if (ar)
      'هل هذه الأعراض من سن اليأس، أم يمكن أن يكون لها سبب آخر يحتاج فحصاً؟'
    else
      'Are these symptoms menopause, or could something else be causing them?',
    if (ar)
      'ما الخيارات المتاحة لي، وما فائدتها ومخاطرها بالنسبة لحالتي؟'
    else
      'What are my options, and what are the benefits and risks for me?',
    if (ar)
      'هل نحتاج مراجعة أدويتي أو وسيلة منع الحمل أو العلاج الهرموني؟'
    else
      'Do we need to review my medicines, contraception or hormone therapy?',
    if (ar)
      'ما الذي يجب أن أراقبه في الأشهر القادمة، ومتى أعود؟'
    else
      'What should I track over the next few months, and when should I come back?',
  ];
}
