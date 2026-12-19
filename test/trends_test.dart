import 'package:flutter_test/flutter_test.dart';
import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/core/l10n/arabic_counts.dart';
import 'package:menopausetracker/features/trends/trends.dart';

List<DayTrend> trendsOf(List<LogEntry> entries, DateTime now) => lastTrends(
      entries,
      now: now,
      countKey: spec.trendCountKey,
      tagKey: spec.trendTagKey,
      sideKeys: spec.trendSideKeys,
    );

void main() {
  test('a day averages its counted symptom across the entries', () {
    final now = DateTime(2026, 5, 10, 20);
    final days = trendsOf([
      LogEntry(date: DateTime(2026, 5, 10, 9), values: {spec.trendCountKey: 4}),
      LogEntry(date: DateTime(2026, 5, 10, 19), values: {spec.trendCountKey: 8}),
    ], now);
    expect(days.length, 1);
    expect(days.single.count, 6);
  });

  test('a day with no count is null, not zero', () {
    final now = DateTime(2026, 5, 10, 20);
    final days = trendsOf([
      LogEntry(date: DateTime(2026, 5, 10, 9), values: {spec.trendTagKey: 'x'}),
    ], now);
    expect(days.single.count, isNull);
  });

  test('days outside the window are left out', () {
    final now = DateTime(2026, 5, 20, 12);
    final days = trendsOf([
      LogEntry(date: DateTime(2026, 5, 20, 9), values: {spec.trendCountKey: 2}),
      LogEntry(date: DateTime(2026, 4, 1, 9), values: {spec.trendCountKey: 9}),
    ], now);
    expect(days.length, 1);
    expect(days.single.count, 2);
  });

  test('a note written on worse days ranks above one written on better days', () {
    final now = DateTime(2026, 5, 10, 20);
    final days = trendsOf([
      LogEntry(date: DateTime(2026, 5, 10, 9),
          values: {spec.trendCountKey: 9, spec.trendTagKey: 'hot night'}),
      LogEntry(date: DateTime(2026, 5, 9, 9),
          values: {spec.trendCountKey: 8, spec.trendTagKey: 'hot night'}),
      LogEntry(date: DateTime(2026, 5, 8, 9),
          values: {spec.trendCountKey: 1, spec.trendTagKey: 'a walk'}),
      LogEntry(date: DateTime(2026, 5, 7, 9),
          values: {spec.trendCountKey: 2, spec.trendTagKey: 'a walk'}),
    ], now);
    final stats = tagStats(days);
    expect(stats.first.tag, 'hot night');
    expect(stats.first.days, 2);
    expect(stats.first.meanWith, 8.5);
    expect(stats.first.meanWithout, 1.5);
    expect(stats.last.tag, 'a walk');
  });

  test('the same note in another case is one note', () {
    final now = DateTime(2026, 5, 10, 20);
    final days = trendsOf([
      LogEntry(date: DateTime(2026, 5, 10, 9),
          values: {spec.trendCountKey: 6, spec.trendTagKey: 'Coffee'}),
      LogEntry(date: DateTime(2026, 5, 9, 9),
          values: {spec.trendCountKey: 4, spec.trendTagKey: ' coffee '}),
    ], now);
    final stats = tagStats(days);
    expect(stats.length, 1);
    expect(stats.single.days, 2);
  });

  test('a bar sits on its own date, so the bar order equals the row order', () {
    final now = DateTime(2026, 5, 20, 20);
    // Nine days, 1 to 9, oldest first: 12 May is 1 and 20 May is 9. If the
    // chart ever draws its bars in a different order from the rows, this
    // fails, because a chart that misassigns days is worse than no chart.
    final entries = [
      for (var i = 0; i < 9; i++)
        LogEntry(
          date: DateTime(2026, 5, 12 + i, 9),
          values: {spec.trendCountKey: i + 1},
        ),
    ];
    final days = trendsOf(entries, now);
    final series = seriesFor(days, now: now);
    expect(series.length, 14);
    expect(series.take(5).every((day) => day == null), isTrue);
    expect(series.skip(5).map((day) => day!.count).toList(),
        [1, 2, 3, 4, 5, 6, 7, 8, 9]);
    expect(days.map((day) => day.count).toList(), [9, 8, 7, 6, 5, 4, 3, 2, 1]);
  });

  test('a day with no entry keeps its place in the window', () {
    final now = DateTime(2026, 5, 20, 20);
    final days = trendsOf([
      LogEntry(date: DateTime(2026, 5, 20, 9), values: {spec.trendCountKey: 4}),
      LogEntry(date: DateTime(2026, 5, 18, 9), values: {spec.trendCountKey: 7}),
    ], now);
    final series = seriesFor(days, now: now);
    expect(series[13]!.count, 4);
    expect(series[12], isNull);
    expect(series[11]!.count, 7);
  });

  test('an Arabic count of days takes the dual and the spelled numbers', () {
    expect(arabicDayCount(1), 'يوم واحد');
    expect(arabicDayCount(2), 'يومين');
    expect(arabicDayCount(3), 'ثلاثة أيام');
    expect(arabicDayCount(10), 'عشرة أيام');
    expect(arabicDayCount(2).contains('2'), isFalse);
    expect(arabicDayCount(11).contains('11'), isTrue);
  });

  test('a note on a day with no count does not score as a zero', () {
    final now = DateTime(2026, 5, 10, 20);
    final days = trendsOf([
      LogEntry(date: DateTime(2026, 5, 10, 9),
          values: {spec.trendCountKey: 8, spec.trendTagKey: 'hot night'}),
      LogEntry(date: DateTime(2026, 5, 9, 9),
          values: {spec.trendTagKey: 'hot night'}),
    ], now);
    final stats = tagStats(days);
    expect(stats.single.days, 1);
    expect(stats.single.meanWith, 8);
  });
}
