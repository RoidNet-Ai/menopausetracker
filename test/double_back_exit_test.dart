import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:menopausetracker/app.dart';
import 'package:menopausetracker/core/double_back_exit.dart';
import 'package:menopausetracker/core/state/app_state.dart';

/// Muhammad feedback 2026-12-28: «الخروج لا يعمل مرتين كالعادة» —
/// double-back exit must work as usual and never regress.
void main() {
  test('logic: first press stays, second within 2s exits, late press restarts',
      () {
    final exit = DoubleBackExit();
    final t0 = DateTime(2026, 12, 28, 10);
    expect(exit.registerPress(t0), isFalse);
    expect(exit.registerPress(t0.add(const Duration(seconds: 1))), isTrue);
    // After exit/reset the next press is a fresh first press.
    expect(exit.registerPress(t0.add(const Duration(seconds: 2))), isFalse);
    // A press after the window does not exit; it starts a new window.
    expect(exit.registerPress(t0.add(const Duration(seconds: 5))), isFalse);
    expect(
        exit.registerPress(t0.add(const Duration(milliseconds: 6900))),
        isTrue);
  });

  testWidgets('home: first back shows notice and stays, second exits',
      (tester) async {
    final platformCalls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        platformCalls.add(call.method);
        return null;
      },
    );
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null));

    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': 'en',
      'flags': '{"paywall_after_onboarding":"1"}',
    });
    final state = AppState();
    await state.load();
    await tester.pumpWidget(AppRoot(state: state));
    await tester.pumpAndSettle();
    expect(find.text('Start today check-in'), findsOneWidget);

    // Back from another tab returns home first, never exits.
    await tester.tap(find.text('Library').last);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Start today check-in'), findsOneWidget);
    expect(platformCalls, isNot(contains('SystemNavigator.pop')));

    // First back on home: notice, still in the app.
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Press back again to exit'), findsOneWidget);
    expect(find.text('Start today check-in'), findsOneWidget);
    expect(platformCalls, isNot(contains('SystemNavigator.pop')));

    // Second back within the window exits.
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(platformCalls, contains('SystemNavigator.pop'));
  });

  testWidgets('wizard: Android back steps back one page', (tester) async {
    SharedPreferences.setMockInitialValues({
      'onboarded': true,
      'locale': 'en',
      'flags': '{"paywall_after_onboarding":"1"}',
    });
    final state = AppState();
    await state.load();
    await tester.pumpWidget(AppRoot(state: state));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start today check-in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 1 of'), findsOneWidget);
    await tester.tap(find.byKey(const Key('wizard_next')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 2 of'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('Step 1 of'), findsOneWidget);
  });
}
