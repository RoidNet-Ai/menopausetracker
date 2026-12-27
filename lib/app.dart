import 'package:material_ui/material_ui.dart';
import 'package:clock/clock.dart';

import 'core/monetize/ads_init.dart';
import 'core/monetize/billing.dart';
import 'core/monetize/fullscreen_ads.dart';
import 'core/monetize/paywall.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'data/app_spec.dart';
import 'features/home/home_page.dart';
import 'features/onboarding/onboarding_page.dart';

class AppRoot extends StatelessWidget {
  const AppRoot({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final locale = state.locale;
        return MaterialApp(
          title: spec.name(locale.languageCode),
          debugShowCheckedModeBanner: false,
          theme: buildTheme(spec),
          locale: locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          builder: (context, child) {
            return Directionality(
              textDirection: locale.languageCode == 'ar'
                  ? TextDirection.rtl
                  : TextDirection.ltr,
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _FirstRunGate(state: state),
        );
      },
    );
  }
}

/// First run: step-by-step onboarding wizard, then the paywall once
/// (closing it shows the discount offer; closing that goes home).
/// App-open ads only on warm return from background, never cold
/// launch, onboarding, or paywall.
class _FirstRunGate extends StatefulWidget {
  const _FirstRunGate({required this.state});
  final AppState state;

  @override
  State<_FirstRunGate> createState() => _FirstRunGateState();
}

class _FirstRunGateState extends State<_FirstRunGate>
    with WidgetsBindingObserver {
  DateTime? _backgroundAt;
  bool _paywallFlowDone = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Billing.isPro.addListener(_syncPro);
    _syncPro();
    if (widget.state.onboarded &&
        !widget.state.paywallShownAfterOnboarding) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _paywallOnce());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Billing.isPro.removeListener(_syncPro);
    super.dispose();
  }

  void _syncPro() {
    AdsInit.pro = Billing.isPro.value;
    if (!Billing.isPro.value) FullscreenAds.preload();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden) {
      _backgroundAt = clock.now();
    } else if (state == AppLifecycleState.resumed) {
      final at = _backgroundAt;
      _backgroundAt = null;
      if (at == null) return;
      if (!widget.state.onboarded || !_paywallFlowDone) return;
      FullscreenAds.maybeShowAppOpen(clock.now().difference(at));
    }
  }

  Future<void> _paywallOnce() async {
    if (!mounted || _paywallFlowDone) return;
    _paywallFlowDone = true;
    if (!Billing.isPro.value) {
      await showPaywall(context, lang: widget.state.lang);
    }
    await widget.state.markPaywallShown();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.state.onboarded) {
      return OnboardingPage(
        state: widget.state,
        onDone: () {
          setState(() {});
          WidgetsBinding.instance
              .addPostFrameCallback((_) => _paywallOnce());
        },
      );
    }
    if (widget.state.paywallShownAfterOnboarding) {
      _paywallFlowDone = true;
    }
    return HomePage(state: widget.state);
  }
}
