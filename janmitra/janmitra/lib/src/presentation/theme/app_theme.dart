import 'dart:ui';

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _theme(Brightness.light);
  static ThemeData get darkTheme => _theme(Brightness.dark);

  static ThemeData _theme(Brightness brightness) {
    // A clean, government-grade primary blue
    const Color seed = Color(0xFF0C4DA2);
    final ColorScheme colorScheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: brightness == Brightness.dark
          ? const Color(0xFF0D1117)
          : const Color(0xFFF4F8FF),
      cardTheme: CardThemeData(
        color: colorScheme.surface.withValues(alpha: 0.75),
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: colorScheme.onSurface,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.bold),
        headlineMedium: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.bold),
        headlineSmall: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w600),
        titleLarge: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w600),
        titleMedium: TextStyle(fontFamily: 'Roboto', fontWeight: FontWeight.w500),
        bodyLarge: TextStyle(fontFamily: 'Roboto'),
        bodyMedium: TextStyle(fontFamily: 'Roboto'),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: ZoomPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      extensions: const <ThemeExtension<dynamic>>[
        GlassmorphismTheme(
          blurSigma: 14,
          borderOpacity: 0.28,
        ),
      ],
    );
  }
}

class GlassmorphismTheme extends ThemeExtension<GlassmorphismTheme> {
  const GlassmorphismTheme({
    required this.blurSigma,
    required this.borderOpacity,
  });

  final double blurSigma;
  final double borderOpacity;

  @override
  GlassmorphismTheme copyWith({
    double? blurSigma,
    double? borderOpacity,
  }) {
    return GlassmorphismTheme(
      blurSigma: blurSigma ?? this.blurSigma,
      borderOpacity: borderOpacity ?? this.borderOpacity,
    );
  }

  @override
  GlassmorphismTheme lerp(ThemeExtension<GlassmorphismTheme>? other, double t) {
    if (other is! GlassmorphismTheme) {
      return this;
    }

    return GlassmorphismTheme(
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t) ?? blurSigma,
      borderOpacity:
          lerpDouble(borderOpacity, other.borderOpacity, t) ?? borderOpacity,
    );
  }
}
