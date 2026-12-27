import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:menopausetracker/app.dart';
import 'package:menopausetracker/core/state/app_state.dart';

void main() {
  testWidgets('first run opens the step-by-step onboarding wizard',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    await state.load();
    await tester.pumpWidget(AppRoot(state: state));
    await tester.pumpAndSettle();
    // One step per page: language choice first, progress visible.
    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.textContaining('Step 1 of'), findsOneWidget);
  });

  testWidgets('onboarded home shows check-in and bottom bar', (tester) async {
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
    expect(find.text('Library'), findsWidgets);
    expect(find.text('Insights'), findsWidgets);
  });
}
