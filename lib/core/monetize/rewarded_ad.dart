import 'dart:async';
import 'package:clock/clock.dart';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_config.dart';
import 'ads_init.dart';
import 'billing.dart';

/// One rewarded ad; resolves true only when the reward was earned.
/// Never throws and never unlocks on failure/dismissal.
class RewardedAds {
  RewardedAds._();

  static Future<bool> show() async {
    if (kIsWeb || !AdConfig.isConfigured || AdsInit.pro || Billing.isPro.value) {
      return false;
    }
    if (!AdsInit.adsReady.value) {
      try {
        await AdsInit.whenReady().timeout(const Duration(seconds: 10));
      } catch (_) {
        return false;
      }
      if (!AdsInit.adsReady.value) return false;
    }
    final done = Completer<bool>();
    var earned = false;
    void finish(bool value) {
      if (!done.isCompleted) done.complete(value);
    }

    try {
      await RewardedAd.load(
        adUnitId: AdConfig.rewardedUnitId,
        request: const AdRequest(nonPersonalizedAds: true),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            debugPrint('${AdsInit.logTag}: rewarded loaded');
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                AdsInit.lastFullscreenDismissedAt = clock.now();
                ad.dispose();
                finish(earned);
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                debugPrint(
                    '${AdsInit.logTag}: rewarded show failed ${error.code}');
                ad.dispose();
                finish(false);
              },
            );
            ad.show(
              onUserEarnedReward: (_, _) {
                debugPrint('${AdsInit.logTag}: rewarded earned');
                earned = true;
              },
            );
          },
          onAdFailedToLoad: (error) {
            debugPrint('${AdsInit.logTag}: rewarded load failed ${error.code}');
            finish(false);
          },
        ),
      );
    } catch (e) {
      debugPrint('${AdsInit.logTag}: rewarded threw $e');
      finish(false);
    }
    return done.future;
  }
}
