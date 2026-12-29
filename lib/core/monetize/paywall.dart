import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/app_spec.dart';
import '../config/app_config.dart';
import '../layout.dart';
import '../l10n/strings.dart';
import 'billing.dart';

/// First paywall. Closing it (X or Not now) immediately shows the real
/// discount offer; closing the discount goes back home/free app.
Future<void> showPaywall(BuildContext context, {required String lang}) async {
  final bought = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PaywallSheet(lang: lang),
  );
  if (bought == true || !context.mounted || Billing.isPro.value) return;
  await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PaywallSheet(lang: lang, discount: true),
  );
}

class PaywallSheet extends StatefulWidget {
  const PaywallSheet({super.key, required this.lang, this.discount = false});
  final String lang;
  final bool discount;

  @override
  State<PaywallSheet> createState() => _PaywallSheetState();
}

class _PaywallSheetState extends State<PaywallSheet> {
  List<Package> _packages = const [];
  bool _loading = true;
  bool _busy = false;
  int _selected = 0;

  @override
  void initState() {
    super.initState();
    Billing.packages(discount: widget.discount).then((value) {
      if (!mounted) return;
      setState(() {
        _packages = value;
        _loading = false;
        // Preselect yearly (or the first discount plan): best value.
        final yearly = value.indexWhere(
            (p) => p.storeProduct.identifier.contains('yearly'));
        _selected = yearly >= 0 ? yearly : 0;
      });
    });
  }

  Future<void> _buy(Package package) async {
    setState(() => _busy = true);
    final ok = await Billing.purchase(package);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) return;
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t('pro_thanks', widget.lang))));
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final ok = await Billing.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.of(context).pop(true);
  }

  String _planLabel(Package p, String lang) {
    final id = p.storeProduct.identifier;
    if (id.contains('monthly')) return lang == 'ar' ? 'شهري' : 'Monthly';
    if (id.contains('yearly')) return lang == 'ar' ? 'سنوي' : 'Yearly';
    if (id.contains('lifetime')) {
      return lang == 'ar' ? 'مدى الحياة' : 'Lifetime';
    }
    return p.storeProduct.title;
  }

  String _planNote(Package p, String lang) {
    final id = p.storeProduct.identifier;
    if (id.contains('lifetime')) {
      return lang == 'ar'
          ? 'دفعة واحدة. لا تجديد أبداً.'
          : 'One payment. Never renews.';
    }
    if (id.contains('yearly')) {
      return lang == 'ar'
          ? 'يتجدد كل سنة. ألغي في أي وقت.'
          : 'Renews every year. Cancel any time.';
    }
    return lang == 'ar'
        ? 'يتجدد كل شهر. ألغي في أي وقت.'
        : 'Renews every month. Cancel any time.';
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    final ar = lang == 'ar';
    final theme = Theme.of(context);
    final benefits = <(IconData, Color, String)>[
      (Icons.block, const Color(0xFF0E7C7B), t('pro_no_ads', lang)),
      (
        Icons.assignment_outlined,
        const Color(0xFF8A4B7A),
        t('pro_sheet', lang)
      ),
      (
        Icons.menu_book_outlined,
        const Color(0xFFD96C47),
        ar
            ? 'المكتبة كاملة: كل المواضيع والخطط والقوائم'
            : 'The full library: every topic, plan and checklist'
      ),
      (
        Icons.show_chart,
        const Color(0xFF3E6FB0),
        ar
            ? 'اتجاهات أعمق وتقرير مفصّل للطبيب'
            : 'Deeper trends and the detailed doctor report'
      ),
    ];
    return MaxWidth(
      maxWidth: kTextMaxWidth,
      child: Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  const Spacer(),
                  IconButton(
                    key: const Key('paywall_close'),
                    onPressed: () => Navigator.of(context).pop(false),
                    icon: const Icon(Icons.close, size: 28),
                    tooltip: ar ? 'إغلاق' : 'Close',
                  ),
                ],
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/images/doctor.webp',
                  height: 150,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink(),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                widget.discount
                    ? (ar ? 'عرض خاص لك' : 'A special offer for you')
                    : t('pro_title', lang),
                style: theme.textTheme.headlineMedium
                    ?.copyWith(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 4),
              Text(
                widget.discount
                    ? (ar
                        ? 'نفس برو كاملة، بسعر أقل. بلا عدّاد وبلا ضغط.'
                        : 'The same full Pro, for less. No countdown, no pressure.')
                    : spec.proHeadline(lang),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 14),
              for (final (icon, color, text) in benefits)
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: color,
                        child: Icon(icon, color: Colors.white, size: 20),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(text,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 8),
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else if (_packages.isEmpty)
                Text(
                  t('pro_unavailable', lang),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                )
              else
                for (var i = 0; i < _packages.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => setState(() => _selected = i),
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: _selected == i
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outlineVariant,
                            width: _selected == i ? 3 : 1,
                          ),
                          color: _selected == i
                              ? theme.colorScheme.primary
                                  .withValues(alpha: 0.08)
                              : null,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _selected == i
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_unchecked,
                              size: 28,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(_planLabel(_packages[i], lang),
                                      style: const TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900)),
                                  Text(_planNote(_packages[i], lang)),
                                ],
                              ),
                            ),
                            Text(
                              _packages[i].storeProduct.priceString,
                              style: const TextStyle(
                                  fontSize: 20, fontWeight: FontWeight.w900),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              if (_packages.isNotEmpty)
                FilledButton(
                  key: const Key('paywall_buy'),
                  onPressed: _busy ? null : () => _buy(_packages[_selected]),
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(60)),
                  child: Text(
                    ar ? 'اشتركي في برو' : 'Get Pro',
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                ),
              TextButton(
                onPressed: _busy ? null : _restore,
                child: Text(t('pro_restore', lang)),
              ),
              TextButton(
                key: const Key('paywall_not_now'),
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(t('not_now', lang)),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => launchUrl(
                        Uri.parse(AppConfig.termsOfUseUrl),
                        mode: LaunchMode.externalApplication),
                    child: Text(ar ? 'الشروط' : 'Terms of Use'),
                  ),
                  TextButton(
                    onPressed: () => launchUrl(
                        Uri.parse(AppConfig.privacyPolicyUrl),
                        mode: LaunchMode.externalApplication),
                    child: Text(ar ? 'الخصوصية' : 'Privacy Policy'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
