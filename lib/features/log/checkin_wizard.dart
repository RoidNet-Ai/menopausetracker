import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/monetize/fullscreen_ads.dart';
import '../../core/rating.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../data/app_spec.dart';
import '../../spec.dart';

const _fieldMeta = <String, (IconData, Color, String, String)>{
  'flushes': (Icons.thermostat, Color(0xFFD96C47),
      'How many hot flushes today?', 'كم هبة ساخنة اليوم؟'),
  'sleep': (Icons.bedtime_outlined, Color(0xFF3E6FB0),
      'How was your sleep?', 'كيف كان نومك؟'),
  'mood': (Icons.favorite_outline, Color(0xFF8A4B7A),
      'How is your mood?', 'كيف مزاجك؟'),
  'joints': (Icons.accessibility_new, Color(0xFFB7791F),
      'Joint pain today?', 'ألم المفاصل اليوم؟'),
  'night_sweats': (Icons.nightlight_outlined, Color(0xFF5B5BD6),
      'Night sweats last night?', 'التعرق الليلي البارحة؟'),
  'anxiety': (Icons.spa_outlined, Color(0xFF0E7C7B),
      'Anxiety today?', 'القلق اليوم؟'),
  'brain_fog': (Icons.psychology_outlined, Color(0xFF7A5C2E),
      'Brain fog today?', 'ضباب الدماغ اليوم؟'),
  'energy': (Icons.bolt_outlined, Color(0xFFE07B24),
      'Your energy today?', 'طاقتك اليوم؟'),
  'period': (Icons.calendar_month, Color(0xFFC2437B),
      'Period today?', 'الدورة اليوم؟'),
  'note': (Icons.edit_note, Color(0xFF6B7A6F),
      'What set it off? (optional)', 'ما سببها؟ (اختياري)'),
};

/// Daily check-in, step by step: one symptom/question per page, big
/// tap choices, progress, back/next, skip where sensible, review page,
/// then save. Also used for editing an entry (values preserved).
class CheckinWizard extends StatefulWidget {
  const CheckinWizard({
    super.key,
    required this.state,
    this.editIndex,
    this.initial,
  });

  final AppState state;
  final int? editIndex;
  final LogEntry? initial;

  @override
  State<CheckinWizard> createState() => _CheckinWizardState();
}

class _CheckinWizardState extends State<CheckinWizard> {
  int _step = 0;
  late final Map<String, Object?> _values = {
    for (final field in spec.logFields)
      field.key: widget.initial?.values[field.key] ??
          (field.kind == FieldKind.choice
              ? (field.choices.isEmpty ? '' : field.choices.first.value)
              : field.kind == FieldKind.text
                  ? ''
                  : field.min),
  };
  late final TextEditingController _note =
      TextEditingController(text: widget.initial?.note ?? '');
  late final TextEditingController _trigger = TextEditingController(
      text: '${_values['note'] ?? ''}');

  int get _total => spec.logFields.length + 1; // + review page
  String get lang => widget.state.lang;
  bool get ar => lang == 'ar';

  @override
  void dispose() {
    _note.dispose();
    _trigger.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    _values['note'] = _trigger.text.trim();
    final entry = LogEntry(
      date: widget.initial?.date ?? clock.now(),
      values: Map<String, Object?>.from(_values),
      note: _note.text.trim(),
    );
    if (widget.editIndex != null) {
      await widget.state.updateEntry(widget.editIndex!, entry);
    } else {
      await widget.state.addEntry(entry);
    }
    if (!mounted) return;
    Navigator.of(context).pop(true);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(t('saved', lang))));
    // Natural break after a completed check-in (capped, Pro-free),
    // and a rating ask only at this value moment.
    FullscreenAds.maybeShowInterstitial();
    Rating.maybeAskAtValueMoment();
  }

  @override
  Widget build(BuildContext context) {
    if (_step == spec.logFields.length) {
      return WizardScaffold(
        lang: lang,
        step: _step,
        total: _total,
        title: t('review_answers', lang),
        subtitle: ar
            ? 'اضغطي حفظ. يمكنك التعديل لاحقاً في أي وقت.'
            : 'Tap save. You can edit later, any time.',
        onBack: () => setState(() => _step--),
        onNext: _save,
        nextLabel: t('save_entry', lang),
        child: Column(
          children: [
            for (final field in spec.logFields)
              ColorBlock(
                title: field.label(lang),
                body: _describeValue(field),
                color: _fieldMeta[field.key]?.$2 ?? const Color(0xFF0E7C7B),
                icon: _fieldMeta[field.key]?.$1 ?? Icons.check,
              ),
            TextField(
              controller: _note,
              minLines: 2,
              maxLines: 4,
              style: const TextStyle(fontSize: 18),
              decoration: InputDecoration(
                labelText: '${t('notes', lang)} (${t('optional', lang)})',
              ),
            ),
          ],
        ),
      );
    }

    final field = spec.logFields[_step];
    final meta = _fieldMeta[field.key];
    final color = meta?.$2 ?? const Color(0xFF0E7C7B);
    return WizardScaffold(
      lang: lang,
      step: _step,
      total: _total,
      title: meta == null ? field.label(lang) : (ar ? meta.$4 : meta.$3),
      subtitle: field.kind == FieldKind.scale
          ? (ar
              ? 'اختاري رقماً واحداً. 0 يعني لا شيء، و10 يعني شديد جداً.'
              : 'Pick one number. 0 means none, 10 means very strong.')
          : null,
      onBack: _step == 0
          ? () => Navigator.of(context).pop(false)
          : () => setState(() => _step--),
      onSkip: () => setState(() => _step++),
      onNext: () => setState(() => _step++),
      child: Column(
        children: [
          TopicArt(color: color, icon: meta?.$1 ?? Icons.edit_note),
          const SizedBox(height: 24),
          _input(field, color),
        ],
      ),
    );
  }

  String _describeValue(LogField field) {
    final value = field.key == 'note' ? _trigger.text : _values[field.key];
    if (value == null || '$value'.isEmpty) return ar ? '—' : '—';
    if (field.kind == FieldKind.choice) {
      for (final c in field.choices) {
        if (c.value == value) return c.label(lang);
      }
    }
    return lat(value);
  }

  Widget _input(LogField field, Color color) {
    switch (field.kind) {
      case FieldKind.scale:
        return ScalePicker(
          lang: lang,
          min: field.min,
          max: field.max,
          value: (_values[field.key] as num?)?.toInt() ?? field.min,
          onChanged: (v) => setState(() => _values[field.key] = v),
        );
      case FieldKind.number:
        final current = (_values[field.key] as num?)?.toInt() ?? field.min;
        return Column(
          children: [
            Text(lat(current),
                style: TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w900,
                    color: color)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _stepButton(Icons.remove, () {
                  setState(() => _values[field.key] =
                      (current - 1).clamp(field.min, field.max));
                }),
                const SizedBox(width: 18),
                _stepButton(Icons.add, () {
                  setState(() => _values[field.key] =
                      (current + 1).clamp(field.min, field.max));
                }),
              ],
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              children: [
                for (final v in [0, 2, 4, 6, 8, 10, 15, 20])
                  ChoiceChip(
                    label: Text(lat(v),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w800)),
                    selected: current == v,
                    onSelected: (_) =>
                        setState(() => _values[field.key] = v),
                  ),
              ],
            ),
          ],
        );
      case FieldKind.choice:
        return Column(
          children: [
            for (final choice in field.choices)
              BigChoice(
                label: choice.label(lang),
                color: color,
                selected: _values[field.key] == choice.value,
                onTap: () =>
                    setState(() => _values[field.key] = choice.value),
              ),
          ],
        );
      case FieldKind.text:
        return TextField(
          controller: _trigger,
          minLines: 2,
          maxLines: 4,
          style: const TextStyle(fontSize: 19),
          decoration: InputDecoration(
            hintText: ar
                ? 'مثال: قهوة، توتر، غرفة حارة…'
                : 'Example: coffee, stress, hot room…',
          ),
        );
    }
  }

  Widget _stepButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, color: Colors.white, size: 36),
      ),
    );
  }
}
