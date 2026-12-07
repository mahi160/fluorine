import 'package:material_ui/material_ui.dart';

import '../protocol/models.dart';

const fallbackTheme = FluorineTheme(
  name: 'kanagawa-wave',
  bg: '#16161d',
  surface: '#1f1f28',
  text: '#dcd7ba',
  muted: '#727169',
  accent: '#7e9cd8',
  success: '#98bb6c',
  warning: '#e6c384',
  error: '#e46876',
);

Color themeColor(String hex, String fallback) {
  final value = RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex) ? hex : fallback;
  return Color(0xff000000 | int.parse(value.substring(1), radix: 16));
}

Color contrastInk(Color fill) =>
    fill.computeLuminance() > .179 ? Colors.black : Colors.white;

ThemeData buildTheme(FluorineTheme theme) {
  final accent = themeColor(theme.accent, fallbackTheme.accent);
  final colors =
      ColorScheme.fromSeed(
        seedColor: accent,
        brightness: Brightness.dark,
      ).copyWith(
        surface: themeColor(theme.bg, fallbackTheme.bg),
        surfaceContainer: themeColor(theme.surface, fallbackTheme.surface),
        primary: accent,
        error: themeColor(theme.error, fallbackTheme.error),
        onSurface: themeColor(theme.text, fallbackTheme.text),
        onSurfaceVariant: themeColor(theme.muted, fallbackTheme.muted),
      );
  final material = ThemeData(
    useMaterial3: true,
    colorScheme: colors,
    cardTheme: const CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(14)),
      ),
    ),
    chipTheme: const ChipThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: colors.surfaceContainer,
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
  );
  final type = material.textTheme;
  final textTheme = type.copyWith(
    headlineMedium: type.headlineMedium?.copyWith(
      fontSize: 32,
      fontWeight: FontWeight.w700,
    ),
    titleLarge: type.titleLarge?.copyWith(fontSize: 24),
    titleMedium: type.titleMedium?.copyWith(fontSize: 20),
    titleSmall: type.titleSmall?.copyWith(fontSize: 17),
    bodyLarge: type.bodyLarge?.copyWith(fontSize: 18, height: 1.4),
    bodyMedium: type.bodyMedium?.copyWith(fontSize: 18, height: 1.4),
    bodySmall: type.bodySmall?.copyWith(fontSize: 15, height: 1.35),
    labelLarge: type.labelLarge?.copyWith(fontSize: 15),
    labelMedium: type.labelMedium?.copyWith(fontSize: 15),
  );
  return material.copyWith(
    textTheme: textTheme,
    appBarTheme: AppBarThemeData(
      backgroundColor: colors.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: textTheme.titleLarge?.copyWith(
        color: colors.onSurface,
        fontWeight: FontWeight.w700,
      ),
    ),
  );
}
