import 'package:flutter/foundation.dart';

/// Products (competitor study docs/competitor-study.md): monthly 4.99,
/// yearly 29.99, lifetime 59.99; discount offer yearly 19.99 first year
/// and lifetime 44.99. Same ids on Google Play, Apple (behind the bundle
/// prefix) and RevenueCat, entitlement `pro`, offerings `default` and
/// `discount`. No weekly plan, no price confusion: 3 + 2 products only.
///
/// RevenueCat public SDK key arrives from CI (RC_ANDROID_KEY/RC_IOS_KEY).
/// Empty key = billing unconfigured, fail-closed: free app open, Pro
/// locked, paywall says so instead of inventing a price.
class IapConfig {
  IapConfig._();

  static const String entitlementId = 'pro';
  static const String defaultOfferingId = 'default';
  static const String discountOfferingId = 'discount';

  static const String monthly = 'pro_monthly';
  static const String yearly = 'pro_yearly';
  static const String lifetime = 'pro_lifetime';
  static const String yearlyDiscount = 'pro_yearly_discount';
  static const String lifetimeDiscount = 'pro_lifetime_discount';

  static const List<String> productIds = [monthly, yearly, lifetime];
  static const List<String> discountProductIds = [
    yearlyDiscount,
    lifetimeDiscount,
  ];
  static const List<String> allProductIds = [
    monthly,
    yearly,
    lifetime,
    yearlyDiscount,
    lifetimeDiscount,
  ];

  static const String _androidKey = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosKey = String.fromEnvironment('RC_IOS_KEY');

  static String get revenueCatApiKey =>
      (defaultTargetPlatform == TargetPlatform.iOS ? _iosKey : _androidKey)
          .trim();

  static bool get isConfigured => !kIsWeb && revenueCatApiKey.isNotEmpty;
}
