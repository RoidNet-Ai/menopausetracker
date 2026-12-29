// Guard: tablet layout (Muhammad, 2026-12-29). On a tablet the home
// page is two panes side by side, never one stretched column ending
// halfway down the screen; settings/text pages cap at a readable
// width; the phone stays one column. Also guards the integrated
// launcher/adaptive/iOS/store icon files so an old icon cannot return.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:menopausetracker/core/layout.dart';
import 'package:menopausetracker/core/state/app_state.dart';
import 'package:menopausetracker/core/theme/app_theme.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/features/home/home_page.dart';
import 'package:menopausetracker/features/settings/settings_page.dart';

Widget _host(Widget page, String lang, Size size) {
  return MaterialApp(
    theme: buildTheme(spec),
    home: MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(
        textDirection: lang == 'ar' ? TextDirection.rtl : TextDirection.ltr,
        child: page,
      ),
    ),
  );
}

Future<AppState> _state(String lang) async {
  SharedPreferences.setMockInitialValues({
    'onboarded': true,
    'locale': lang,
    'flags': '{}',
  });
  final state = AppState();
  await state.load();
  return state;
}

void main() {
  for (final lang in ['en', 'ar']) {
    testWidgets('home is two panes on a tablet ($lang)', (tester) async {
      final state = await _state(lang);
      for (final size in [const Size(800, 1280), const Size(1032, 1376)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_host(HomePage(state: state), lang, size));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull,
            reason: 'home must lay out at $size $lang');
        expect(find.byType(TwoPane), findsOneWidget);
        expect(find.byType(CardGrid), findsOneWidget,
            reason: 'library categories form a grid on a tablet, '
                'not a clipped horizontal strip');
        // The hero must not stretch across the whole tablet width.
        final hero = tester.getSize(find.byType(Image).first);
        expect(hero.width, lessThan(size.width * 0.65),
            reason: 'hero stretched across the tablet at $size');
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    });

    testWidgets('home stays one column on a phone ($lang)', (tester) async {
      final state = await _state(lang);
      const size = Size(390, 844);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(HomePage(state: state), lang, size));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(find.byType(CardGrid), findsNothing);
      final hero = tester.getSize(find.byType(Image).first);
      expect(hero.width, greaterThan(size.width - 40));
    });

    testWidgets('settings caps at readable width on a tablet ($lang)',
        (tester) async {
      final state = await _state(lang);
      const size = Size(1032, 1376);
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(_host(SettingsPage(state: state), lang, size));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      final fill = tester.widget<FillListView>(find.byType(FillListView));
      expect(fill.maxWidth, kTextMaxWidth);
    });
  }

  test('integrated icon files exist at the right sizes', () {
    int pngWidth(String path) {
      final bytes = File(path).readAsBytesSync();
      expect(bytes.sublist(0, 8),
          [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A],
          reason: '$path is not a PNG');
      return ByteData.sublistView(Uint8List.fromList(bytes))
          .getUint32(16);
    }

    expect(
        pngWidth('android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png'),
        192);
    expect(
        pngWidth('android/app/src/main/res/mipmap-mdpi/ic_launcher.png'),
        48);
    expect(
        File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')
            .existsSync(),
        isTrue,
        reason: 'adaptive icon definition missing');
    expect(
        pngWidth(
            'android/app/src/main/res/drawable/ic_launcher_foreground.png'),
        432);
    expect(
        pngWidth(
            'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png'),
        1024);
    expect(pngWidth('store/icon/play-512.png'), 512);
    expect(pngWidth('store/icon/appstore-1024.png'), 1024);
  });
}
