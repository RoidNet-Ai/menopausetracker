import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';

/// The flush calendar: thirty days as a grid, shaded by how many flushes were
/// logged. A month at a glance is what an appointment needs. Only this app.
class SignatureSection extends StatelessWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final today = DateTime.now();
    final counts = <String, int>{};
    for (final entry in state.displayEntries) {
      final key = '${entry.date.year}-${entry.date.month}-${entry.date.day}';
      counts[key] = (counts[key] ?? 0) + ((entry.values['flushes'] as num?)?.toInt() ?? 0);
    }
    final scheme = Theme.of(context).colorScheme;
    final days = <DateTime>[];
    for (var i = 29; i >= 0; i--) {
      days.add(DateTime(today.year, today.month, today.day - i));
    }
    final maxCount = counts.values.isEmpty
        ? 1
        : counts.values.reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang == 'ar' ? 'تقويم الهبات، ثلاثون يوماً' : 'Flush calendar, thirty days',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 4,
          runSpacing: 4,
          children: [
            for (final day in days)
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  color: () {
                    final key = '${day.year}-${day.month}-${day.day}';
                    final count = counts[key] ?? 0;
                    if (count == 0) return scheme.surfaceContainerHighest;
                    final ratio = (count / maxCount).clamp(0.15, 1.0);
                    return scheme.primary.withValues(alpha: ratio);
                  }(),
                ),
                alignment: Alignment.center,
                child: Text(
                  lat(day.day),
                  style: TextStyle(
                    fontSize: 9,
                    color: (counts['${day.year}-${day.month}-${day.day}'] ?? 0) > 0
                        ? Colors.white
                        : scheme.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          lang == 'ar'
              ? 'أغمق يعني هبات أكثر. الأيام الفارغة تعني يوماً لم يُسجّل.'
              : 'Darker means more flushes. A blank square is a day with no entry.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
