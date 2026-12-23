import 'package:flutter/material.dart';

@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.skyTop,
    required this.skyBottom,
    required this.paperBackground,
    required this.warmSurface,
    required this.elevatedSurface,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.controlBorder,
    required this.junglePrimary,
    required this.jungleShadow,
    required this.onJunglePrimary,
    required this.oceanBlue,
    required this.oceanShadow,
    required this.coralRed,
    required this.coralShadow,
    required this.terracottaSecondary,
    required this.onTerracottaSecondary,
    required this.mangoAccent,
    required this.mangoShadow,
    required this.onMangoAccent,
    required this.mangoBorder,
    required this.berryPurple,
    required this.berryShadow,
    required this.focusRing,
  });

  final Color skyTop;
  final Color skyBottom;
  final Color paperBackground;
  final Color warmSurface;
  final Color elevatedSurface;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color controlBorder;
  final Color junglePrimary;
  final Color jungleShadow;
  final Color onJunglePrimary;
  final Color oceanBlue;
  final Color oceanShadow;
  final Color coralRed;
  final Color coralShadow;
  final Color terracottaSecondary;
  final Color onTerracottaSecondary;
  final Color mangoAccent;
  final Color mangoShadow;
  final Color onMangoAccent;
  final Color mangoBorder;
  final Color berryPurple;
  final Color berryShadow;
  final Color focusRing;

  static const light = AppPalette(
    skyTop: Color(0xFFD9F3F2),
    skyBottom: Color(0xFFFFF9E9),
    paperBackground: Color(0xFFFFF8E8),
    warmSurface: Color(0xFFF7F1DF),
    elevatedSurface: Color(0xFFFFFEF9),
    inkPrimary: Color(0xFF203D38),
    inkSecondary: Color(0xFF516760),
    controlBorder: Color(0xFFDCDCCB),
    junglePrimary: Color(0xFF146A58),
    jungleShadow: Color(0xFF104E43),
    onJunglePrimary: Color(0xFFFFFEF9),
    oceanBlue: Color(0xFF236C97),
    oceanShadow: Color(0xFF164967),
    coralRed: Color(0xFFB54237),
    coralShadow: Color(0xFF8F3327),
    terracottaSecondary: Color(0xFFAB501F),
    onTerracottaSecondary: Color(0xFFFFFEF9),
    mangoAccent: Color(0xFFFFC34E),
    mangoShadow: Color(0xFFD08B2F),
    onMangoAccent: Color(0xFF412805),
    mangoBorder: Color(0xFFD08B2F),
    berryPurple: Color(0xFF71519A),
    berryShadow: Color(0xFF513575),
    focusRing: Color(0xFF236C97),
  );

  static const dark = AppPalette(
    skyTop: Color(0xFF0E1B2E),
    skyBottom: Color(0xFF182C3D),
    paperBackground: Color(0xFF122130),
    warmSurface: Color(0xFF1B3045),
    elevatedSurface: Color(0xFF213A52),
    inkPrimary: Color(0xFFF7F4EC),
    inkSecondary: Color(0xFFBBD0E0),
    controlBorder: Color(0xFF3A5B78),
    junglePrimary: Color(0xFF34D399),
    jungleShadow: Color(0xFF1B8F65),
    onJunglePrimary: Color(0xFF09281D),
    oceanBlue: Color(0xFF4CB8FF),
    oceanShadow: Color(0xFF1E78B8),
    coralRed: Color(0xFFFF7E7E),
    coralShadow: Color(0xFFC44646),
    terracottaSecondary: Color(0xFFFF9B63),
    onTerracottaSecondary: Color(0xFF2E1405),
    mangoAccent: Color(0xFFFFCC3D),
    mangoShadow: Color(0xFFC28A00),
    onMangoAccent: Color(0xFF2B1A00),
    mangoBorder: Color(0xFFFFCC3D),
    berryPurple: Color(0xFFA78BFA),
    berryShadow: Color(0xFF6D4FD1),
    focusRing: Color(0xFFFFCC3D),
  );

  @override
  AppPalette copyWith({
    Color? skyTop,
    Color? skyBottom,
    Color? paperBackground,
    Color? warmSurface,
    Color? elevatedSurface,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? controlBorder,
    Color? junglePrimary,
    Color? jungleShadow,
    Color? onJunglePrimary,
    Color? oceanBlue,
    Color? oceanShadow,
    Color? coralRed,
    Color? coralShadow,
    Color? terracottaSecondary,
    Color? onTerracottaSecondary,
    Color? mangoAccent,
    Color? mangoShadow,
    Color? onMangoAccent,
    Color? mangoBorder,
    Color? berryPurple,
    Color? berryShadow,
    Color? focusRing,
  }) {
    return AppPalette(
      skyTop: skyTop ?? this.skyTop,
      skyBottom: skyBottom ?? this.skyBottom,
      paperBackground: paperBackground ?? this.paperBackground,
      warmSurface: warmSurface ?? this.warmSurface,
      elevatedSurface: elevatedSurface ?? this.elevatedSurface,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      controlBorder: controlBorder ?? this.controlBorder,
      junglePrimary: junglePrimary ?? this.junglePrimary,
      jungleShadow: jungleShadow ?? this.jungleShadow,
      onJunglePrimary: onJunglePrimary ?? this.onJunglePrimary,
      oceanBlue: oceanBlue ?? this.oceanBlue,
      oceanShadow: oceanShadow ?? this.oceanShadow,
      coralRed: coralRed ?? this.coralRed,
      coralShadow: coralShadow ?? this.coralShadow,
      terracottaSecondary: terracottaSecondary ?? this.terracottaSecondary,
      onTerracottaSecondary:
          onTerracottaSecondary ?? this.onTerracottaSecondary,
      mangoAccent: mangoAccent ?? this.mangoAccent,
      mangoShadow: mangoShadow ?? this.mangoShadow,
      onMangoAccent: onMangoAccent ?? this.onMangoAccent,
      mangoBorder: mangoBorder ?? this.mangoBorder,
      berryPurple: berryPurple ?? this.berryPurple,
      berryShadow: berryShadow ?? this.berryShadow,
      focusRing: focusRing ?? this.focusRing,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      skyTop: Color.lerp(skyTop, other.skyTop, t)!,
      skyBottom: Color.lerp(skyBottom, other.skyBottom, t)!,
      paperBackground: Color.lerp(paperBackground, other.paperBackground, t)!,
      warmSurface: Color.lerp(warmSurface, other.warmSurface, t)!,
      elevatedSurface: Color.lerp(elevatedSurface, other.elevatedSurface, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      controlBorder: Color.lerp(controlBorder, other.controlBorder, t)!,
      junglePrimary: Color.lerp(junglePrimary, other.junglePrimary, t)!,
      jungleShadow: Color.lerp(jungleShadow, other.jungleShadow, t)!,
      onJunglePrimary: Color.lerp(onJunglePrimary, other.onJunglePrimary, t)!,
      oceanBlue: Color.lerp(oceanBlue, other.oceanBlue, t)!,
      oceanShadow: Color.lerp(oceanShadow, other.oceanShadow, t)!,
      coralRed: Color.lerp(coralRed, other.coralRed, t)!,
      coralShadow: Color.lerp(coralShadow, other.coralShadow, t)!,
      terracottaSecondary: Color.lerp(
        terracottaSecondary,
        other.terracottaSecondary,
        t,
      )!,
      onTerracottaSecondary: Color.lerp(
        onTerracottaSecondary,
        other.onTerracottaSecondary,
        t,
      )!,
      mangoAccent: Color.lerp(mangoAccent, other.mangoAccent, t)!,
      mangoShadow: Color.lerp(mangoShadow, other.mangoShadow, t)!,
      onMangoAccent: Color.lerp(onMangoAccent, other.onMangoAccent, t)!,
      mangoBorder: Color.lerp(mangoBorder, other.mangoBorder, t)!,
      berryPurple: Color.lerp(berryPurple, other.berryPurple, t)!,
      berryShadow: Color.lerp(berryShadow, other.berryShadow, t)!,
      focusRing: Color.lerp(focusRing, other.focusRing, t)!,
    );
  }
}

class AppTheme {
  static const double cardRadius = 26;
  static const double buttonRadius = 17;
  static const double chipRadius = 14;

  static BoxDecoration paper(AppPalette palette) => BoxDecoration(
    color: palette.elevatedSurface,
    borderRadius: BorderRadius.circular(cardRadius),
    boxShadow: [
      BoxShadow(
        color: palette.jungleShadow.withValues(alpha: 0.09),
        blurRadius: 30,
        offset: const Offset(0, 12),
      ),
      BoxShadow(
        color: palette.controlBorder.withValues(alpha: 0.65),
        offset: const Offset(0, 3),
      ),
    ],
  );

  static ThemeData buildLight() => _build(AppPalette.light, Brightness.light);
  static ThemeData buildDark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette palette, Brightness brightness) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: palette.junglePrimary,
      onPrimary: palette.onJunglePrimary,
      secondary: palette.oceanBlue,
      onSecondary: brightness == Brightness.light
          ? Colors.white
          : palette.paperBackground,
      error: brightness == Brightness.light
          ? const Color(0xFFD93838)
          : const Color(0xFFFF8F8F),
      onError: brightness == Brightness.light
          ? Colors.white
          : const Color(0xFF3A0909),
      surface: palette.warmSurface,
      onSurface: palette.inkPrimary,
      outline: palette.controlBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.paperBackground,
      extensions: [palette],
      fontFamily: 'Nunito',
      fontFamilyFallback: const ['Noto Naskh Arabic'],
      textTheme: TextTheme(
        headlineLarge: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.w900,
          height: 1.18,
          letterSpacing: -0.2,
          color: palette.inkPrimary,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w900,
          height: 1.22,
          color: palette.inkPrimary,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w800,
          height: 1.28,
          color: palette.inkPrimary,
        ),
        titleMedium: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          height: 1.32,
          color: palette.inkPrimary,
        ),
        bodyLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          height: 1.48,
          color: palette.inkPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          height: 1.45,
          color: palette.inkSecondary,
        ),
        labelLarge: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          height: 1.2,
          color: palette.inkPrimary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: palette.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 6,
        toolbarHeight: 64,
        titleTextStyle: TextStyle(
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w900,
          fontSize: 20,
          color: palette.inkPrimary,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.elevatedSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        hintStyle: TextStyle(color: palette.inkSecondary),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: palette.controlBorder, width: 2.2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: palette.oceanBlue, width: 3),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 2.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(buttonRadius),
          borderSide: BorderSide(color: colorScheme.error, width: 3),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.elevatedSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: BorderSide(color: palette.controlBorder, width: 2.2),
        ),
      ),
    );
  }
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
  bool get reduceMotion => MediaQuery.maybeDisableAnimationsOf(this) ?? false;
}
