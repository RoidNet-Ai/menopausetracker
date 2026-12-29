import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/layout.dart';
import 'package:flutter/services.dart';

import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../data/app_spec.dart';
import 'visit_summary.dart';

/// The appointment screen: four weeks of the diary reduced to the numbers a
/// clinician asks for, the questions worth asking, and one button that copies
/// the whole thing. A diary the person has to read out loud for ten minutes is
/// a diary that stays on the phone.
class ReportPage extends StatelessWidget {
  const ReportPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final scheme = Theme.of(context).colorScheme;
    final now = clock.now();
    final entries = state.entries;
    final summary = summariseSymptoms(entries, now: now);
    final lines = visitSummaryLines(
      summary: summary,
      entries: entries,
      lang: lang,
      now: now,
    );
    final logged = summary.where((item) => item.daysLogged > 0).toList();

    return Scaffold(
      appBar: AppBar(title: Text(spec.reportTitle(lang), maxLines: 2, overflow: TextOverflow.ellipsis)),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            ar
                ? 'هذه أرقامك أنت في آخر أربعة أسابيع، مجمّعة كما يسألها الطبيب: كم مرة، وكم شدة، وهل تتحسن أم تسوء.'
                : 'These are your own numbers over the last four weeks, gathered the way a clinician asks for them: how often, how bad, and which way it is going.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (logged.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  ar
                      ? 'لا توجد أرقام في آخر أربعة أسابيع بعد. سجّلي بضعة أيام وسيتكوّن هذا الملخص من تلقاء نفسه.'
                      : 'No numbers in the last four weeks yet. Log a few days and this summary builds itself.',
                  style: const TextStyle(height: 1.5),
                ),
              ),
            )
          else
            for (final item in logged)
              Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              // The card is a four-week average, a four-week
                              // worst day and a count of days logged, so
                              // "Hot flushes today" was the one untrue word on
                              // the screen - and the first one read. The
                              // heading is its own string, not the log form's
                              // label with a word edited out of it.
                              item.cardLabel(lang),
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                          _TrendChip(trend: item.trend, arabic: ar),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 14,
                        runSpacing: 4,
                        children: [
                          _Figure(
                            label: ar ? 'المتوسط' : 'average',
                            value: item.average == null
                                ? '-'
                                : lat(item.average!.toStringAsFixed(1)),
                          ),
                          _Figure(
                            label: ar ? 'أسوأ يوم' : 'worst day',
                            value: item.worst == null
                                ? '-'
                                : lat(item.worst!.toStringAsFixed(1)),
                          ),
                          _Figure(
                            label: ar ? 'أيام مسجلة' : 'days logged',
                            value: lat(item.daysLogged),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          const SizedBox(height: 14),
          Text(
            ar ? 'أسئلة لهذا الموعد' : 'Questions for this appointment',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final question in visitQuestions(lang))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.help_outline,
                              size: 16, color: scheme.onSurfaceVariant),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(question,
                                style: const TextStyle(height: 1.5)),
                          ),
                        ],
                      ),
                    ),
                  Text(
                    ar
                        ? 'هذه أسئلة لا نصائح: القرار قرار الطبيب معك.'
                        : 'These are questions, not advice: the decision is your clinician\'s, with you.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: lines.join('\n')));
              if (!context.mounted) return;
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(t('saved', lang))));
            },
            icon: const Icon(Icons.copy_all_outlined),
            label: Text(t('share_report', lang)),
          ),
          const SizedBox(height: 12),
          Text(
            spec.disclaimer(lang),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

/// Which way the symptom moved over the four weeks, or a plain statement that
/// there is not enough logged to say. An arrow drawn on two entries would be a
/// lie with a shape.
class _TrendChip extends StatelessWidget {
  const _TrendChip({required this.trend, required this.arabic});

  final SymptomTrend? trend;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (label, tone, icon) = switch (trend) {
      SymptomTrend.better => (
          arabic ? 'يتحسن' : 'improving',
          scheme.primary,
          Icons.trending_down,
        ),
      SymptomTrend.worse => (
          arabic ? 'يسوء' : 'worsening',
          scheme.error,
          Icons.trending_up,
        ),
      SymptomTrend.steady => (
          arabic ? 'مستقر' : 'steady',
          scheme.outline,
          Icons.trending_flat,
        ),
      null => (
          arabic ? 'لا يكفي للمقارنة' : 'not enough to compare',
          scheme.outline,
          Icons.more_horiz,
        ),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: tone.withValues(alpha: 0.12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: tone),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: tone),
          ),
        ],
      ),
    );
  }
}
