import 'package:material_ui/material_ui.dart';

import '../../spec.dart';

/// The one theme every app in the fleet builds from.
///
/// No style here is a bare `TextStyle(...)`: a style built from nothing has no
/// font family and no fallback chain, so a device whose default font cannot
/// draw Arabic shows empty boxes where the labels should be. Each style is
/// derived from the base text theme, which keeps the platform's own family and
/// adds named Arabic families to the fallback chain.
ThemeData buildTheme(AppSpec spec) {
  final scheme = ColorScheme.fromSeed(
    seedColor: spec.seedColor,
    brightness: Brightness.light,
  );
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final text = base.textTheme
      .copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontSize: 26,
          fontWeight: FontWeight.w900,
          height: 1.3,
        ),
        titleLarge: base.textTheme.titleLarge?.copyWith(
          fontSize: 23,
          fontWeight: FontWeight.w900,
          height: 1.3,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          height: 1.35,
        ),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(
          fontSize: 18,
          height: 1.5,
        ),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(
          fontSize: 16,
          height: 1.5,
        ),
      )
      .apply(fontFamilyFallback: const ['Noto Sans Arabic', 'Noto Naskh Arabic']);

  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xFFFFF8F2),
    textTheme: text,
    cardTheme: CardThemeData(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(56),
        // Derived, not built: the button label keeps the same family and the
        // same Arabic fallback as the rest of the screen.
        textStyle: text.labelLarge?.copyWith(
          fontSize: 18,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      labelTextStyle: WidgetStateProperty.all(
        text.labelMedium?.copyWith(fontSize: 13, fontWeight: FontWeight.w800),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: const Color(0xFFFFF8F2),
      foregroundColor: scheme.onSurface,
      elevation: 0,
      titleTextStyle: text.titleLarge,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
