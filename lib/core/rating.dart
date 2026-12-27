import 'dart:async';
import 'package:clock/clock.dart';
import 'dart:io';

import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'config/app_config.dart';

/// Rating: official UI once with a 3s timeout, store page fallback on
/// every manual tap. Automatic ask only at a value moment, at most
/// once per 90 days and 3 times ever. Never at launch, never blocking.
class Rating {
  Rating._();

  static Future<void> rateNow() async {
    try {
      final review = InAppReview.instance;
      final available =
          await review.isAvailable().timeout(const Duration(seconds: 3));
      if (available) {
        await review.requestReview().timeout(const Duration(seconds: 3));
        return;
      }
    } catch (_) {
      // Fall through to the store page: every tap must respond.
    }
    final url = Platform.isIOS
        ? AppConfig.appStoreSearchUrl
        : AppConfig.playStoreUrl;
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  static Future<void> maybeAskAtValueMoment() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final count = prefs.getInt('rating_asks') ?? 0;
      if (count >= 3) return;
      final last = prefs.getInt('rating_last_ms') ?? 0;
      final now = clock.now().millisecondsSinceEpoch;
      if (now - last < const Duration(days: 90).inMilliseconds) return;
      await prefs.setInt('rating_asks', count + 1);
      await prefs.setInt('rating_last_ms', now);
      final review = InAppReview.instance;
      if (await review.isAvailable().timeout(const Duration(seconds: 3))) {
        await review.requestReview().timeout(const Duration(seconds: 3));
      }
    } catch (_) {
      // Silent skip; never block the app.
    }
  }
}
