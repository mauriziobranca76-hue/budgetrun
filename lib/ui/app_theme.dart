import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Una palette di colori dell'app: colore base, sfumatura della scheda saldo e icona.
class AppPalette {
  const AppPalette(
    this.id,
    this.name,
    this.seed,
    this.gradientDark,
    this.gradientLight,
  );

  final String id;
  final String name;
  final Color seed;
  final Color gradientDark, gradientLight;
}

const palettes = <AppPalette>[
  AppPalette(
    'teal',
    'Verde petrolio',
    Color(0xFF0F766E),
    Color(0xFF0B5F59),
    Color(0xFF17A589),
  ),
  AppPalette(
    'blue',
    'Blu',
    Color(0xFF1D4ED8),
    Color(0xFF1E3A8A),
    Color(0xFF3B82F6),
  ),
  AppPalette(
    'violet',
    'Viola',
    Color(0xFF6D28D9),
    Color(0xFF4C1D95),
    Color(0xFF8B5CF6),
  ),
  AppPalette(
    'orange',
    'Arancio',
    Color(0xFFC2410C),
    Color(0xFF9A3412),
    Color(0xFFF97316),
  ),
  AppPalette(
    'rose',
    'Rosa',
    Color(0xFFBE185D),
    Color(0xFF9D174D),
    Color(0xFFF472B6),
  ),
  AppPalette(
    'graphite',
    'Grafite',
    Color(0xFF334155),
    Color(0xFF1F2937),
    Color(0xFF64748B),
  ),
];

/// Disegni dell'icona, combinabili con qualsiasi colore.
const iconStyles = <(String, String)>[
  ('coin', 'Moneta'),
  ('wallet', 'Portafoglio'),
  ('chart', 'Grafico'),
  ('piggy', 'Salvadanaio'),
];

String iconStyleOf(String? id) =>
    iconStyles.any((e) => e.$1 == id) ? id! : iconStyles.first.$1;

/// File dell'icona per stile e colore (dentro gli asset dell'app).
String iconAsset(String style, AppPalette pal) =>
    'assets/icon/themes/$style-${pal.id}.png';

AppPalette paletteById(String? id) =>
    palettes.firstWhere((p) => p.id == id, orElse: () => palettes.first);

/// Palette in uso: la legge la scheda del saldo.
AppPalette activePalette = palettes.first;

ThemeMode themeModeOf(String? v) => switch (v) {
  'light' => ThemeMode.light,
  'dark' => ThemeMode.dark,
  _ => ThemeMode.system,
};

ThemeData buildTheme(AppPalette pal, Brightness b) {
  final scheme = ColorScheme.fromSeed(seedColor: pal.seed, brightness: b);
  final dark = b == Brightness.dark;
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: dark
        ? const Color(0xFF0E1514)
        : Color.alphaBlend(
            pal.seed.withValues(alpha: .05),
            const Color(0xFFF6F8F8),
          ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
        letterSpacing: .2,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: dark ? const Color(0xFF172120) : Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant),
      selectedColor: scheme.primaryContainer,
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
    ),
    dialogTheme: DialogThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
  );
}

/// Cambia l'icona della finestra (e della barra delle applicazioni) su Linux.
/// Sugli altri sistemi non fa nulla.
Future<void> applyWindowIcon(AppPalette pal, String style) async {
  if (!Platform.isLinux) return;
  try {
    final dir = File(Platform.resolvedExecutable).parent.path;
    final path = '$dir/data/flutter_assets/${iconAsset(style, pal)}';
    if (File(path).existsSync())
      await const MethodChannel('budgetrun/window')
          .invokeMethod('setIcon', path);
  } catch (_) {
    // L'icona resta quella predefinita.
  }
}
