import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/layout.dart';

import '../../core/l10n/arabic_counts.dart';
import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/monetize/billing.dart';
import '../../core/monetize/native_ad_card.dart';
import '../../core/monetize/paywall.dart';
import '../../core/monetize/rewarded_ad.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../data/app_spec.dart';
import '../clinic/clinic_sheet_page.dart';
import '../report/report_page.dart';
import '../trends/trends_page.dart';

/// Insights: programmatic bar charts per symptom, plain-language
/// blocks, doctor report setup step by step. Basic 28-day summary is
/// free; detailed sheet is Pro or one rewarded ad for 7 days.
class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final entries = state.entries;
    final now = clock.now();
    final recent = entries
        .where((e) => now.difference(e.date).inDays < 28)
        .toList();
    return Scaffold(
      appBar: AppBar(
          title: Text(t('insights', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: AnimatedBuilder(
        animation: Listenable.merge([state, Billing.isPro]),
        builder: (context, _) => FillListView(
          fillHeight: false,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            TopicArt(
                color: const Color(0xFF0E7C7B),
                icon: Icons.show_chart,
                height: 120),
            const SizedBox(height: 16),
            if (recent.isEmpty)
              ColorBlock(
                title: ar ? 'سجّلي بضعة أيام أولاً' : 'Log a few days first',
                body: ar
                    ? 'بعد بضعة تسجيلات ستظهر هنا رسومات واضحة لكل عرض.'
                    : 'After a few entries, clear charts for each symptom appear here.',
                color: const Color(0xFF0E7C7B),
                icon: Icons.spa_outlined,
              )
            else
              for (final field in spec.logFields.where(
                  (f) => f.kind.name == 'scale' || f.kind.name == 'number'))
                _SymptomChart(
                  title: field.cardLabel(lang),
                  values: [
                    for (final e in recent.reversed)
                      (e.values[field.key] as num?)?.toDouble(),
                  ],
                  maxValue: field.max.toDouble(),
                  lang: lang,
                ),
            NativeAdCard(lang: lang),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => TrendsPage(state: state))),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(58)),
              icon: const Icon(Icons.trending_up),
              label: Text(ar ? 'اتجاه الأسبوعين' : 'Fortnight trend',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
            const SizedBox(height: 12),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ReportWizardPage(state: state))),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(58)),
              icon: const Icon(Icons.assignment_outlined),
              label: Text(
                  ar ? 'جهّزي تقرير الطبيب خطوة خطوة' : 'Prepare doctor report step by step',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SymptomChart extends StatelessWidget {
  const _SymptomChart({
    required this.title,
    required this.values,
    required this.maxValue,
    required this.lang,
  });

  final String title;
  final List<double?> values;
  final double maxValue;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final present = values.whereType<double>().toList();
    if (present.isEmpty) return const SizedBox.shrink();
    final avg = present.reduce((a, b) => a + b) / present.length;
    final ar = lang == 'ar';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w900)),
                ),
                Text(
                  ar
                      ? 'المتوسط ${lat(avg.toStringAsFixed(1))}'
                      : 'Average ${lat(avg.toStringAsFixed(1))}',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 90,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final v in values.take(28))
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 1.5),
                        child: Container(
                          height: v == null
                              ? 4
                              : 8 + (v / maxValue).clamp(0, 1) * 78,
                          decoration: BoxDecoration(
                            color: v == null
                                ? const Color(0xFFE8E2DC)
                                : const Color(0xFFD96C47),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              ar
                  ? '${arabicLoggedDays(present.length)} في آخر 28 يوماً'
                  : (present.length == 1
                      ? '1 day logged in the last 28 days'
                      : '${lat(present.length)} days logged in the last 28 days'),
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// Report setup, step by step: range, what to include, questions,
/// then the report. One decision per page.
class ReportWizardPage extends StatefulWidget {
  const ReportWizardPage({super.key, required this.state});
  final AppState state;

  @override
  State<ReportWizardPage> createState() => _ReportWizardPageState();
}

class _ReportWizardPageState extends State<ReportWizardPage> {
  int _step = 0;
  int _days = 28;
  String _include = 'all';
  bool _questions = true;
  static const _total = 4;

  String get lang => widget.state.lang;
  bool get ar => lang == 'ar';

  Future<void> _finish() async {
    await widget.state.setFlag('report_days', '$_days');
    await widget.state.setFlag('report_include', _include);
    await widget.state.setFlag('report_questions', _questions ? '1' : '0');
    if (!mounted) return;
    final detailed = Billing.isPro.value ||
        widget.state.isRewardUnlocked('doctor_report');
    if (detailed) {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => ClinicSheetPage(state: widget.state)));
    } else {
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => ReportPage(state: widget.state)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final titles = ar
        ? ['كم يوماً نلخص؟', 'ماذا نضمّن؟', 'أسئلة للطبيب؟', 'تقريرك جاهز']
        : [
            'How many days?',
            'What to include?',
            'Doctor questions?',
            'Your report is ready'
          ];
    return WizardScaffold(
      lang: lang,
      step: _step,
      total: _total,
      title: titles[_step],
      onBack:
          _step == 0 ? () => Navigator.of(context).pop() : () => setState(() => _step--),
      onNext: _step == _total - 1 ? _finish : () => setState(() => _step++),
      nextLabel: _step == _total - 1
          ? (ar ? 'اعرضي التقرير' : 'Show my report')
          : null,
      child: switch (_step) {
        0 => Column(
            children: [
              for (final days in [14, 28, 90])
                BigChoice(
                  label: ar ? 'آخر ${lat(days)} يوماً' : 'Last ${lat(days)} days',
                  icon: Icons.calendar_month,
                  color: const Color(0xFF0E7C7B),
                  selected: _days == days,
                  onTap: () => setState(() => _days = days),
                ),
            ],
          ),
        1 => Column(
            children: [
              BigChoice(
                label: ar ? 'كل الأعراض' : 'All symptoms',
                icon: Icons.checklist,
                color: const Color(0xFF8A4B7A),
                selected: _include == 'all',
                onTap: () => setState(() => _include = 'all'),
              ),
              BigChoice(
                label: ar ? 'الأقوى فقط' : 'Only the strongest',
                icon: Icons.whatshot,
                color: const Color(0xFFD96C47),
                selected: _include == 'strong',
                onTap: () => setState(() => _include = 'strong'),
              ),
            ],
          ),
        2 => Column(
            children: [
              BigChoice(
                label: ar ? 'نعم، أضيفي أسئلة جاهزة' : 'Yes, add ready questions',
                icon: Icons.help_outline,
                color: const Color(0xFF3E6FB0),
                selected: _questions,
                onTap: () => setState(() => _questions = true),
              ),
              BigChoice(
                label: ar ? 'لا، الأرقام فقط' : 'No, numbers only',
                icon: Icons.numbers,
                color: const Color(0xFF6B7A6F),
                selected: !_questions,
                onTap: () => setState(() => _questions = false),
              ),
            ],
          ),
        _ => Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset('assets/images/doctor.webp',
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const TopicArt(
                        color: Color(0xFF3E6FB0),
                        icon: Icons.assignment_outlined)),
              ),
              const SizedBox(height: 16),
              ColorBlock(
                title: ar ? 'ملخص 28 يوماً مجاني' : '28-day summary is free',
                body: ar
                    ? 'التقرير المفصّل صفحة واحدة للطبيب مع برو، أو بإعلان قصير يفتحه 7 أيام.'
                    : 'The detailed one-page doctor sheet comes with Pro, or one short ad opens it for 7 days.',
                color: const Color(0xFF3E6FB0),
                icon: Icons.assignment_outlined,
              ),
              if (!Billing.isPro.value &&
                  !widget.state.isRewardUnlocked('doctor_report')) ...[
                FilledButton.tonalIcon(
                  onPressed: () async {
                    final ok = await RewardedAds.show();
                    if (!context.mounted) return;
                    if (ok) {
                      await widget.state.rewardUnlock('doctor_report');
                      setState(() {});
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text(t('reward_failed', lang))));
                    }
                  },
                  icon: const Icon(Icons.play_circle_outline),
                  label: Text(t('watch_unlock', lang)),
                ),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: () => showPaywall(context, lang: lang),
                  child: Text(t('pro_open', lang)),
                ),
              ],
            ],
          ),
      },
    );
  }
}
