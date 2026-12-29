import 'package:material_ui/material_ui.dart';
import '../../core/layout.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../core/widgets/widgets.dart';
import '../../data/app_spec.dart';

/// About: app identity first. RoidNet appears here (and settings) as
/// developer with website, never on home/onboarding/paywall.
/// Contact by market: Arabic WhatsApp (number never shown), English
/// support email first, WhatsApp secondary support only.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(t('about', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          TopicArt(
              color: const Color(0xFF8A4B7A),
              icon: Icons.spa_outlined,
              height: 120),
          const SizedBox(height: 16),
          Text(spec.name(lang),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(spec.intro(lang),
              style: const TextStyle(fontSize: 17, height: 1.55)),
          const SizedBox(height: 16),
          ColorBlock(
            title: t('disclaimer', lang),
            body: spec.disclaimer(lang),
            color: const Color(0xFFA63D40),
            icon: Icons.health_and_safety_outlined,
          ),
          ColorBlock(
            title: ar ? 'خصوصيتك' : 'Your privacy',
            body: t('offline_note', lang),
            color: const Color(0xFF0E7C7B),
            icon: Icons.lock_outline,
          ),
          if (ar)
            FilledButton.icon(
              onPressed: () => launchUrl(
                  Uri.parse(AppConfig.getWhatsappUrl(lang)),
                  mode: LaunchMode.externalApplication),
              style:
                  FilledButton.styleFrom(minimumSize: const Size.fromHeight(58)),
              icon: const Icon(Icons.chat_outlined),
              label: Text(t('contact_whatsapp', lang),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            )
          else ...[
            FilledButton.icon(
              onPressed: () => launchUrl(
                  Uri.parse(AppConfig.supportEmailUrl),
                  mode: LaunchMode.externalApplication),
              style:
                  FilledButton.styleFrom(minimumSize: const Size.fromHeight(58)),
              icon: const Icon(Icons.mail_outline),
              label: Text('${t('contact_email', lang)} · ${AppConfig.supportEmail}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => launchUrl(
                  Uri.parse(AppConfig.getWhatsappUrl(lang)),
                  mode: LaunchMode.externalApplication),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(54)),
              icon: const Icon(Icons.chat_outlined),
              label: Text(t('contact_whatsapp', lang)),
            ),
          ],
          const SizedBox(height: 20),
          Text(t('sources', lang),
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          for (final source in spec.sources)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                title: Text(sourceLabel(source, lang),
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
                subtitle: Text(source.url),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => launchUrl(Uri.parse(source.url),
                    mode: LaunchMode.externalApplication),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            ar
                ? 'المطوّر: ${AppConfig.developerName}'
                : 'Developer: ${AppConfig.developerName}',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          TextButton(
            onPressed: () => launchUrl(Uri.parse(AppConfig.website),
                mode: LaunchMode.externalApplication),
            child: const Text('roidnet.com'),
          ),
          Text('${spec.name(lang)} · ${spec.packageId}',
              style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}
