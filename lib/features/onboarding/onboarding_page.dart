import 'package:material_ui/material_ui.dart';

import '../../core/state/app_state.dart';
import '../../core/widgets/color_blocks.dart';
import '../../data/app_spec.dart';

/// Step-by-step onboarding: one question per page, big choices,
/// progress, back/next/skip. Language, welcome, period status,
/// main concern, privacy, disclaimer. Paywall follows once, in app.dart.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key, required this.state, required this.onDone});
  final AppState state;
  final VoidCallback onDone;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int _step = 0;
  String _period = 'irregular';
  String _concern = 'flushes';
  static const _total = 6;

  String get lang => widget.state.lang;
  bool get ar => lang == 'ar';

  Future<void> _next() async {
    if (_step < _total - 1) {
      setState(() => _step++);
      return;
    }
    await widget.state.setFlag('period_status', _period);
    await widget.state.setFlag('main_concern', _concern);
    await widget.state.completeOnboarding();
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final titles = ar
        ? [
            'اختاري لغتك',
            'أهلاً بك',
            'كيف دورتك الآن؟',
            'ما أكثر ما يزعجك؟',
            'بياناتك تبقى عندك',
            'تنبيه مهم',
          ]
        : [
            'Choose your language',
            'Welcome',
            'How are your periods now?',
            'What bothers you most?',
            'Your data stays with you',
            'Important note',
          ];
    return WizardScaffold(
      lang: lang,
      step: _step,
      total: _total,
      title: titles[_step],
      onBack: _step == 0 ? null : () => setState(() => _step--),
      onSkip: _step >= 2 && _step <= 3
          ? () => setState(() => _step++)
          : null,
      onNext: _next,
      nextLabel: _step == _total - 1
          ? (ar ? 'فهمت، ابدئي' : 'I understand, start')
          : null,
      child: switch (_step) {
        0 => Column(
            children: [
              BigChoice(
                label: 'العربية',
                icon: Icons.language,
                color: const Color(0xFF0E7C7B),
                selected: ar,
                onTap: () => widget.state.setLocale('ar'),
              ),
              BigChoice(
                label: 'English',
                icon: Icons.language,
                color: const Color(0xFFD96C47),
                selected: !ar,
                onTap: () => widget.state.setLocale('en'),
              ),
            ],
          ),
        1 => Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.asset('assets/images/hero.webp',
                    height: 230,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const TopicArt(
                        color: Color(0xFFD96C47), icon: Icons.wb_sunny)),
              ),
              const SizedBox(height: 18),
              ColorBlock(
                title: ar ? 'سجّلي في دقيقة' : 'Log in one minute',
                body: ar
                    ? 'كل يوم سؤال واحد في كل صفحة. أزرار كبيرة. بلا تعقيد.'
                    : 'Each day, one question per page. Big buttons. No fuss.',
                color: const Color(0xFFD96C47),
                icon: Icons.edit_note,
              ),
              ColorBlock(
                title: ar ? 'اعرفي النمط' : 'See your pattern',
                body: ar
                    ? 'رسومات واضحة تريك ما يتحسن وما يسوء، أسبوعاً بعد أسبوع.'
                    : 'Clear charts show what improves and what worsens, week by week.',
                color: const Color(0xFF0E7C7B),
                icon: Icons.show_chart,
              ),
              ColorBlock(
                title: ar ? 'صفحة لطبيبك' : 'One page for your doctor',
                body: ar
                    ? 'سجلك مرتب في صفحة واحدة. لا تعتمدي على الذاكرة في الموعد.'
                    : 'Your record on one clear page. No relying on memory at the visit.',
                color: const Color(0xFF8A4B7A),
                icon: Icons.assignment_outlined,
              ),
            ],
          ),
        2 => Column(
            children: [
              for (final (value, en, arLabel, icon, color) in [
                ('regular', 'Still regular', 'ما زالت منتظمة',
                    Icons.calendar_month, const Color(0xFF0E7C7B)),
                ('irregular', 'Irregular / changing', 'غير منتظمة / تتغير',
                    Icons.swap_horiz, const Color(0xFFD96C47)),
                ('stopped', 'Stopped 12 months or more',
                    'توقفت 12 شهراً أو أكثر', Icons.check_circle_outline,
                    const Color(0xFF8A4B7A)),
                ('surgery', 'Surgery / hysterectomy', 'عملية / استئصال رحم',
                    Icons.healing_outlined, const Color(0xFF3E6FB0)),
                ('skip', 'Prefer not to say', 'أفضّل عدم القول',
                    Icons.lock_outline, const Color(0xFF6B7A6F)),
              ])
                BigChoice(
                  label: ar ? arLabel : en,
                  icon: icon,
                  color: color,
                  selected: _period == value,
                  onTap: () => setState(() => _period = value),
                ),
            ],
          ),
        3 => Column(
            children: [
              for (final (value, en, arLabel, icon, color) in [
                ('flushes', 'Hot flushes', 'الهبات الساخنة',
                    Icons.thermostat, const Color(0xFFD96C47)),
                ('sleep', 'Sleep', 'النوم', Icons.bedtime_outlined,
                    const Color(0xFF3E6FB0)),
                ('mood', 'Mood and anxiety', 'المزاج والقلق',
                    Icons.favorite_outline, const Color(0xFF8A4B7A)),
                ('brain', 'Memory and focus', 'الذاكرة والتركيز',
                    Icons.psychology_outlined, const Color(0xFF0E7C7B)),
                ('body', 'Joints, weight, skin', 'المفاصل والوزن والجلد',
                    Icons.accessibility_new, const Color(0xFFB7791F)),
              ])
                BigChoice(
                  label: ar ? arLabel : en,
                  icon: icon,
                  color: color,
                  selected: _concern == value,
                  onTap: () => setState(() => _concern = value),
                ),
            ],
          ),
        4 => Column(
            children: [
              const TopicArt(
                  color: Color(0xFF0E7C7B), icon: Icons.lock_outline),
              const SizedBox(height: 18),
              ColorBlock(
                title: ar ? 'على هاتفك فقط' : 'On your phone only',
                body: ar
                    ? 'لا حساب. لا سحابة. تسجيلاتك لا تغادر هذا الهاتف.'
                    : 'No account. No cloud. Your entries never leave this phone.',
                color: const Color(0xFF0E7C7B),
                icon: Icons.phone_android,
              ),
              ColorBlock(
                title: ar ? 'أنت تتحكمين' : 'You are in control',
                body: ar
                    ? 'عدّلي أو احذفي أي تسجيل. صدّري بياناتك أو امسحيها كلها في أي وقت.'
                    : 'Edit or delete any entry. Export your data or erase it all, any time.',
                color: const Color(0xFF8A4B7A),
                icon: Icons.tune,
              ),
            ],
          ),
        _ => Column(
            children: [
              ColorBlock(
                title: ar ? 'تتبع وتعلّم فقط' : 'Tracking and learning only',
                body: spec.disclaimer(lang),
                color: const Color(0xFFB3261E),
                icon: Icons.health_and_safety_outlined,
              ),
              ColorBlock(
                title: ar ? 'متى تطلبين المساعدة' : 'When to get help',
                body: ar
                    ? 'نزيف بعد 12 شهراً بلا دورة يحتاج تقييماً طبياً. القائمة الكاملة داخل التطبيق.'
                    : 'Bleeding after 12 months without a period needs medical assessment. The full list is inside the app.',
                color: const Color(0xFFD96C47),
                icon: Icons.warning_amber_outlined,
              ),
            ],
          ),
      },
    );
  }
}
