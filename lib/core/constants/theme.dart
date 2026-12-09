import 'package:material_ui/material_ui.dart';

import '../models/activities.dart';
import '../models/age_band.dart';

/// Low-stimulation earth tones (dossier phase 1): sage green, terracotta, warm sand.
class KK {
  static const sage = Color(0xFF8DA47E);
  static const sageDark = Color(0xFF5E7354);
  static const terracotta = Color(0xFFC8775A);
  static const sand = Color(0xFFF3E9D8);
  static const sandDark = Color(0xFFE6D5B8);
  static const bark = Color(0xFF4A3F35);
  static const goldLeaf = Color(0xFFC9A45C);
  static const night = Color(0xFF2E3A33);

  static const moduleColors = [Color(0xFFE9C9B4), Color(0xFFD9E3CF), Color(0xFFEBDDBF), Color(0xFFD5DEE0)];

  /// Brighter pastel tile colours for the beta dashboard (owner asked for a
  /// more attractive look, 9 Dec 2026). Still soft, no neon.
  static const tileColors = {
    ActivityModule.oralMotor: Color(0xFFFFD9C7),
    ActivityModule.scavenger: Color(0xFFD6EDC9),
    ActivityModule.grossMotor: Color(0xFFFFE8B0),
    ActivityModule.play: Color(0xFFD3E4FF),
    ActivityModule.calm: Color(0xFFE4DAF7),
  };

  static BandStyle band(AgeBand b) => switch (b) {
        AgeBand.bayi => const BandStyle(
            sky: [Color(0xFFFFF1E6), Color(0xFFFDE2E4)],
            accent: Color(0xFFE8848C),
            decor: ['🍼', '🧸', '☁️', '💗'],
            tileHeight: 170,
          ),
        AgeBand.comel => const BandStyle(
            sky: [Color(0xFFFFF6D6), Color(0xFFFFDFC4)],
            accent: Color(0xFFEE7F5B),
            decor: ['🌼', '🐝', '🦋', '☀️'],
            tileHeight: 170,
          ),
        AgeBand.penjelajah => const BandStyle(
            sky: [Color(0xFFE6F6E2), Color(0xFFC8EAD7)],
            accent: Color(0xFF3B9372),
            decor: ['🌿', '🐒', '🦜', '🍃'],
            tileHeight: 160,
          ),
        AgeBand.pengembara => const BandStyle(
            sky: [Color(0xFFE8E9FB), Color(0xFFD6D1F4)],
            accent: Color(0xFF6A60C4),
            decor: ['⭐', '🪐', '🌙', '☄️'],
            tileHeight: 150,
          ),
      };

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: sage,
      primary: sageDark,
      secondary: terracotta,
      surface: sand,
      onSurface: bark,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: sand,
      fontFamily: 'Nunito',
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w800, color: bark),
        titleLarge: TextStyle(fontWeight: FontWeight.w700, color: bark),
        bodyLarge: TextStyle(fontSize: 18, height: 1.4, color: bark),
        bodyMedium: TextStyle(fontSize: 16, height: 1.4, color: bark),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: sageDark,
          minimumSize: const Size(64, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white.withValues(alpha: 0.7),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
      }),
    );
  }
}

/// Look of the dashboard for one age band.
class BandStyle {
  const BandStyle({required this.sky, required this.accent, required this.decor, required this.tileHeight});
  final List<Color> sky;
  final Color accent;
  final List<String> decor;
  final double tileHeight;
}
