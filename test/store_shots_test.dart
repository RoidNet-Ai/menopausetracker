// Store-art captures, not regression goldens.
//
// Every frame is this app's own widget tree drawn at phone size and written
// straight to PNG through RepaintBoundary.toImage. Nothing is compared by the
// suite, so a plain `flutter test` writes nothing: the captures are rebuilt on
// purpose only.
//
//   flutter test --dart-define=CAPTURE_MODE=true test/store_shots_test.dart
//
// One test per language. The image call runs inside tester.runAsync, because a
// toImage taken on the test's own clock deadlocks the raster thread while an
// animation is on screen, and the suite then looks like a hang. Data is seeded
// through the same prefs keys the app reads, with the worked example cleared, so
// the frames show a fortnight of real entries rather than the app's own example.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:clock/clock.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/core/theme/app_theme.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/features/about/about_page.dart';
import 'package:menopausetracker/features/clinic/clinic_sheet_page.dart';
import 'package:menopausetracker/features/guide/guide_page.dart';
import 'package:menopausetracker/features/home/home_page.dart';
import 'package:menopausetracker/features/log/log_page.dart';
import 'package:menopausetracker/features/program/program_page.dart';
import 'package:menopausetracker/features/report/report_page.dart';
import 'package:menopausetracker/features/trends/trends_page.dart';

/// The instant every frame is drawn at: the day the set was shot. These screens
/// print dates and countdowns, so a capture taken on the wall clock asserts that
/// day - a countdown moves a day per day and the frame goes red with no commit
/// to blame. The harness pins the clock here; lib/ reads it through clock.now().
final DateTime kShotAt = DateTime.utc(2026, 12, 21, 9, 30);

/// A capture test with the clock frozen at [kShotAt] for the whole body, so
/// every date on every frame comes from the pin and not from the runner.
void shotTest(String description, Future<void> Function(WidgetTester tester) body,
    {Timeout? timeout}) {
  testWidgets(description,
      (tester) => withClock(Clock.fixed(kShotAt), () => body(tester)),
      timeout: timeout);
}

const bool _captureMode = bool.fromEnvironment('CAPTURE_MODE');
String? _skipReason;
String captureDir() => 'store/captures';

/// A fortnight of entries, the last sixteen days counting back from today, so
/// the trend has a shape and the report has something to summarise. Flushes
/// rise in the middle and settle; sleep and mood move against them; the note
/// names a trigger on the days the flush count is highest.
List<Map<String, Object?>> _entries(String lang, [int? keep]) {
  final today = clock.now();
  const flushes = [4, 5, 7, 9, 8, 6, 5, 4, 3, 3, 4, 6, 8, 7, 5, 4];
  const sleep = [7, 6, 5, 4, 4, 5, 6, 7, 8, 8, 7, 6, 4, 5, 6, 7];
  const mood = [8, 7, 6, 5, 5, 6, 7, 8, 8, 9, 8, 7, 5, 6, 7, 8];
  const joints = [3, 4, 5, 6, 6, 5, 4, 3, 2, 2, 3, 4, 6, 5, 4, 3];
  final notesEn = {
    3: 'Warm evening, no fan in the room.',
    12: 'Coffee after four, then a bad night.',
  };
  final notesAr = {
    3: 'مساء حار ولا مروحة في الغرفة.',
    12: 'قهوة بعد الرابعة ثم ليلة سيئة.',
  };
  final notes = lang == 'ar' ? notesAr : notesEn;
  final n = keep ?? flushes.length;
  return List<Map<String, Object?>>.generate(n, (i) {
    final date = DateTime(today.year, today.month, today.day)
        .subtract(Duration(days: n - 1 - i));
    return {
      'date': date.toIso8601String(),
      'values': {
        'flushes': flushes[flushes.length - n + i],
        'sleep': sleep[sleep.length - n + i],
        'mood': mood[mood.length - n + i],
        'joints': joints[joints.length - n + i],
      },
      'note': notes[flushes.length - n + i] ?? '',
    };
  });
}

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  if (root == null || root.isEmpty) {
    throw StateError('FLUTTER_ROOT is not set: the capture needs the SDK fonts');
  }
  final material = Directory('$root/bin/cache/artifacts/material_fonts');

  // Every family is required. A missing one draws boxes, or the wrong
  // letterforms, in a frame that still passes - and the frames are the product.
  Future<void> load(String family, File file) async {
    if (!file.existsSync()) {
      throw StateError('$family font not found at ${file.path}');
    }
    final loader = FontLoader(family)
      ..addFont(Future.value(file.readAsBytesSync().buffer.asByteData()));
    await loader.load();
  }

  // The app ships no fonts: Latin comes from the SDK's Roboto, and the Arabic
  // faces are vendored under test/fonts as OFL fixtures. This used to read them
  // out of a neighbouring app's assets, which worked on exactly one machine and
  // drew blocks everywhere else without saying so. That is a capture
  // environment fix, not something the app carries.
  for (final weight in const ['Regular', 'Medium', 'Bold']) {
    await load('Roboto', File('${material.path}/Roboto-$weight.ttf'));
  }
  await load('MaterialIcons', File('${material.path}/MaterialIcons-Regular.otf'));
  await load('Noto Sans', File('test/fonts/NotoSans-Regular.ttf'));
  final almarai = File('test/fonts/Almarai-Regular.ttf');
  await load('Almarai', almarai);
  // The theme names 'Noto Sans Arabic' and 'Noto Naskh Arabic' as its own
  // fallbacks, so a widget styled from the theme asks for those families by
  // name. Registering them against the same file keeps a themed label from
  // drawing as boxes while the rest of the page reads fine.
  await load('Noto Sans Arabic', almarai);
  await load('Noto Naskh Arabic', almarai);
}

Future<AppState> _boot(String lang, [int? keep]) async {
  SharedPreferences.setMockInitialValues({
    'locale': lang,
    'onboarded': true,
    'example_cleared': true,
    'entries': jsonEncode(_entries(lang, keep)),
    // The program page keys a step as w<week>s<step>, counted from zero.
    'steps': [
      for (var w = 0; w < spec.weeks.length; w++)
        for (var s = 0; s < spec.weeks[w].steps.length; s++) 'w${w}s$s',
    ].take(9).toList(),
  });
  final state = AppState();
  await state.load();
  return state;
}

void main() {
  setUpAll(() async {
    if (!_captureMode) {
      _skipReason = 'capture run only: --dart-define=CAPTURE_MODE=true';
      return;
    }
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // Two surfaces. The iPad frame needs a capture laid out at tablet width: a phone
  // capture scaled up is a different composition, not a bigger one. The tablet canvas
  // is 1032 x 1376 logical - 2064 x 2752 at ratio 2, which is the App Store iPad
  // 13-inch slot's own shape. A capture that is the phone's height at tablet width is
  // a landscape image in a portrait card.
  // Three surfaces. The Play frames were composed from the Apple captures at the
  // Play canvas, so a 9:16 frame showed a 6.7-inch layout squeezed into it - a
  // screen a Play buyer never sees. Play's phone is 360 x 640 logical at 3x.
  const layouts = [
    (suffix: '', width: 390.0, height: 844.0, ratio: 3.0),
    (suffix: '_tablet', width: 1032.0, height: 1376.0, ratio: 2.0),
    (suffix: '_play', width: 360.0, height: 640.0, ratio: 3.0),
  ];
  final surfaces = [
    for (final layout in layouts)
      for (final arabic in [false, true]) (layout, arabic),
  ];
  for (final (layout, arabic) in surfaces) {
    // The language the app is asked for and the prefix its files carry are two
    // different strings: 'ar_tablet' is not a locale, and seeding the app with one
    // draws its default language inside an RTL layout.
    final lang = arabic ? 'ar' : 'en';
    final prefix = lang + layout.suffix;
    shotTest('capture $prefix', (tester) async {
      if (_skipReason != null) {
        markTestSkipped(_skipReason!);
        return;
      }
      // flutter_test paints every shadow as a solid black shape, which turns a
      // raised card into a black ring. The flag is read at paint time.
      debugDisableShadows = false;
      addTearDown(() => debugDisableShadows = true);

      tester.view.physicalSize =
          Size(layout.width * layout.ratio, layout.height * layout.ratio);
      tester.view.devicePixelRatio = layout.ratio;
      addTearDown(tester.view.reset);

      final state = await _boot(lang);
      final key = GlobalKey();

      void drain() {
        for (Object? e = tester.takeException();
            e != null;
            e = tester.takeException()) {
          debugPrint('drawn with: $e');
        }
      }

      Future<void> shot(String name) async {
        await tester.pump(const Duration(milliseconds: 400));
        drain();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: layout.ratio);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${captureDir()}/${prefix}_$name.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
          image.dispose();
        });
      }

      Future<void> pumpPage(Widget page) async {
        final theme = buildTheme(spec);
        await tester.pumpWidget(
          RepaintBoundary(
            key: key,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: theme.copyWith(
                textTheme: theme.textTheme.apply(
                  fontFamilyFallback: const ['Roboto', 'Noto Sans', 'Almarai'],
                ),
              ),
              locale: Locale(lang),
              supportedLocales: const [Locale('en'), Locale('ar')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              builder: (context, child) => Directionality(
                textDirection:
                    arabic ? TextDirection.rtl : TextDirection.ltr,
                child: child ?? const SizedBox.shrink(),
              ),
              home: page,
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 300));
        drain();
      }

      await pumpPage(HomePage(state: state));
      await shot('home');

      // The form opens blank, and a blank form is a half-empty screen. Values
      // are seeded through each slider's own onChanged, never by tapping a
      // position: a slider mirrors in RTL, so a tap at 60% of its width is one
      // number in English and a different one in Arabic, and the frame then
      // shows a record nobody entered. The seeded value is asserted back off
      // the widget, so a mirrored or reordered field fails the run instead of
      // reaching a screenshot.
      Future<void> fillForm(int flushes, int sleep, int mood, int joints) async {
        await tester.enterText(find.byType(TextFormField).first, '$flushes');
        await tester.pump();
        final sliders = find.byType(Slider);
        final targets = <int>[sleep, mood, joints];
        for (var i = 0; i < targets.length && i < sliders.evaluate().length; i++) {
          tester.widget<Slider>(sliders.at(i)).onChanged!(targets[i].toDouble());
          await tester.pump();
        }
        for (var i = 0; i < targets.length && i < sliders.evaluate().length; i++) {
          expect(tester.widget<Slider>(sliders.at(i)).value, targets[i].toDouble(),
              reason: 'slider $i holds the value it was seeded with');
        }
        await tester.enterText(find.byType(TextField).at(1),
            arabic ? 'قهوة بعد الرابعة.' : 'Coffee after four.');
        await tester.enterText(find.byType(TextField).last,
            arabic ? 'ليلة سيئة بعدها.' : 'A bad night after it.');
        await tester.pump(const Duration(milliseconds: 300));
        drain();
      }

      await pumpPage(LogPage(state: state));
      await fillForm(7, 5, 6, 4);
      await shot('log');

      // One record with a different number in every field, so a reviewer can
      // read the pairing off the screen: flushes 1, sleep 2, mood 3, joints 4.
      await pumpPage(LogPage(state: state));
      await fillForm(1, 2, 3, 4);
      await shot('formcheck');
      // The form opens empty for a new entry; the fortnight behind it is the
      // part that shows the app doing its job, so a second frame carries the
      // history rather than a row of zeroes.
      await tester.drag(find.byType(ListView).first, const Offset(0, -520));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('log_b');

      await pumpPage(TrendsPage(state: state));
      await shot('trends');

      await pumpPage(ReportPage(state: state));
      await shot('report');
      // At 844 dp the four metric cards and the questions list that follows
      // them have no blank band between them wide enough for a cut, so a crop of
      // this page can only end inside the list. On a taller surface the whole
      // page lays out in one image and the paper under the disclaimer is there
      // to cut in, which is what the frame needs at App Store height.
      // The taller canvas is a phone need: at 844 dp this page has no band wide
      // enough to cut in. A tablet surface keeps its own canvas instead - 1032 x 1376
      // is the iPad card's shape, and a 1100 dp height at 1032 wide is not, so the
      // capture would be a phone-shaped image in a tablet slot.
      tester.view.physicalSize = layout.suffix == '_tablet'
          ? Size(layout.width * layout.ratio, layout.height * layout.ratio)
          : const Size(390 * 3, 1100 * 3);
      await pumpPage(ReportPage(state: state));
      await shot('report_tall');
      tester.view.physicalSize =
          Size(layout.width * layout.ratio, layout.height * layout.ratio);

      await pumpPage(GuidePage(state: state));
      await shot('guide');

      // The first section opened, so the frame shows the guidance itself rather
      // than a list of section titles.
      await pumpPage(SectionPage(section: spec.sections.first, state: state));
      await shot('section');

      // The log screen is the one page whose cards sit 24 rows apart, which
      // leaves no cut with 13 clear rows on both sides of it, so the frames for
      // it open under the form and close on the paper past the last entry. That
      // needs the list to end inside the card, and the card is a different
      // height in each store.
      // Scrolled a third of a card up, so the list under the form sits where a
      // Play-height crop can open under the form and close on the paper past the
      // last entry.
      await pumpPage(LogPage(state: state));
      await tester.drag(find.byType(ListView).first, const Offset(0, -171));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('log_s');


      await pumpPage(ProgramPage(state: state));
      await shot('program');

      // No foods capture. The app ships no food list - spec.foods is empty, so
      // the page draws "0 foods: six FODMAP groups and the low-FODMAP list" over
      // "Nothing found. Try another word.", and home guards the entry off when
      // the list is empty. A frame of it would advertise an empty feature, and
      // pumping a page a person cannot open is not a capture of the app. The
      // screen returns to the set when the list has content in it.

      await pumpPage(ClinicSheetPage(state: state));
      await shot('clinic');

      await pumpPage(AboutPage(state: state));
      await shot('about');

      // The home screen's lower half: the progress card, the program button and
      // the quick actions under it.
      await pumpPage(HomePage(state: state));
      await tester.drag(find.byType(ListView).first, const Offset(0, -620));
      await tester.pump(const Duration(milliseconds: 500));
      drain();
      await shot('home_b');
    });
  }
}
