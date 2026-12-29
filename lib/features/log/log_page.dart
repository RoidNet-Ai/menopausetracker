import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';
import '../../core/layout.dart';

import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/monetize/native_ad_card.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../data/app_spec.dart';
import '../../spec.dart';
import 'checkin_wizard.dart';

/// History, calendar heatmap and custom symptoms. Adding/editing is
/// the step-by-step wizard; every entry has clear text Edit/Delete.
class LogPage extends StatelessWidget {
  const LogPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(t('log', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final entries = state.entries;
          return FillListView(
          fillHeight: false,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              TopicArt(
                  color: const Color(0xFFD96C47),
                  icon: Icons.edit_note,
                  height: 120),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('start_checkin'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => CheckinWizard(state: state)),
                ),
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(62)),
                icon: const Icon(Icons.play_arrow, size: 28),
                label: Text(t('start_checkin', lang),
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 8),
              Text(t('checkin_sub', lang),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 20),
              _CalendarHeatmap(state: state),
              const SizedBox(height: 8),
              NativeAdCard(lang: lang),
              _CustomSymptoms(state: state),
              const SizedBox(height: 16),
              Text(t('history', lang),
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900)),
              const SizedBox(height: 10),
              if (entries.isEmpty)
                ColorBlock(
                  title: ar ? 'لا تسجيلات بعد' : 'Nothing recorded yet',
                  body: ar
                      ? 'ابدئي تسجيل اليوم. سؤال واحد في كل صفحة، نحو دقيقة.'
                      : 'Start today check-in. One question per page, about a minute.',
                  color: const Color(0xFF0E7C7B),
                  icon: Icons.spa_outlined,
                ),
              for (var i = 0; i < entries.length; i++)
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(readableDate(entries[i].date, lang),
                            style: const TextStyle(
                                fontSize: 19, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 6),
                        Text(_describe(entries[i], lang),
                            style:
                                const TextStyle(fontSize: 16, height: 1.5)),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            FilledButton.tonal(
                              onPressed: () =>
                                  Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CheckinWizard(
                                    state: state,
                                    editIndex: i,
                                    initial: entries[i],
                                  ),
                                ),
                              ),
                              child: Text(t('edit', lang),
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800)),
                            ),
                            const SizedBox(width: 12),
                            OutlinedButton(
                              onPressed: () =>
                                  _confirmDelete(context, entries[i], i),
                              child: Text(t('delete', lang),
                                  style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, LogEntry entry, int index) async {
    final lang = state.lang;
    final ar = lang == 'ar';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(ar ? 'حذف هذا اليوم؟' : 'Delete this day?'),
        content: Text(readableDate(entry.date, lang)),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(t('cancel', lang))),
          FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(t('delete', lang))),
        ],
      ),
    );
    if (ok != true) return;
    await state.removeEntry(index);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('deleted', lang)),
        action: SnackBarAction(
          label: t('undo', lang),
          onPressed: () => state.addEntry(entry),
        ),
      ),
    );
  }

  String _describe(LogEntry entry, String lang) {
    final parts = <String>[];
    for (final field in spec.logFields) {
      final value = entry.values[field.key];
      if (value == null || '$value'.isEmpty) continue;
      var text = '$value';
      if (field.kind == FieldKind.choice) {
        for (final c in field.choices) {
          if (c.value == text) text = c.label(lang);
        }
      }
      parts.add('${field.label(lang)}: ${lat(text)}');
    }
    if (entry.note.isNotEmpty) parts.add(entry.note);
    return parts.join('  ·  ');
  }
}

class _CalendarHeatmap extends StatelessWidget {
  const _CalendarHeatmap({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final now = clock.now();
    final byDay = <String, LogEntry>{
      for (final e in state.entries)
        '${e.date.year}-${e.date.month}-${e.date.day}': e,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ar ? 'آخر 28 يوماً' : 'Last 28 days',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(
              ar
                  ? 'كل مربع يوم. اللون الأقوى يعني هبات أكثر.'
                  : 'Each square is a day. Stronger color means more flushes.',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (var i = 27; i >= 0; i--)
                  Builder(builder: (context) {
                    final day = DateTime(now.year, now.month, now.day)
                        .subtract(Duration(days: i));
                    final entry =
                        byDay['${day.year}-${day.month}-${day.day}'];
                    final flushes =
                        (entry?.values['flushes'] as num?)?.toDouble() ?? 0;
                    final intensity =
                        entry == null ? 0.0 : (flushes / 12).clamp(0.15, 1.0);
                    return Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: entry == null
                            ? const Color(0xFFE8E2DC)
                            : const Color(0xFFD96C47)
                                .withValues(alpha: intensity),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        lat(day.day),
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: intensity > 0.55
                              ? Colors.white
                              : const Color(0xFF4A3428),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomSymptoms extends StatelessWidget {
  const _CustomSymptoms({required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ar ? 'أعراضك الخاصة' : 'Your own symptoms',
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Text(
              ar
                  ? 'أضيفي أي عرض يهمك. يمكنك حذفه في أي وقت.'
                  : 'Add any symptom that matters to you. Delete it any time.',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 10),
            for (final name in state.customSymptoms)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline,
                        color: Color(0xFF0E7C7B)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: Text(name,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w700))),
                    TextButton(
                      onPressed: () => state.removeCustomSymptom(name),
                      child: Text(t('delete', lang)),
                    ),
                  ],
                ),
              ),
            FilledButton.tonalIcon(
              onPressed: () async {
                final controller = TextEditingController();
                final name = await showDialog<String>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(ar ? 'عرض جديد' : 'New symptom'),
                    content: TextField(
                      controller: controller,
                      autofocus: true,
                      style: const TextStyle(fontSize: 19),
                      decoration: InputDecoration(
                          hintText: ar ? 'مثال: حكة جلد' : 'Example: itchy skin'),
                    ),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(t('cancel', lang))),
                      FilledButton(
                          onPressed: () =>
                              Navigator.of(context).pop(controller.text),
                          child: Text(t('save', lang))),
                    ],
                  ),
                );
                if (name != null) await state.addCustomSymptom(name);
              },
              icon: const Icon(Icons.add),
              label: Text(ar ? 'أضيفي عرضاً' : 'Add a symptom',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      ),
    );
  }
}
