import 'package:flutter_test/flutter_test.dart';
import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/data/app_spec.dart';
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
