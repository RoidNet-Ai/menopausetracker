/// Central app configuration. Every app-wide value flows through here.
class AppConfig {
  AppConfig._();

  static const String packageName = 'com.roidnet.menopausetracker';
  static const String packageSuffix = 'menopausetracker';
  static const String appNameEn = 'Menopause & Perimenopause Log';
  static const String appNameAr = 'سجل سن اليأس وانقطاع الطمث';
  static const String developerName = 'RoidNet';

  /// Health and wellbeing app: the disclaimer is on the About screen and in
  /// the store listing, and no screen makes a diagnostic or treatment claim.
  static const bool isHealthApp = true;

  static String get website => 'https://roidnet.com/?utm_source=$packageSuffix';
  static String get privacyPolicyUrl =>
      'https://roidnet.com/links/app-privacy.html?utm_source=$packageSuffix';
  static String get termsOfUseUrl =>
      'https://roidnet.com/links/app-terms.html?utm_source=$packageSuffix';
  static String get ourAppsUrl =>
      'https://roidnet.com/links/apps.html?utm_source=$packageSuffix';

  /// In-app contact: a WhatsApp button only. The number is never displayed as
  /// text in the UI (owner rule 2026-12-15).
  static const String whatsappNumber = '963933025098';
  static String get whatsapp => 'https://wa.me/$whatsappNumber';

  static const String supportEmail = 'info@roidnet.com';

  static String get supportEmailUrl =>
      'mailto:$supportEmail?subject=${Uri.encodeComponent('$appNameEn support')}';

  /// Contact by market (owner rule 2026-12-18): Arabic UI gets the
  /// WhatsApp button with the development-services message; English UI
  /// leads with support email and WhatsApp is only a secondary support
  /// route, never selling development services. Number never shown.
  static String getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? appNameAr : appNameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق $appName وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I need help with the $appName app.';
    return 'https://wa.me/$whatsappNumber?text=${Uri.encodeComponent(message)}';
  }

  static String get playStoreUrl =>
      'https://play.google.com/store/apps/details?id=$packageName';
  static String get appStoreSearchUrl =>
      'https://apps.apple.com/search?term=${Uri.encodeComponent(appNameEn)}';
}
