import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:menopausetracker/core/l10n/digits.dart';
import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/core/theme/app_theme.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/features/home/home_page.dart';
import 'package:menopausetracker/features/log/log_page.dart';
import 'package:menopausetracker/features/program/program_page.dart';
import 'package:menopausetracker/features/report/report_page.dart';
import 'package:menopausetracker/features/trends/trends.dart';

Widget _host(Widget page, String lang) => MaterialApp(
      theme: buildTheme(spec),
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: Directionality(
          textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: page,
        ),
      ),
    );

Future<AppState> _state(String lang) async {
  final now = DateTime.now();
  String at(int back) => DateTime(now.year, now.month, now.day - back, 9)
      .toIso8601String();
  SharedPreferences.setMockInitialValues({
    'onboarded': true,
    'locale': lang,
    'flags': '{}',
    'steps': <String>[],
    'entries':
        '[{"date":"${at(1)}","values":{"flushes":6,"note":""},"note":"wine, late meal"},'
            '{"date":"${at(2)}","values":{"flushes":2,"note":""},"note":"wine"},'
            '{"date":"${at(3)}","values":{"flushes":1,"note":"stress"},"note":""}]',
  });
  final state = AppState();
  await state.load();
  return state;
}

void main() {
  test('the ranking reads the notes box as well as the trigger field', () async {
    final state = await _state('en');
    final trends = lastTrends(
      state.entries,
      now: DateTime.now(),
      days: 14,
      countKey: spec.trendCountKey,
      sideKeys: spec.trendSideKeys,
      tagKey: spec.trendTagKey,
    );
    final tags = trends.expand((day) => day.tags).toSet();
    // "wine" was written in the notes box, "stress" in the trigger field, and
    // the comma in "wine, late meal" is two triggers, not one.
    expect(tags, contains('wine'));
    expect(tags, contains('late meal'));
    expect(tags, contains('stress'));
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('no screen prints the week twice ($lang)', (tester) async {
      final state = await _state(lang);
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final page in <Widget>[
        HomePage(state: state),
        ProgramPage(state: state),
      ]) {
        await tester.pumpWidget(_host(page, lang));
        await tester.pumpAndSettle();
        for (final text
            in tester.widgetList<Text>(find.byType(Text)).map((w) => w.data ?? '')) {
          final count = RegExp(lang == 'ar' ? 'الأسبوع' : r'\bWeek\b')
              .allMatches(text)
              .length;
          expect(count, lessThan(2), reason: 'the week is printed twice: $text');
        }
        await tester.pumpWidget(const SizedBox.shrink());
      }
    });
  }

  testWidgets('the log writes dates out with clear Edit/Delete text',
      (tester) async {
    final state = await _state('en');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(LogPage(state: state), 'en'));
    await tester.pumpAndSettle();

    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final expected = readableDate(yesterday, 'en');
    await tester.scrollUntilVisible(find.text(expected), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    expect(find.text(expected), findsOneWidget);

    final iso = RegExp(r'\d{4}-\d{2}-\d{2}');
    expect(
      tester
          .widgetList<Text>(find.byType(Text))
          .map((w) => w.data ?? '')
          .where(iso.hasMatch),
      isEmpty,
    );
    // Owner rule: Edit/Delete are clear text buttons, never icon-only
    // or hidden behind a menu.
    expect(find.text('Edit'), findsWidgets);
    await tester.scrollUntilVisible(find.text('Delete').first, 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Delete').first);
    await tester.pumpAndSettle();
    // Confirmation dialog names the day; confirm with its Delete button.
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(state.entries, hasLength(2));
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(state.entries, hasLength(3));
  });

  testWidgets('the report card heading does not promise today', (tester) async {
    final state = await _state('en');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(ReportPage(state: state), 'en'));
    await tester.pumpAndSettle();

    // The numbers under it are a four-week average, a four-week worst day and
    // a count of days logged. "Hot flushes today" was the one untrue word.
    expect(find.text('Hot flushes today'), findsNothing);
    expect(find.text('Hot flushes per day'), findsWidgets);
  });

  testWidgets('the app bar shows the whole name, not an ellipsis', (tester) async {
    final state = await _state('en');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_host(HomePage(state: state), 'en'));
    await tester.pumpAndSettle();

    final name = find.text(spec.name('en'));
    expect(name, findsOneWidget);
    // A truncated title is an ellipsis: the Text is laid out wider than the
    // space it has and the app bar cuts it. The name is scaled to fit instead,
    // so the box that holds it is inside the app bar's width.
    final title = tester.widget<Text>(name);
    expect(title.overflow, isNot(TextOverflow.ellipsis));
    expect(title.maxLines, 2);
  });
}
