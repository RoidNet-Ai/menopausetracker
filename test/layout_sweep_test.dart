import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/core/theme/app_theme.dart';
import 'package:menopausetracker/core/widgets/color_blocks.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/features/about/about_page.dart';
import 'package:menopausetracker/features/clinic/clinic_sheet_page.dart';
import 'package:menopausetracker/features/guide/guide_page.dart';
import 'package:menopausetracker/features/home/home_page.dart';
import 'package:menopausetracker/features/log/log_page.dart';
import 'package:menopausetracker/features/foods/foods_page.dart';
import 'package:menopausetracker/features/trends/trends_page.dart';
import 'package:menopausetracker/features/program/program_page.dart';
import 'package:menopausetracker/features/report/report_page.dart';
import 'package:menopausetracker/features/settings/settings_page.dart';

Widget _host(Widget page, String lang, double scale, Size size) {
  return MaterialApp(
    theme: buildTheme(spec),
    home: MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
      child: Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: page,
      ),
    ),
  );
}

Future<void> _sweep(WidgetTester tester, String lang) async {
  SharedPreferences.setMockInitialValues({
    'onboarded': true,
    'locale': lang,
    'flags': '{}',
  });
  final state = AppState();
  await state.load();

  final pages = <String, Widget Function()>{
    'home': () => HomePage(state: state),
    'guide': () => GuidePage(state: state),
    'section': () => SectionPage(section: spec.sections.first, state: state),
    'log': () => LogPage(state: state),
    'report': () => ReportPage(state: state),
    'about': () => AboutPage(state: state),
    'settings': () => SettingsPage(state: state),
    'programme': () => ProgramPage(state: state),
    'clinic': () => ClinicSheetPage(state: state),
    'foods': () => FoodsPage(state: state),
    'trends': () => TrendsPage(state: state),
  };

  final failures = <String>[];
  for (final width in [320.0, 360.0]) {
    for (final scale in [1.0, 1.3]) {
      final size = Size(width, 720);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      for (final entry in pages.entries) {
        await tester.pumpWidget(_host(entry.value(), lang, scale, size));
        await tester.pump(const Duration(milliseconds: 300));
        Object? error;
        while ((error = tester.takeException()) != null) {
          final text = '$error'.split('\n').first;
          failures.add('${entry.key} @${width.toInt()} x$scale $lang: $text');
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    }
  }
  for (final failure in failures) {
    // ignore: avoid_print
    print('LAYOUT $failure');
  }
  expect(failures, isEmpty, reason: failures.join('\n'));
}

void main() {
  testWidgets('every screen lays out in English on a narrow phone',
      (tester) async {
    await _sweep(tester, 'en');
  });

  testWidgets('every screen lays out in Arabic on a narrow phone',
      (tester) async {
    await _sweep(tester, 'ar');
  });

  // The owner rule this checks: no English inside an Arabic page. The check
  // runs over every string the screens actually render, so a source title, a
  // badge or a button label that never got an Arabic form fails here instead
  // of reaching a phone.
  testWidgets('no English prose on the Arabic screens', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': 'ar',
      'flags': '{}',
    });
    final state = AppState();
    await state.load();

    final pages = <String, Widget>{
      'home': HomePage(state: state),
      'guide': GuidePage(state: state),
      'section': SectionPage(section: spec.sections.first, state: state),
      'log': LogPage(state: state),
      'report': ReportPage(state: state),
      'about': AboutPage(state: state),
      'settings': SettingsPage(state: state),
      'programme': ProgramPage(state: state),
      'clinic': ClinicSheetPage(state: state),
      'foods': FoodsPage(state: state),
    'trends': TrendsPage(state: state),
    };

    // Words that are addresses rather than prose: a domain, a package id, and
    // the abbreviations the content itself uses.
    // Only acronyms with no Arabic name. Every body this app cites has one
    // (هيئة الصحة البريطانية, المعهد الوطني للصحة والرعاية, جامعة موناش), so
    // those are not allowed here: the Arabic screens use the Arabic name.
    final allowed = <String>{'GOS', 'FODMAP', 'RoidNet'};
    final latin = RegExp(r'[A-Za-z]{4,}');
    final failures = <String>[];

    for (final entry in pages.entries) {
      await tester.pumpWidget(_host(entry.value, 'ar', 1.0, const Size(390, 844)));
      await tester.pump(const Duration(milliseconds: 300));
      for (final element in find.byType(Text).evaluate()) {
        final widget = element.widget as Text;
        var text = widget.data ?? '';
        if (text.isEmpty) {
          final span = widget.textSpan;
          text = span?.toPlainText() ?? '';
        }
        if (text.isEmpty) continue;
        text = text
            .replaceAll(RegExp(r'https?://\S+'), ' ')
            .replaceAll(RegExp(r'\b[a-z0-9-]+(\.[a-z0-9-]+)+\b'), ' ')
            .replaceAll(RegExp(r'com\.roidnet\.\S+'), ' ');
        for (final match in latin.allMatches(text)) {
          final word = match.group(0)!;
          if (allowed.contains(word)) continue;
          failures.add('${entry.key}: "$word" in "$text"');
        }
      }
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
    for (final failure in failures) {
      // ignore: avoid_print
      print('ARABIC $failure');
    }
    expect(failures, isEmpty, reason: failures.join('\n'));
  });

  // Muhammad 2026-12-29: half-width home cards squeezed Arabic into a
  // word-per-line column because the icon circle sat beside the text.
  // A narrow ColorBlock must give the title/body the full card width.
  testWidgets('narrow color block text is full width, not squeezed',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: SizedBox(
              width: 170,
              child: ColorBlock(
                margin: EdgeInsets.zero,
                stacked: true,
                title: 'يوم واحد مسجل',
                body: 'بياناتك على جهازك فقط.',
                color: Color(0xFF0E7C7B),
                icon: Icons.lock_outline,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(tester.takeException(), isNull);
    final titleSize = tester.getSize(find.text('يوم واحد مسجل'));
    final bodySize = tester.getSize(find.text('بياناتك على جهازك فقط.'));
    // Card inner width is 170 - 36 padding = 134. Squeezed layout gave
    // the text about 72; full width must be well above that.
    expect(titleSize.width, greaterThan(100));
    expect(bodySize.width, greaterThan(100));
  });
}
