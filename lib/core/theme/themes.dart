import 'package:flutter/material.dart';

class OpenGoTheme {
  final String id;
  final String name;
  final Color seed;
  final Brightness brightness;
  const OpenGoTheme(this.id, this.name, this.seed, this.brightness);
}

/// Built-in themes (dsh-go style presets). Users can add more later
/// via theme packages in assets/themes/.
const kThemes = <OpenGoTheme>[
  OpenGoTheme('ocean', '默认海蓝', Color(0xFF2563EB), Brightness.light),
  OpenGoTheme('dark', '暗色', Color(0xFF60A5FA), Brightness.dark),
  OpenGoTheme('daiqing', '黛青', Color(0xFF2A9D8F), Brightness.light),
  OpenGoTheme('luoxia', '落霞', Color(0xFFF4777E), Brightness.light),
  OpenGoTheme('forest', '松林', Color(0xFF2F6B4F), Brightness.light),
  OpenGoTheme('sakura', '樱粉', Color(0xFFEC8FB4), Brightness.light),
];

OpenGoTheme themeById(String id) =>
    kThemes.firstWhere((t) => t.id == id, orElse: () => kThemes.first);

ThemeData buildTheme(OpenGoTheme t) {
  final scheme = ColorScheme.fromSeed(seedColor: t.seed, brightness: t.brightness);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    ),
  );
}
