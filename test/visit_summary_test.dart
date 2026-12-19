import 'package:flutter_test/flutter_test.dart';
import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/features/report/visit_summary.dart';

LogEntry entry(DateTime when, Map<String, Object?> values) =>
    LogEntry(date: when, values: values);

void main() {
  final now = DateTime(2026, 12, 19);

  test('a day with no entry is not counted as a good day', () {
    final entries = [
      entry(DateTime(2026, 12, 18), {'flushes': 6}),
      entry(DateTime(2026, 12, 16), {'flushes': 4}),
    ];
    final summary = summariseSymptoms(entries, now: now);
    final flushes = summary.firstWhere((item) => item.key == 'flushes');
    expect(flushes.daysLogged, 2);
    expect(flushes.average, 5);
    expect(flushes.worst, 6);
  });

  test('entries older than the window are left out', () {
    final entries = [
      entry(DateTime(2026, 12, 18), {'flushes': 6}),
      entry(DateTime(2026, 10, 1), {'flushes': 40}),
    ];
    final summary = summariseSymptoms(entries, now: now);
    final flushes = summary.firstWhere((item) => item.key == 'flushes');
    expect(flushes.daysLogged, 1);
    expect(flushes.worst, 6);
  });

  test('the trend compares the newer half with the older half', () {
    final entries = [
      for (var i = 0; i < 7; i++)
        entry(DateTime(2026, 12, 18 - i), {'mood': 3}),
      for (var i = 0; i < 7; i++)
        entry(DateTime(2026, 12, 4 - i), {'mood': 8}),
    ];
    final summary = summariseSymptoms(entries, now: now);
    final mood = summary.firstWhere((item) => item.key == 'mood');
    expect(mood.trend, SymptomTrend.better);
  });

  test('a symptom logged only in one half has no trend, and says so', () {
    final entries = [entry(DateTime(2026, 12, 18), {'sleep': 4})];
    final summary = summariseSymptoms(entries, now: now);
    final sleep = summary.firstWhere((item) => item.key == 'sleep');
    expect(sleep.trend, isNull);
    final lines = visitSummaryLines(
      summary: summary,
      entries: entries,
      lang: 'en',
      now: now,
    );
    expect(lines.join('\n'), contains('not enough to compare'));
  });

  test('the summary text carries the numbers the person logged', () {
    final entries = [
      entry(DateTime(2026, 12, 18), {'flushes': 7}),
      entry(DateTime(2026, 12, 17), {'flushes': 5}),
      entry(DateTime(2026, 12, 16), {'flushes': 6}),
    ];
    final summary = summariseSymptoms(entries, now: now);
    final text = visitSummaryLines(
      summary: summary,
      entries: entries,
      lang: 'en',
      now: now,
    ).join('\n');
    expect(text, contains('average 6.0'));
    expect(text, contains('worst day 7.0'));
    expect(text, contains('3 days'));
    expect(text, contains('Questions for this appointment'));
  });

  test('the Arabic summary is Arabic and still carries the figures', () {
    final entries = [
      entry(DateTime(2026, 12, 18), {'flushes': 7}),
      entry(DateTime(2026, 12, 17), {'flushes': 5}),
    ];
    final summary = summariseSymptoms(entries, now: now);
    final text = visitSummaryLines(
      summary: summary,
      entries: entries,
      lang: 'ar',
      now: now,
    ).join('\n');
    expect(text, contains('6.0'));
    expect(text, contains('أسئلة لهذا الموعد'));
    expect(text, isNot(contains('Questions for this appointment')));
  });

  test('the questions are questions, never instructions', () {
    for (final lang in ['en', 'ar']) {
      final questions = visitQuestions(lang);
      expect(questions, hasLength(4));
      for (final question in questions) {
        expect(question.endsWith('?') || question.endsWith('؟'), isTrue,
            reason: question);
      }
    }
  });
}
