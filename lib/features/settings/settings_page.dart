import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/layout.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/monetize/ads_init.dart';
import '../../core/monetize/billing.dart';
import '../../core/monetize/paywall.dart';
import '../../core/rating.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../data/app_spec.dart';
import '../about/about_page.dart';
import '../clinic/clinic_sheet_page.dart';

/// Settings as big clear rows; subflows are one step per page
/// (language picker page, export page, delete page).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(t('settings', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: AnimatedBuilder(
        animation: Listenable.merge([state, Billing.isPro]),
        builder: (context, _) {
          final pro = Billing.isPro.value;
          return FillListView(
            fillHeight: false,
            maxWidth: kTextMaxWidth,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              _tile(
                icon: Icons.workspace_premium_outlined,
                color: const Color(0xFF8A4B7A),
                title: pro ? t('pro_active', lang) : t('pro_title', lang),
                subtitle: pro ? spec.proHeadline(lang) : t('pro_body', lang),
                onTap: pro ? null : () => showPaywall(context, lang: lang),
              ),
              _tile(
                icon: Icons.assignment_outlined,
                color: const Color(0xFF3E6FB0),
                title: t('sheet_title', lang),
                subtitle: t('sheet_tile_body', lang),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ClinicSheetPage(state: state))),
              ),
              _tile(
                icon: Icons.language,
                color: const Color(0xFF0E7C7B),
                title: t('app_language', lang),
                subtitle: ar ? 'العربية' : 'English',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => LanguagePage(state: state))),
              ),
              _tile(
                icon: Icons.ios_share,
                color: const Color(0xFFD96C47),
                title: t('export_data', lang),
                subtitle: ar
                    ? 'انسخي بياناتك بصيغة واضحة'
                    : 'Copy your data in a clear format',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ExportPage(state: state))),
              ),
              _tile(
                icon: Icons.privacy_tip_outlined,
                color: const Color(0xFF6B7A6F),
                title: t('privacy_choices', lang),
                subtitle: ar
                    ? 'بياناتك على جهازك فقط'
                    : 'Your data stays on your phone',
                onTap: () async {
                  if (await AdsInit.privacyOptionsRequired()) {
                    AdsInit.showPrivacyOptions();
                  } else if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(ar
                            ? 'لا خيارات إضافية في منطقتك'
                            : 'No extra choices in your region')));
                  }
                },
              ),
              _tile(
                icon: Icons.star_outline,
                color: const Color(0xFFB7791F),
                title: t('rate_app', lang),
                subtitle: ar
                    ? 'رأيك يساعد نساء أخريات'
                    : 'Your rating helps other women find it',
                onTap: () => Rating.rateNow(),
              ),
              // Contact by market: Arabic = WhatsApp button (number never
              // shown, development message). English = support email
              // first, WhatsApp secondary with support message only.
              if (ar)
                _tile(
                  icon: Icons.chat_outlined,
                  color: const Color(0xFF2E7D5B),
                  title: t('contact_whatsapp', lang),
                  subtitle: ar ? 'رد سريع عادة' : 'Usually a quick reply',
                  onTap: () => launchUrl(
                      Uri.parse(AppConfig.getWhatsappUrl(lang)),
                      mode: LaunchMode.externalApplication),
                )
              else ...[
                _tile(
                  icon: Icons.mail_outline,
                  color: const Color(0xFF2E7D5B),
                  title: t('contact_email', lang),
                  subtitle: AppConfig.supportEmail,
                  onTap: () => launchUrl(
                      Uri.parse(AppConfig.supportEmailUrl),
                      mode: LaunchMode.externalApplication),
                ),
                _tile(
                  icon: Icons.chat_outlined,
                  color: const Color(0xFF6B7A6F),
                  title: t('contact_whatsapp', lang),
                  subtitle: 'Support chat',
                  onTap: () => launchUrl(
                      Uri.parse(AppConfig.getWhatsappUrl(lang)),
                      mode: LaunchMode.externalApplication),
                ),
              ],
              _tile(
                icon: Icons.info_outline,
                color: const Color(0xFF8A5A44),
                title: t('about', lang),
                subtitle: ar
                    ? 'المصادر والتنبيه الصحي'
                    : 'Sources and health note',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => AboutPage(state: state))),
              ),
              _tile(
                icon: Icons.delete_outline,
                color: const Color(0xFFA63D40),
                title: t('reset', lang),
                subtitle: ar
                    ? 'يحذف كل تسجيلاتك من الجهاز'
                    : 'Deletes all your entries from this phone',
                onTap: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => DeleteDataPage(state: state))),
              ),
              const SizedBox(height: 10),
              Text(t('offline_note', lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 6),
              Text(t('ads_note', lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15)),
            ],
          );
        },
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
            radius: 26,
            backgroundColor: color,
            child: Icon(icon, color: Colors.white, size: 28)),
        title: Text(title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 15, height: 1.4)),
        trailing: onTap == null
            ? const Icon(Icons.check_circle, color: Color(0xFF0E7C7B))
            : const Icon(Icons.chevron_right, size: 30),
        onTap: onTap,
      ),
    );
  }
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(t('app_language', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            BigChoice(
              label: 'العربية',
              icon: Icons.language,
              color: const Color(0xFF0E7C7B),
              selected: lang == 'ar',
              onTap: () async {
                await state.setLocale('ar');
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
            BigChoice(
              label: 'English',
              icon: Icons.language,
              color: const Color(0xFF3E6FB0),
              selected: lang == 'en',
              onTap: () async {
                await state.setLocale('en');
                if (context.mounted) Navigator.of(context).pop();
              },
            ),
            Text(ar ? 'تتغير اللغة فوراً' : 'Language changes at once',
                style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class ExportPage extends StatelessWidget {
  const ExportPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    Future<void> copy(String text, String label) async {
      await Clipboard.setData(ClipboardData(text: text));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(label)));
      }
    }

    return Scaffold(
      appBar: AppBar(
          title: Text(t('export_data', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColorBlock(
              title: ar ? 'بياناتك ملكك' : 'Your data is yours',
              body: ar
                  ? 'انسخيها والصقيها في أي مكان تريدينه. لا حساب ولا خادم.'
                  : 'Copy it and paste it anywhere you like. No account, no server.',
              color: const Color(0xFFD96C47),
              icon: Icons.ios_share,
            ),
            FilledButton(
              onPressed: () => copy(state.exportCsv(),
                  ar ? 'نُسخت البيانات' : 'Data copied'),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(58)),
              child: Text(ar ? 'انسخي كجدول CSV' : 'Copy as CSV table',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => copy(state.exportJson(),
                  ar ? 'نُسخت البيانات' : 'Data copied'),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(58)),
              child: Text(ar ? 'انسخي كـ JSON' : 'Copy as JSON',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteDataPage extends StatelessWidget {
  const DeleteDataPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(t('reset', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ColorBlock(
              title: ar ? 'حذف نهائي' : 'This deletes everything',
              body: t('reset_confirm', lang),
              color: const Color(0xFFA63D40),
              icon: Icons.delete_outline,
            ),
            FilledButton(
              onPressed: () async {
                await state.resetAll();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(t('reset_done', lang))));
                Navigator.of(context).pop();
              },
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(58),
                  backgroundColor: const Color(0xFFA63D40)),
              child: Text(t('delete', lang),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(58)),
              child: Text(t('cancel', lang),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}
