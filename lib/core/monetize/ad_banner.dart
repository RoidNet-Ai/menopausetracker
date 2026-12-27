import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import 'ad_config.dart';
import 'ads_init.dart';
import 'billing.dart';
import '../state/capture.dart';

/// Banner pinned above the slim bottom bar. Zero height until an ad
/// actually loads — no grey box, no reserved space, Pro sees nothing.
class AdBanner extends StatefulWidget {
  const AdBanner({super.key});

  @override
  State<AdBanner> createState() => _AdBannerState();
}

class _AdBannerState extends State<AdBanner> {
  BannerAd? _ad;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (captureMode) return;
    AdsInit.adsReady.addListener(_onChange);
    Billing.isPro.addListener(_onChange);
    _load();
  }

  @override
  void dispose() {
    AdsInit.adsReady.removeListener(_onChange);
    Billing.isPro.removeListener(_onChange);
    _ad?.dispose();
    super.dispose();
  }

  void _onChange() {
    if (!mounted) return;
    if (AdsInit.adsReady.value && _ad == null) _load();
    setState(() {});
  }

  void _load() {
    if (!AdsInit.adsReady.value || Billing.isPro.value || _ad != null) return;
    if (!AdConfig.isUsable(AdConfig.bannerUnitId)) return;
    final ad = BannerAd(
      size: AdSize.banner,
      adUnitId: AdConfig.bannerUnitId,
      request: const AdRequest(nonPersonalizedAds: true),
      listener: BannerAdListener(
        onAdLoaded: (_) {
          debugPrint('${AdsInit.logTag}: banner loaded');
          if (mounted) setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          debugPrint('${AdsInit.logTag}: banner failed ${error.code}');
          ad.dispose();
          if (mounted) {
            setState(() {
              _ad = null;
              _loaded = false;
            });
          }
        },
      ),
    );
    _ad = ad;
    ad.load();
  }

  @override
  Widget build(BuildContext context) {
    if (captureMode) return const SizedBox.shrink();
    final ad = _ad;
    if (ad == null || !_loaded || Billing.isPro.value) {
      return const SizedBox.shrink();
    }
    return Container(
      color: Theme.of(context).colorScheme.surface,
      alignment: Alignment.center,
      width: double.infinity,
      height: ad.size.height.toDouble(),
      child: SizedBox(
        width: ad.size.width.toDouble(),
        height: ad.size.height.toDouble(),
        child: AdWidget(ad: ad),
      ),
    );
  }
}
