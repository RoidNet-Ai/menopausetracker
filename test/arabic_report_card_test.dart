import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/features/report/report_page.dart';
import 'package:menopausetracker/features/report/visit_summary.dart';

/// The report card's heading is its own string in the data, and both languages
/// have to reach it.
///
/// The English card said "Hot flushes per day" while the Arabic one still said
/// "الهبات اليوم" ("hot flushes today") over a four-week average, because only
/// the English string existed and the accessor fell back to the day's label.
/// A test that asserts the English heading alone cannot see that fallback: it
/// passes while the other language is still wrong. So both are asserted here,
/// on the rendered screen and in the text the person copies.
void main() {
  LogEntry entry(DateTime when, Map<String, Object?> values) =>
      LogEntry(date: when, values: values);

  Future<AppState> seeded(String locale) async {
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': locale,
      'flags': '{}',
      'steps': <String>[],
    });
    final state = AppState();
    await state.load();
    final now = DateTime.now();
    await state.addEntry(entry(now, {'flushes': 6}));
    await state.addEntry(
        entry(now.subtract(const Duration(days: 1)), {'flushes': 4}));
    return state;
  }

  Future<List<String>> screenText(WidgetTester tester, AppState state) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      locale: Locale(state.lang),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('ar')],
      home: ReportPage(state: state),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    return tester
        .widgetList<Text>(find.byType(Text))
        .map((text) => text.data ?? '')
        .toList();
  }

  testWidgets('the Arabic report card is headed with the Arabic card label',
      (tester) async {
    final state = await seeded('ar');
    expect(state.lang, 'ar');
    final field = spec.logFields.firstWhere((f) => f.key == 'flushes');
    expect(field.cardLabel('ar'), 'الهبات في اليوم');

    final texts = await screenText(tester, state);
    expect(texts, contains('الهبات في اليوم'),
        reason: 'the Arabic card must use the card heading, not the day label');
    expect(texts, isNot(contains('الهبات اليوم')),
        reason: 'the day label promises "today" over a four-week average');
  });

  testWidgets('the English report card is headed with the English card label',
      (tester) async {
    final state = await seeded('en');
    final texts = await screenText(tester, state);
    expect(texts, contains('Hot flushes per day'));
    expect(texts, isNot(contains('Hot flushes today')));
  });

  test('the copied summary uses the card heading in both languages', () {
    final now = DateTime(2026, 12, 19);
    final entries = [
      entry(DateTime(2026, 12, 18), {'flushes': 6}),
      entry(DateTime(2026, 12, 17), {'flushes': 4}),
    ];
    final summary = summariseSymptoms(entries, now: now);
    final field = spec.logFields.firstWhere((f) => f.key == 'flushes');
    for (final lang in ['en', 'ar']) {
      final text = visitSummaryLines(
        summary: summary,
        entries: entries,
        lang: lang,
        now: now,
      ).join('\n');
      expect(text, contains(field.cardLabel(lang)),
          reason: 'the copied $lang summary lost the card heading');
      expect(text, isNot(contains(field.label(lang))),
          reason: 'the copied $lang summary kept the day label');
    }
  });
}
