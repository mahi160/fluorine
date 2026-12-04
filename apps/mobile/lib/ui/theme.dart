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

ThemeData buildTheme(FluorineTheme theme) {
  final accent = themeColor(theme.accent, fallbackTheme.accent);
  final colors = ColorScheme.fromSeed(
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
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(28)),
      ),
    ),
  );
  return material.copyWith(
    appBarTheme: AppBarThemeData(
      titleTextStyle: material.textTheme.titleLarge?.copyWith(color: accent),
    ),
  );
}
