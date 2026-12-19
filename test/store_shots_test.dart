// Store-art captures, not regression goldens.
//
// These frames feed store/screenshots/tools/render.py. Every frame is the app's
// own widget tree drawn at phone size and written straight to PNG: nothing is
// compared by the suite, nothing is painted into the image.
//
//   flutter test test/store_shots_test.dart
//
// Four weeks of a real diary are seeded through the same prefs keys the app
// reads, so the trend screen has a fortnight to draw and the appointment screen
// has four weeks to add up. The fonts come from store/fonts: this app ships no
// font assets, and a widget test draws Arabic as empty boxes without them. The
// theme sets no Latin family (so Latin falls to Roboto) and asks for
// ['Noto Sans Arabic', 'Noto Naskh Arabic'] in Arabic, so those are the names
// the faces are loaded under.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:menopausetracker/app.dart';
import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/core/theme/app_theme.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/features/guide/guide_page.dart';
import 'package:menopausetracker/features/log/log_page.dart';
import 'package:menopausetracker/features/program/program_page.dart';
import 'package:menopausetracker/features/report/report_page.dart';
import 'package:menopausetracker/features/trends/trends_page.dart';

/// Hot flushes counted per day, falling as the changes land: the counted
/// symptom the trend screen draws, and the number a clinician asks for.
// The chart colours each column by where it falls in the fortnight: the top
// third of the peak is one colour, the middle third another, the rest a third,
// so a fortnight where every day sits in the top third shows one colour and a
// legend with three. The first fourteen days below are seeded to put at least
// three days in each band (peak 15, so the bands meet at 5 and 10) and to keep
// no day sitting on a boundary: 3, 4 and 2 are lighter, 7, 8 and 6 middle,
// 12, 14, 11, 15 and 13 heavier, and the rest fall where they fall.
const _flushes = [
  3, 4, 2, 7, 8, 6, 12, 14, 11, 9, 15, 13, 8, 7,
  7, 6, 7, 6, 5, 6, 5, 4, 5, 4, 4, 3, 4, 3,
];
const _sleep = [
  4, 4, 5, 4, 5, 5, 5, 6, 6, 6, 6, 7, 6, 7,
  7, 7, 7, 7, 8, 7, 8, 8, 7, 8, 8, 8, 9, 8,
];
const _mood = [
  5, 5, 6, 5, 6, 6, 6, 7, 6, 7, 7, 6, 7, 7,
  8, 7, 7, 8, 8, 7, 8, 8, 8, 8, 9, 8, 8, 9,
];
const _joints = [
  7, 7, 6, 6, 6, 5, 6, 5, 5, 5, 4, 5, 4, 4,
  4, 3, 4, 3, 3, 3, 3, 2, 3, 2, 2, 2, 2, 1,
];

/// The notes the trend screen reads back on the worse days. They are the point
/// of the note field: a flush with what set it off is worth more than a count.
const _notes = {
  0: 'Wine at dinner',
  2: 'Bedroom too warm',
  5: 'Meeting ran late',
  9: 'Coffee after 3pm',
  14: 'Walked home in the cold',
  20: 'Slept through the night',
};

/// What the trend screen ranks: the tag the log writes into the `note` field of
/// the day's values. It needs the same tag on more than one day before the
/// screen has anything to put against the days without it, so each tag is
/// repeated across the fortnight.
const _tags = {
  1: 'Wine at dinner',
  3: 'Wine at dinner',
  5: 'Wine at dinner',
  9: 'Wine at dinner',
  2: 'Coffee after 3pm',
  6: 'Coffee after 3pm',
  10: 'Coffee after 3pm',
  4: 'Stress at work',
  7: 'Stress at work',
  11: 'Stress at work',
  0: 'Bedroom too warm',
  8: 'Bedroom too warm',
};

/// The same diary in Arabic. The note is free text the person typed, so the app
/// does not translate it: an Arabic frame seeded with English notes would put
/// Latin words on an Arabic screen, which is the defect the frames exist to
/// catch, not to ship.
const _notesAr = {
  0: 'نبيذ على العشاء',
  2: 'غرفة النوم حارة',
  5: 'تأخر الاجتماع',
  9: 'قهوة بعد الثالثة',
  14: 'مشيت في البرد',
  20: 'نمت الليل كله',
};

const _tagsAr = {
  1: 'نبيذ على العشاء',
  3: 'نبيذ على العشاء',
  5: 'نبيذ على العشاء',
  9: 'نبيذ على العشاء',
  2: 'قهوة بعد الثالثة',
  6: 'قهوة بعد الثالثة',
  10: 'قهوة بعد الثالثة',
  4: 'ضغط في العمل',
  7: 'ضغط في العمل',
  11: 'ضغط في العمل',
  0: 'غرفة النوم حارة',
  8: 'غرفة النوم حارة',
};

List<Map<String, Object?>> _entries({bool arabic = false}) {
  final now = DateTime.now();
  final tags = arabic ? _tagsAr : _tags;
  final notes = arabic ? _notesAr : _notes;
  return List<Map<String, Object?>>.generate(28, (i) {
    final day = now.subtract(Duration(days: i));
    return {
      'date': DateTime(day.year, day.month, day.day, 20).toIso8601String(),
      'values': {
        'flushes': _flushes[i],
        'sleep': _sleep[i],
        'mood': _mood[i],
        'joints': _joints[i],
        'note': tags[i] ?? '',
      },
      'note': notes[i] ?? '',
    };
  });
}

String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/captures';
    d = d.parent;
  }
  return 'store/captures';
}

Future<ByteData> _fontBytes(String name) async {
  final bytes = await File('store/fonts/$name').readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

Future<void> _loadFonts() async {
  // The theme sets no Latin family, so Latin falls to Roboto, and it asks for
  // ['Noto Sans Arabic', 'Noto Naskh Arabic'] in Arabic. A widget test has
  // none of those, so each name is loaded here, from store/fonts. Loading a
  // face under its own name instead is silently useless: the theme keeps
  // asking for the name it set, and every glyph comes out as a box.
  final latin = FontLoader('Roboto')
    ..addFont(_fontBytes('NotoSans-Regular.ttf'))
    ..addFont(_fontBytes('NotoSans-Bold.ttf'));
  await latin.load();
  final arabic = FontLoader('Noto Sans Arabic')
    ..addFont(_fontBytes('Almarai-Regular.ttf'))
    ..addFont(_fontBytes('Almarai-Bold.ttf'))
    ..addFont(_fontBytes('Almarai-ExtraBold.ttf'));
  await arabic.load();
  final naskh = FontLoader('Noto Naskh Arabic')
    ..addFont(_fontBytes('Almarai-Regular.ttf'))
    ..addFont(_fontBytes('Almarai-Bold.ttf'));
  await naskh.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

/// Six weeks behind the person and the seventh begun: the programme screen has
/// finished, current and waiting weeks on it, and the home screen has a real
/// progress line rather than a zero.
List<String> _doneSteps() {
  final done = <String>[];
  for (var w = 0; w < spec.weeks.length; w++) {
    for (var s = 0; s < spec.weeks[w].steps.length; s++) {
      if (w < 6 || (w == 6 && s < 1)) done.add('w${w}s$s');
    }
  }
  return done;
}

Future<AppState> _boot({required bool arabic}) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'locale': arabic ? 'ar' : 'en',
    'entries': jsonEncode(_entries(arabic: arabic)),
    'steps': _doneSteps(),
    'onboarded': true,
    'example_cleared': true,
    // Six weeks behind the person: the home screen shows the week it is
    // asking about instead of the prompt to set a start date.
    'flags': jsonEncode({
      'programme_start': DateTime.now()
          .subtract(const Duration(days: 42))
          .toIso8601String(),
    }),
  });
  final state = AppState();
  await state.load();
  return state;
}

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  final path = '${captureDir()}/$name.png';
  if (File(path).existsSync()) return;
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
}

Widget _wrap(AppState state, Widget page) {
  final arabic = state.lang == 'ar';
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: buildTheme(spec),
    locale: arabic ? const Locale('ar') : const Locale('en'),
    supportedLocales: const [Locale('en'), Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    builder: (context, child) => Directionality(
      textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
      child: child ?? const SizedBox.shrink(),
    ),
    home: page,
  );
}

Future<void> _pumpPage(
  WidgetTester tester,
  AppState state,
  GlobalKey key,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(key: key, child: _wrap(state, page)),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  // The test renderer draws shadows as solid shapes by default, which turns a
  // soft card shadow into a black ring. Draw the real shadow.
  debugDisableShadows = false;

  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // One test, two boots: a second test in the same file hangs on the prefs
  // instance the first one completed.
  testWidgets('capture en and ar frames', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    tester.view.physicalSize = const Size(1170, 2900);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final arabic in [false, true]) {
      final suffix = arabic ? '_ar' : '';
      final state = await _boot(arabic: arabic);

      // The screen the app opens on.
      final homeKey = GlobalKey();
      await tester.pumpWidget(RepaintBoundary(key: homeKey, child: AppRoot(state: state)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await _shoot(tester, homeKey, 'home$suffix');

      // Lower down the same screen: the week and the plan line.
      await tester.drag(find.byType(ListView).first, const Offset(0, -560));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _shoot(tester, homeKey, 'home_week$suffix');

      // The trend screen: the fortnight of counted flushes and the notes on the
      // worse days. This is the app's own answer to "is this getting better".
      final trendsKey = GlobalKey();
      await _pumpPage(tester, state, trendsKey, TrendsPage(state: state));
      await _shoot(tester, trendsKey, 'trends$suffix');

      // The diary history, below the blank form.
      final logKey = GlobalKey();
      await _pumpPage(tester, state, logKey, LogPage(state: state));
      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _shoot(tester, logKey, 'log$suffix');

      // The staged programme: weeks behind, the week in hand, the ones waiting.
      final programKey = GlobalKey();
      await _pumpPage(tester, state, programKey, ProgramPage(state: state));
      await _shoot(tester, programKey, 'program$suffix');

      // The guide: the app's own answers, not the paywall sheet.
      final guideKey = GlobalKey();
      await _pumpPage(tester, state, guideKey, GuidePage(state: state));
      await _shoot(tester, guideKey, 'guide$suffix');

      // The appointment screen: four weeks reduced to the numbers a clinician
      // asks for. Captured, but not committed to the set until it has been
      // looked at in both languages.
      final reportKey = GlobalKey();
      await _pumpPage(tester, state, reportKey, ReportPage(state: state));
      await _shoot(tester, reportKey, 'report$suffix');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    }
  });
}
