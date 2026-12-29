import 'package:material_ui/material_ui.dart';
import '../../core/layout.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/monetize/billing.dart';
import '../../core/monetize/native_ad_card.dart';
import '../../core/monetize/paywall.dart';
import '../../core/monetize/rewarded_ad.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../data/app_spec.dart';
import '../../data/rich_content.dart';
import '../guide/guide_page.dart';

IconData iconFor(String name) => switch (name) {
      'whatshot' => Icons.whatshot,
      'nightlight' => Icons.nightlight_outlined,
      'bedtime' => Icons.bedtime_outlined,
      'favorite' => Icons.favorite_outline,
      'psychology' => Icons.psychology_outlined,
      'calendar' => Icons.calendar_month,
      'bone' => Icons.accessibility_new,
      'heart' => Icons.monitor_heart_outlined,
      'scale' => Icons.monitor_weight_outlined,
      'spa' => Icons.spa_outlined,
      'bolt' => Icons.bolt_outlined,
      'assignment' => Icons.assignment_outlined,
      'checklist' => Icons.checklist,
      'help' => Icons.help_outline,
      'sun' => Icons.wb_sunny_outlined,
      _ => Icons.menu_book_outlined,
    };

int get richTopicTotal =>
    richCategories.fold(0, (sum, c) => sum + c.topics.length);
int get richFreeTotal =>
    richCategories.fold(0, (sum, c) => sum + c.freeTopicCount);

/// Rich library: colored category blocks, search, doctor questions,
/// FAQs/myths, checklists, daily habits, plus the original guide.
/// Free portion generous; locked topics open with Pro or one rewarded
/// ad for 7 days (entry visible before exhaustion).
class LibraryPage extends StatefulWidget {
  const LibraryPage({super.key, required this.state});
  final AppState state;

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final lang = widget.state.lang;
    final ar = lang == 'ar';
    final q = _query.toLowerCase();
    bool matches(String en, String arText) =>
        q.isEmpty || en.toLowerCase().contains(q) || arText.contains(_query);
    final categories = richCategories
        .where((c) =>
            matches(c.titleEn, c.titleAr) ||
            c.topics.any((t) => matches(t.titleEn, t.titleAr)))
        .toList();
    return Scaffold(
      appBar: AppBar(
          title: Text(t('library', lang),
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          TopicArt(
              color: const Color(0xFF8A4B7A),
              icon: Icons.menu_book_outlined,
              height: 120),
          const SizedBox(height: 14),
          Text(
            ar
                ? '${lat(richTopicTotal)} موضوعاً في ${lat(richCategories.length)} قسماً، و${lat(richFreeTotal)} موضوعاً مفتوحاً مجاناً'
                : '${lat(richTopicTotal)} topics in ${lat(richCategories.length)} sections, ${lat(richFreeTotal)} open free',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(ar ? richDisclaimerAr : richDisclaimerEn,
              style: const TextStyle(fontSize: 15, height: 1.5)),
          const SizedBox(height: 14),
          TextField(
            decoration: InputDecoration(
              hintText: t('search', lang),
              prefixIcon: const Icon(Icons.search),
            ),
            style: const TextStyle(fontSize: 18),
            onChanged: (v) => setState(() => _query = v.trim()),
          ),
          const SizedBox(height: 16),
          for (var i = 0; i < categories.length; i++) ...[
            _CategoryCard(state: widget.state, category: categories[i]),
            if (i == 2) NativeAdCard(lang: lang),
          ],
          const SizedBox(height: 8),
          _hubTile(
            context,
            icon: Icons.assignment_outlined,
            color: const Color(0xFF3E6FB0),
            title: ar ? 'أسئلة للطبيب' : 'Questions for your doctor',
            subtitle: ar
                ? '${lat(doctorQuestions.length)} سؤالاً جاهزاً للموعد'
                : '${lat(doctorQuestions.length)} ready questions for the visit',
            page: DoctorQuestionsPage(state: widget.state),
          ),
          _hubTile(
            context,
            icon: Icons.help_outline,
            color: const Color(0xFFB7791F),
            title: ar ? 'أسئلة وخرافات' : 'Questions and myths',
            subtitle: ar
                ? '${lat(richFaqs.length)} إجابة بكلمات بسيطة'
                : '${lat(richFaqs.length)} answers in plain words',
            page: FaqPage(state: widget.state),
          ),
          _hubTile(
            context,
            icon: Icons.checklist,
            color: const Color(0xFF0E7C7B),
            title: ar ? 'قوائم خطوة خطوة' : 'Step-by-step checklists',
            subtitle: ar
                ? '${lat(richChecklists.length)} قائمة عملية'
                : '${lat(richChecklists.length)} practical lists',
            page: ChecklistsPage(state: widget.state),
          ),
          _hubTile(
            context,
            icon: Icons.wb_sunny_outlined,
            color: const Color(0xFFD96C47),
            title: ar ? 'عادات يومية صغيرة' : 'Small daily habits',
            subtitle: ar
                ? '${lat(habitCards.length)} بطاقة عادة'
                : '${lat(habitCards.length)} habit cards',
            page: HabitsPage(state: widget.state),
          ),
          _hubTile(
            context,
            icon: Icons.menu_book_outlined,
            color: const Color(0xFF8A5A44),
            title: ar ? 'الدليل الأصلي' : 'The original guide',
            subtitle: ar
                ? '${lat(spec.sections.length)} قسماً و${lat(spec.itemCount)} عنصراً'
                : '${lat(spec.sections.length)} sections, ${lat(spec.itemCount)} items',
            page: GuidePage(state: widget.state),
          ),
        ],
      ),
    );
  }

  Widget _hubTile(
    BuildContext context, {
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required Widget page,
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
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 16)),
        trailing: const Icon(Icons.chevron_right, size: 30),
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => page)),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.state, required this.category});
  final AppState state;
  final RichCategory category;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final color = Color(category.colorValue);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) =>
                CategoryPage(state: state, category: category))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(iconFor(category.iconName), color: color, size: 34),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ar ? category.titleAr : category.titleEn,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Text(ar ? category.subtitleAr : category.subtitleEn,
                        style: const TextStyle(fontSize: 15, height: 1.4)),
                    const SizedBox(height: 6),
                    Text(
                      ar
                          ? '${lat(category.topicCount)} مواضيع · ${lat(category.freeTopicCount)} مفتوحة'
                          : '${lat(category.topicCount)} topics · ${lat(category.freeTopicCount)} open',
                      style: TextStyle(
                          fontWeight: FontWeight.w800, color: color),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 30),
            ],
          ),
        ),
      ),
    );
  }
}

class CategoryPage extends StatelessWidget {
  const CategoryPage({super.key, required this.state, required this.category});
  final AppState state;
  final RichCategory category;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final color = Color(category.colorValue);
    return Scaffold(
      appBar: AppBar(
          title: Text(ar ? category.titleAr : category.titleEn,
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: AnimatedBuilder(
        animation: Listenable.merge([state, Billing.isPro]),
        builder: (context, _) => FillListView(
          fillHeight: false,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          children: [
            TopicArt(color: color, icon: iconFor(category.iconName)),
            const SizedBox(height: 16),
            for (final topic in category.topics)
              _TopicTile(state: state, category: category, topic: topic),
          ],
        ),
      ),
    );
  }
}

bool topicUnlocked(AppState state, RichTopic topic) =>
    topic.isFree || Billing.isPro.value || state.isRewardUnlocked(topic.id);

class _TopicTile extends StatelessWidget {
  const _TopicTile(
      {required this.state, required this.category, required this.topic});
  final AppState state;
  final RichCategory category;
  final RichTopic topic;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final unlocked = topicUnlocked(state, topic);
    final color = Color(category.colorValue);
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
                  child: Text(ar ? topic.titleAr : topic.titleEn,
                      style: const TextStyle(
                          fontSize: 19, fontWeight: FontWeight.w900)),
                ),
                Icon(unlocked ? Icons.lock_open : Icons.lock,
                    color: unlocked ? const Color(0xFF0E7C7B) : color),
              ],
            ),
            const SizedBox(height: 6),
            Text(ar ? topic.summaryAr : topic.summaryEn,
                style: const TextStyle(fontSize: 16, height: 1.5)),
            const SizedBox(height: 6),
            Text(
                ar
                    ? '${lat(topic.minutes)} دقائق قراءة'
                    : '${lat(topic.minutes)} min read',
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            if (unlocked)
              FilledButton(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => TopicPage(
                        state: state, category: category, topic: topic))),
                child: Text(ar ? 'اقرئي' : 'Read',
                    style: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w800)),
              )
            else ...[
              FilledButton.tonalIcon(
                onPressed: () async {
                  final ok = await RewardedAds.show();
                  if (!context.mounted) return;
                  if (ok) {
                    await state.rewardUnlock(topic.id);
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(t('reward_failed', lang))));
                  }
                },
                icon: const Icon(Icons.play_circle_outline),
                label: Text(t('watch_unlock', lang),
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => showPaywall(context, lang: lang),
                child: Text(t('pro_open', lang)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class TopicPage extends StatelessWidget {
  const TopicPage(
      {super.key,
      required this.state,
      required this.category,
      required this.topic});
  final AppState state;
  final RichCategory category;
  final RichTopic topic;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final color = Color(category.colorValue);
    return Scaffold(
      appBar: AppBar(
          title: Text(ar ? category.titleAr : category.titleEn,
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          TopicArt(color: color, icon: iconFor(category.iconName)),
          const SizedBox(height: 16),
          Text(ar ? topic.titleAr : topic.titleEn,
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w900, height: 1.25)),
          const SizedBox(height: 8),
          Text(ar ? topic.summaryAr : topic.summaryEn,
              style: const TextStyle(fontSize: 18, height: 1.5)),
          const SizedBox(height: 18),
          for (final block in topic.blocks)
            ColorBlock(
              title: ar ? block.titleAr : block.titleEn,
              body: ar ? block.bodyAr : block.bodyEn,
              color: Color(block.colorValue),
              icon: switch (block.kind) {
                'helps' => Icons.spa_outlined,
                'track' => Icons.edit_note,
                'doctor' => Icons.health_and_safety_outlined,
                _ => Icons.lightbulb_outline,
              },
            ),
          TextButton.icon(
            onPressed: () => launchUrl(Uri.parse(topic.sourceUrl),
                mode: LaunchMode.externalApplication),
            icon: const Icon(Icons.open_in_new),
            label: Text(ar ? 'المصدر الرسمي' : topic.sourceLabel),
          ),
        ],
      ),
    );
  }
}

class DoctorQuestionsPage extends StatelessWidget {
  const DoctorQuestionsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(ar ? 'أسئلة للطبيب' : 'Questions for your doctor',
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('assets/images/doctor.webp',
                height: 190,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const TopicArt(
                    color: Color(0xFF3E6FB0),
                    icon: Icons.assignment_outlined)),
          ),
          const SizedBox(height: 16),
          for (final q in doctorQuestions)
            ColorBlock(
              title: ar ? q.questionAr : q.questionEn,
              body:
                  '${ar ? q.groupAr : q.groupEn} · ${ar ? q.whyAr : q.whyEn}',
              color: const Color(0xFF3E6FB0),
              icon: Icons.help_outline,
            ),
        ],
      ),
    );
  }
}

class FaqPage extends StatelessWidget {
  const FaqPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(ar ? 'أسئلة وخرافات' : 'Questions and myths',
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          for (final f in richFaqs)
            ColorBlock(
              title:
                  '${f.isMyth ? (ar ? 'خرافة: ' : 'Myth: ') : ''}${ar ? f.questionAr : f.questionEn}',
              body: ar ? f.answerAr : f.answerEn,
              color: f.isMyth
                  ? const Color(0xFFB7791F)
                  : const Color(0xFF0E7C7B),
              icon: f.isMyth ? Icons.auto_fix_off : Icons.lightbulb_outline,
            ),
        ],
      ),
    );
  }
}

class ChecklistsPage extends StatelessWidget {
  const ChecklistsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(ar ? 'قوائم خطوة خطوة' : 'Step-by-step checklists',
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          for (final list in richChecklists)
            Card(
              margin: const EdgeInsets.only(bottom: 14),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        CircleAvatar(
                          backgroundColor: Color(list.colorValue),
                          child: Icon(iconFor(list.iconName),
                              color: Colors.white),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(ar ? list.titleAr : list.titleEn,
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(ar ? list.introAr : list.introEn,
                        style: const TextStyle(fontSize: 16, height: 1.5)),
                    const SizedBox(height: 12),
                    for (var i = 0;
                        i < (ar ? list.stepsAr : list.stepsEn).length;
                        i++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: Color(list.colorValue),
                              child: Text(lat(i + 1),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900)),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                  (ar ? list.stepsAr : list.stepsEn)[i],
                                  style: const TextStyle(
                                      fontSize: 17, height: 1.45)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key, required this.state});
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    return Scaffold(
      appBar: AppBar(
          title: Text(ar ? 'عادات يومية صغيرة' : 'Small daily habits',
              style: const TextStyle(fontWeight: FontWeight.w900))),
      body: FillListView(
          fillHeight: false,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          for (final habit in habitCards)
            ColorBlock(
              title: ar ? habit.titleAr : habit.titleEn,
              body:
                  '${ar ? habit.bodyAr : habit.bodyEn}\n${ar ? habit.whenAr : habit.whenEn} · ${lat(habit.minutes)} ${ar ? 'دقائق' : 'min'}',
              color: Color(habit.colorValue),
              icon: iconFor(habit.iconName),
            ),
        ],
      ),
    );
  }
}
