import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../layout.dart';
import '../l10n/digits.dart';

/// One idea per colored block. Long text is never a wall: titled,
/// icon-led, generously spaced, accessible contrast.
class ColorBlock extends StatelessWidget {
  const ColorBlock({
    super.key,
    required this.title,
    required this.body,
    required this.color,
    required this.icon,
    this.margin = const EdgeInsets.only(bottom: 12),
    this.stacked = false,
  });

  final String title;
  final String body;
  final Color color;
  final IconData icon;
  final EdgeInsets margin;

  /// True in a narrow card (half the screen): icon on top, text full
  /// width. False: icon beside the text in a full-width block.
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final titleText = Text(title,
        maxLines: 2,
        style: const TextStyle(
            fontSize: 19, fontWeight: FontWeight.w900, height: 1.3));
    final bodyText =
        Text(body, style: const TextStyle(fontSize: 17, height: 1.55));
    return Container(
      margin: margin,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      // In a narrow card (half the screen) the icon circle beside the
      // text stole so much width that Arabic wrapped one word per line.
      // Stacked blocks put a small icon on top and give the title and
      // body the full card width. (No LayoutBuilder here: it cannot
      // answer intrinsic height, which equal-height card rows need.)
      child: stacked
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 20,
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white, size: 22),
                ),
                const SizedBox(height: 12),
                titleText,
                const SizedBox(height: 6),
                bodyText,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: color,
                  child: Icon(icon, color: Colors.white, size: 26),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      titleText,
                      const SizedBox(height: 6),
                      bodyText,
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

/// Programmatic illustration: layered waves, sun/moon disc and a big
/// topic icon. No plain empty headers anywhere.
class TopicArt extends StatelessWidget {
  const TopicArt({
    super.key,
    required this.color,
    required this.icon,
    this.height = 150,
  });

  final Color color;
  final IconData icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: CustomPaint(
          painter: _TopicArtPainter(color),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 54, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicArtPainter extends CustomPainter {
  _TopicArtPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          colors: [
            color.withValues(alpha: 0.95),
            const Color(0xFF8A4B7A),
            const Color(0xFF0E7C7B),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(rect),
    );
    // Sun disc.
    canvas.drawCircle(
      Offset(size.width * 0.82, size.height * 0.28),
      size.height * 0.42,
      Paint()..color = const Color(0xFFF6C177).withValues(alpha: 0.85),
    );
    // Layered waves.
    for (var layer = 0; layer < 3; layer++) {
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 8) {
        final y = size.height * (0.62 + layer * 0.13) +
            math.sin((x / size.width * math.pi * 2) + layer) *
                size.height *
                0.07;
        path.lineTo(x, y);
      }
      path
        ..lineTo(size.width, size.height)
        ..close();
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.16 + layer * 0.12),
      );
    }
    // Dots.
    final dot = Paint()..color = Colors.white.withValues(alpha: 0.7);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        Offset(size.width * ((i * 37 % 100) / 100),
            size.height * ((i * 53 % 70) / 100)),
        2.2,
        dot,
      );
    }
  }

  @override
  bool shouldRepaint(_TopicArtPainter old) => old.color != color;
}

/// Step-by-step scaffold: one question/step per page, progress,
/// back/next/skip, one clear primary action, large bold type.
class WizardScaffold extends StatelessWidget {
  const WizardScaffold({
    super.key,
    required this.lang,
    required this.step,
    required this.total,
    required this.title,
    required this.child,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.nextLabel,
    this.subtitle,
  });

  final String lang;
  final int step; // 0-based
  final int total;
  final String title;
  final String? subtitle;
  final Widget child;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final String? nextLabel;

  @override
  Widget build(BuildContext context) {
    final ar = lang == 'ar';
    // Android back inside a wizard steps back one page, exactly like
    // the on-screen back arrow; it never traps or exits the app.
    return PopScope(
      canPop: onBack == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) onBack?.call();
      },
      child: Scaffold(
      appBar: AppBar(
        leading: onBack == null
            ? null
            : IconButton(
                onPressed: onBack,
                icon: const Icon(Icons.arrow_back, size: 28),
                tooltip: ar ? 'رجوع' : 'Back',
              ),
        title: Text(
          ar
              ? 'الخطوة ${lat(step + 1)} من ${lat(total)}'
              : 'Step ${lat(step + 1)} of ${lat(total)}',
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          if (onSkip != null)
            TextButton(
              onPressed: onSkip,
              child: Text(ar ? 'تخطي' : 'Skip',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : (step + 1) / total,
                minHeight: 10,
              ),
            ),
          ),
          Expanded(
            child: FillListView(
              fillHeight: false,
              maxWidth: kTextMaxWidth,
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        height: 1.25)),
                if (subtitle != null) ...[
                  const SizedBox(height: 8),
                  Text(subtitle!,
                      style: const TextStyle(fontSize: 18, height: 1.5)),
                ],
                const SizedBox(height: 22),
                child,
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                key: const Key('wizard_next'),
                onPressed: onNext,
                style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(62)),
                child: Text(
                  nextLabel ?? (ar ? 'التالي' : 'Next'),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// Big tap choice, one per row.
class BigChoice extends StatelessWidget {
  const BigChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.color,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: selected ? c.withValues(alpha: 0.16) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? c : c.withValues(alpha: 0.35),
                width: selected ? 3 : 1.5),
          ),
          child: Row(
            children: [
              if (icon != null) ...[
                CircleAvatar(
                    backgroundColor: c,
                    child: Icon(icon, color: Colors.white)),
                const SizedBox(width: 14),
              ],
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 19, fontWeight: FontWeight.w800)),
              ),
              Icon(
                selected
                    ? Icons.check_circle
                    : Icons.radio_button_unchecked,
                size: 30,
                color: c,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 0-10 scale as big number chips with plain words at both ends.
class ScalePicker extends StatelessWidget {
  const ScalePicker({
    super.key,
    required this.value,
    required this.onChanged,
    required this.lang,
    this.min = 0,
    this.max = 10,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String lang;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final ar = lang == 'ar';
    return Column(
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          alignment: WrapAlignment.center,
          children: [
            for (var v = min; v <= max; v++)
              InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => onChanged(v),
                child: Container(
                  width: 58,
                  height: 62,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: v == value
                        ? Theme.of(context).colorScheme.primary
                        : Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: Theme.of(context).colorScheme.primary,
                        width: v == value ? 3 : 1.5),
                  ),
                  child: Text(
                    lat(v),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w900,
                      color: v == value
                          ? Colors.white
                          : Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(ar ? 'لا شيء' : 'None',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
            Text(ar ? 'شديد جداً' : 'Very strong',
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}
