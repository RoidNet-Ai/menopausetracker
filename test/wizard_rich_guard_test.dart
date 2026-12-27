import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:menopausetracker/core/config/app_config.dart';
import 'package:menopausetracker/core/monetize/iap_config.dart';
import 'package:menopausetracker/data/app_spec.dart';
import 'package:menopausetracker/data/rich_content.dart';

void main() {
  test('rich library is deep in both languages', () {
    final topics = richCategories.expand((c) => c.topics).toList();
    expect(richCategories.length, greaterThanOrEqualTo(12));
    expect(topics.length, greaterThanOrEqualTo(96));
    final free = topics.where((t) => t.isFree).length;
    expect(free / topics.length, greaterThan(0.45),
        reason: 'free portion must be generous');
    expect(free, lessThan(topics.length),
        reason: 'some depth stays Pro/rewarded');
    for (final category in richCategories) {
      expect(category.titleAr.trim(), isNotEmpty);
      expect(RegExp(r'[\u0600-\u06FF]').hasMatch(category.titleAr), isTrue);
      for (final topic in category.topics) {
        expect(topic.blocks.length, 4, reason: topic.id);
        expect(topic.titleAr.trim(), isNotEmpty, reason: topic.id);
        expect(topic.summaryAr.trim(), isNotEmpty, reason: topic.id);
        expect(topic.sourceUrl.startsWith('https://'), isTrue,
            reason: topic.id);
        for (final block in topic.blocks) {
          expect(block.bodyEn.length, greaterThan(60), reason: topic.id);
          expect(block.bodyAr.length, greaterThan(40), reason: topic.id);
          expect(
              RegExp(r'[\u0660-\u0669\u06F0-\u06F9]').hasMatch(block.bodyAr),
              isFalse,
              reason: '${topic.id} Arabic-Indic digits');
        }
      }
    }
    expect(doctorQuestions.length, greaterThanOrEqualTo(40));
    expect(richFaqs.length, greaterThanOrEqualTo(40));
    expect(richChecklists.length, greaterThanOrEqualTo(12));
    for (final list in richChecklists) {
      expect(list.stepsEn.length, greaterThanOrEqualTo(6), reason: list.id);
      expect(list.stepsAr.length, list.stepsEn.length, reason: list.id);
    }
    expect(habitCards.length, greaterThanOrEqualTo(30));
  });

  test('log is one question per wizard page with 10 fields', () {
    expect(spec.logFields.length, greaterThanOrEqualTo(10));
    final keys = spec.logFields.map((f) => f.key).toSet();
    expect(keys,
        containsAll(['flushes', 'sleep', 'mood', 'night_sweats', 'anxiety', 'brain_fog', 'energy', 'period']));
  });

  test('products: 3 paid + 2 discount, no weekly', () {
    expect(IapConfig.allProductIds, [
      'pro_monthly',
      'pro_yearly',
      'pro_lifetime',
      'pro_yearly_discount',
      'pro_lifetime_discount',
    ]);
    expect(IapConfig.entitlementId, 'pro');
  });

  test('contact by market', () {
    final ar = Uri.decodeComponent(AppConfig.getWhatsappUrl('ar'));
    final en = Uri.decodeComponent(AppConfig.getWhatsappUrl('en'));
    expect(ar.contains('أرغب في الاستفسار عن خدمات تطوير التطبيقات'), isTrue);
    expect(en.toLowerCase().contains('development'), isFalse,
        reason: 'English WhatsApp is support only');
    expect(AppConfig.supportEmail, 'info@roidnet.com');
  });

  test('native ad factories bind a real MediaView on both platforms', () {
    final android = Directory('android/app/src/main')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.kt') || f.path.endsWith('.xml'))
        .map((f) => f.readAsStringSync())
        .join('\n');
    expect(android.contains('MediaView'), isTrue);
    expect(android.contains('listTile'), isTrue);
    final ios = File('ios/Runner/AppDelegate.swift').readAsStringSync();
    expect(ios.contains('MediaView'), isTrue);
    expect(ios.contains('listTile'), isTrue);
  });

  test('no RoidNet branding on home, onboarding or paywall', () {
    for (final path in [
      'lib/features/home/home_page.dart',
      'lib/features/onboarding/onboarding_page.dart',
      'lib/core/monetize/paywall.dart',
    ]) {
      final src = File(path).readAsStringSync();
      expect(src.contains('RoidNet'), isFalse, reason: path);
      expect(src.contains('roidnet.com'), isFalse, reason: path);
    }
  });

  test('iOS privacy: 9 types, tracking false, no ATT string', () {
    final manifest =
        File('ios/Runner/PrivacyInfo.xcprivacy').readAsStringSync();
    expect('<key>NSPrivacyCollectedDataType</key>'.allMatches(manifest).length,
        9);
    expect(
        RegExp(r'NSPrivacyTracking</key>\s*<false/>').hasMatch(manifest),
        isTrue);
    final plist = File('ios/Runner/Info.plist').readAsStringSync();
    expect(plist.contains('NSUserTrackingUsageDescription'), isFalse);
    expect(plist.contains('SKAdNetworkItems'), isTrue);
    expect(plist.contains('GADApplicationIdentifier'), isTrue);
  });
}
