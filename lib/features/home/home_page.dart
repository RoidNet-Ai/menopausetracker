import 'package:clock/clock.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/double_back_exit.dart';
import '../../core/layout.dart';
import '../../core/l10n/arabic_counts.dart';
import '../../core/l10n/digits.dart';
import '../../core/l10n/strings.dart';
import '../../core/monetize/ad_banner.dart';
import '../../core/monetize/billing.dart';
import '../../core/monetize/native_ad_card.dart';
import '../../core/monetize/paywall.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../data/app_spec.dart';
import '../../data/rich_content.dart';
import '../insights/insights_page.dart';
import '../library/library_page.dart';
import '../log/checkin_wizard.dart';
import '../log/log_page.dart';
import '../program/program_page.dart';
import '../settings/settings_page.dart';

/// App shell: slim bottom bar, banner fully above it (collapses when
/// unfilled or Pro). Home is warm and visual: hero image, one big
/// check-in action, colored blocks, library categories, red flags.
class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.state, this.openMedicines, this.openSound});
  final AppState state;
  final Future<void> Function(BuildContext)? openMedicines;
  final void Function(BuildContext)? openSound;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;
  final DoubleBackExit _doubleBack = DoubleBackExit();

  /// Usual double-back exit: back from another tab returns home first;
  /// on home the first press shows a notice and stays, a second press
  /// within 2 seconds exits. Inner routes (wizard, topics, paywall
  /// sheets) sit above this shell, so their back stays normal.
  void _onBack() {
    if (_tab != 0) {
      _doubleBack.reset();
      setState(() => _tab = 0);
      return;
    }
    if (_doubleBack.registerPress(clock.now())) {
      SystemNavigator.pop();
      return;
    }
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(t('press_back_again_exit', widget.state.lang)),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final lang = state.lang;
    final pages = [
      _HomeTab(state: state, goTab: (i) => setState(() => _tab = i)),
      LogPage(state: state),
      LibraryPage(state: state),
      InsightsPage(state: state),
      SettingsPage(state: state),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack();
      },
      child: Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AdBanner(),
          NavigationBar(
            height: 64,
            selectedIndex: _tab,
            onDestinationSelected: (i) {
              _doubleBack.reset();
              setState(() => _tab = i);
            },
            destinations: [
              NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: t('home', lang)),
              NavigationDestination(
                  icon: const Icon(Icons.edit_note_outlined),
                  selectedIcon: const Icon(Icons.edit_note),
                  label: t('log', lang)),
              NavigationDestination(
                  icon: const Icon(Icons.menu_book_outlined),
                  selectedIcon: const Icon(Icons.menu_book),
                  label: t('library', lang)),
              NavigationDestination(
                  icon: const Icon(Icons.show_chart),
                  label: t('insights', lang)),
              NavigationDestination(
                  icon: const Icon(Icons.settings_outlined),
                  selectedIcon: const Icon(Icons.settings),
                  label: t('settings', lang)),
            ],
          ),
        ],
      ),
      ),
    );
  }
}

class _HomeTab extends StatelessWidget {
  const _HomeTab({required this.state, required this.goTab});
  final AppState state;
  final void Function(int) goTab;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final ar = lang == 'ar';
    final now = clock.now();
    final today = DateTime(now.year, now.month, now.day);
    final loggedToday = state.entries.any((e) =>
        DateTime(e.date.year, e.date.month, e.date.day) == today);
    final streak = _streak(state.entries, today);
    return Scaffold(
      appBar: AppBar(
        title: Text(spec.name(lang),
            style: const TextStyle(fontWeight: FontWeight.w900),
            maxLines: 2),
      ),
      body: AnimatedBuilder(
        animation: Listenable.merge([state, Billing.isPro]),
        builder: (context, _) {
          // Tablet: two panes side by side instead of one stretched
          // column ending halfway down the screen. Phone: the same
          // children in the same order in one ListView (TwoPane).
          final left = <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: Stack(
                children: [
                  Image.asset('assets/images/hero.webp',
                      height: isTwoPaneWidth(context) ? 320 : 230,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => TopicArt(
                          color: Color(0xFFD96C47),
                          icon: Icons.wb_sunny_outlined,
                          height: isTwoPaneWidth(context) ? 320 : 230)),
                  PositionedDirectional(
                    start: 18,
                    bottom: 16,
                    end: 18,
                    child: Text(
                      ar
                          ? 'يومك أوضح، خطوة خطوة'
                          : 'Your days, clearer step by step',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        height: 1.25,
                        shadows: [Shadow(blurRadius: 10, color: Colors.black54)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('home_checkin'),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => CheckinWizard(state: state))),
              style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(64)),
              icon: const Icon(Icons.edit_note, size: 28),
              label: Text(
                loggedToday
                    ? (ar ? 'سجلتِ اليوم. عدّلي أو أضيفي' : 'Logged today. Edit or add')
                    : t('start_checkin', lang),
                style:
                    const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
              ),
            ),
            const SizedBox(height: 8),
            Text(t('checkin_sub', lang),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ColorBlock(
                      margin: EdgeInsets.zero,
                      stacked: true,
                      title: ar
                          ? arabicStreakDays(streak)
                          : (streak == 1
                              ? '1 day streak'
                              : '${lat(streak)} day streak'),
                      body: ar
                          ? 'تسجيل قصير كل يوم يصنع الصورة.'
                          : 'A short log each day builds the picture.',
                      color: const Color(0xFFD96C47),
                      icon: Icons.local_fire_department_outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ColorBlock(
                      margin: EdgeInsets.zero,
                      stacked: true,
                      title: ar
                          ? arabicLoggedDays(state.entries.length)
                          : (state.entries.length == 1
                              ? '1 day logged'
                              : '${lat(state.entries.length)} days logged'),
                      body: ar
                          ? 'بياناتك على جهازك فقط.'
                          : 'Your data stays on your phone.',
                      color: const Color(0xFF0E7C7B),
                      icon: Icons.lock_outline,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (!Billing.isPro.value)
              Card(
                color: const Color(0xFF8A4B7A),
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(spec.proHeadline(lang),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text(t('pro_body', lang),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16, height: 1.5)),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => showPaywall(context, lang: lang),
                        style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF8A4B7A)),
                        child: Text(t('pro_open', lang),
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900)),
                      ),
                    ],
                  ),
                ),
              ),
          ];
          final right = <Widget>[
            Text(ar ? 'من المكتبة' : 'From the library',
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            if (isTwoPaneWidth(context))
              CardGrid(
                minItemWidth: 170,
                gap: 12,
                children: [
                  for (final c in richCategories)
                    SizedBox(
                        height: 150, child: _categoryCard(context, c, ar)),
                ],
              )
            else
              SizedBox(
                height: 150,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: richCategories.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => SizedBox(
                      width: 170,
                      child: _categoryCard(context, richCategories[i], ar)),
                ),
              ),
            const SizedBox(height: 8),
            NativeAdCard(lang: lang),
            ColorBlock(
              title: t('red_flags', lang),
              body: spec.redFlags.isEmpty
                  ? ''
                  : (ar
                      ? '${spec.redFlags.first.titleAr}. ${spec.redFlags.first.bodyAr}'
                      : '${spec.redFlags.first.titleEn}. ${spec.redFlags.first.bodyEn}'),
              color: const Color(0xFFA63D40),
              icon: Icons.health_and_safety_outlined,
            ),
            FilledButton.tonalIcon(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => ProgramPage(state: state))),
              style:
                  FilledButton.styleFrom(minimumSize: const Size.fromHeight(56)),
              icon: const Icon(Icons.calendar_month),
              label: Text(
                  ar
                      ? 'برنامج ${lat(spec.weeks.length)} أسابيع'
                      : '${lat(spec.weeks.length)}-week programme',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
            ),
          ];
          return TwoPane(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            left: left,
            right: right,
            fillHeight: false,
            phoneChildren: [...left, const SizedBox(height: 16), ...right],
          );
        },
      ),
    );
  }

  Widget _categoryCard(BuildContext context, RichCategory c, bool ar) {
    final color = Color(c.colorValue);
    return Card(
      color: color.withValues(alpha: 0.14),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => CategoryPage(state: state, category: c))),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(iconFor(c.iconName), color: color, size: 36),
              const Spacer(),
              Text(ar ? c.titleAr : c.titleEn,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900),
                  maxLines: 2),
              Text(
                  ar
                      ? '${lat(c.freeTopicCount)} مفتوحة'
                      : '${lat(c.freeTopicCount)} open',
                  style:
                      TextStyle(color: color, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }

  int _streak(List<LogEntry> entries, DateTime today) {
    final days = entries
        .map((e) => DateTime(e.date.year, e.date.month, e.date.day))
        .toSet();
    var streak = 0;
    var day = today;
    if (!days.contains(day)) day = day.subtract(const Duration(days: 1));
    while (days.contains(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
