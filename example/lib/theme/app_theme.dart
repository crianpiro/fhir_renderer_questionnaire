import 'package:flutter/material.dart';

/// Visual language of the example app.
///
/// The questionnaire renderers read everything from the ambient [ThemeData],
/// so most of the look of the default items is defined here rather than through
/// custom builders.
abstract final class AppTheme {
  static const String fontFamily = 'Figtree';
  static const String monoFontFamily = 'IBM Plex Mono';

  static const Color _primary = Color(0xFF0B7A75);
  static const Color _ink = Color(0xFF1D2B36);
  static const Color _mutedInk = Color(0xFF566573);
  static const Color _canvas = Color(0xFFFBF9F5);
  static const Color _subtle = Color(0xFFFDFCFA);
  static const Color _outline = Color(0xFFC9CFD3);
  static const Color _hairline = Color(0xFFE9E5DD);

  static const double radius = 20;
  static const double controlRadius = 12;

  /// Widest a form is allowed to grow before it is centered.
  static const double formMaxWidth = 760;

  static final ThemeData light = _build();

  static ThemeData _build() {
    final colorScheme = ColorScheme.fromSeed(seedColor: _primary).copyWith(
      primary: _primary,
      onPrimary: Colors.white,
      primaryContainer: const Color(0xFFDDF3EF),
      onPrimaryContainer: const Color(0xFF075450),
      secondaryContainer: const Color(0xFFDDF3EF),
      onSecondaryContainer: const Color(0xFF075450),
      surface: Colors.white,
      onSurface: _ink,
      onSurfaceVariant: _mutedInk,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: Colors.white,
      surfaceContainer: _subtle,
      surfaceContainerHigh: Colors.white,
      surfaceContainerHighest: const Color(0xFFF3F0EA),
      outline: _outline,
      outlineVariant: _hairline,
      surfaceTint: Colors.transparent,
      // Group cards use the shadow color at a fixed opacity, a light slate
      // keeps that elevation subtle.
      shadow: const Color(0xFFB9B2A5),
    );

    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
    );
    final textTheme = base.textTheme
        .apply(bodyColor: _ink, displayColor: _ink)
        .copyWith(
          displaySmall: base.textTheme.displaySmall?.copyWith(
            color: _ink,
            fontSize: 40,
            height: 1.12,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            color: _ink,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            color: _ink,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            color: _ink,
            fontSize: 15,
            height: 1.4,
            letterSpacing: 0,
            fontWeight: FontWeight.w600,
          ),
        );

    final controlShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(controlRadius),
    );
    const actionShape = StadiumBorder();
    const buttonText = TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      fontWeight: FontWeight.w600,
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(controlRadius),
          borderSide: BorderSide(color: color, width: width),
        );

    return base.copyWith(
      textTheme: textTheme,
      scaffoldBackgroundColor: _canvas,
      dividerTheme: const DividerThemeData(
        color: _hairline,
        space: 1,
        thickness: 1,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: _canvas,
        foregroundColor: _ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: _subtle,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        hintStyle: const TextStyle(color: _mutedInk),
        border: inputBorder(_outline),
        enabledBorder: inputBorder(_outline),
        focusedBorder: inputBorder(_primary, 2),
        errorBorder: inputBorder(colorScheme.error),
        focusedErrorBorder: inputBorder(colorScheme.error, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: actionShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 50),
          padding: const EdgeInsets.symmetric(horizontal: 24),
          shape: actionShape,
          side: const BorderSide(color: _outline),
          textStyle: buttonText,
        ),
      ),
      // Used by the default date/time and attachment items.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: _subtle,
          foregroundColor: _primary,
          minimumSize: const Size(64, 46),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: controlShape,
          side: const BorderSide(color: _outline),
          textStyle: buttonText,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: _mutedInk,
          selectedBackgroundColor: colorScheme.primaryContainer,
          selectedForegroundColor: colorScheme.onPrimaryContainer,
          side: const BorderSide(color: _outline),
          shape: controlShape,
          textStyle: buttonText.copyWith(fontSize: 14),
        ),
      ),
      // Radio and checkbox options.
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 4),
        horizontalTitleGap: 8,
        minVerticalPadding: 4,
        minTileHeight: 44,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 15,
          color: _ink,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(controlRadius)),
        ),
      ),
      expansionTileTheme: const ExpansionTileThemeData(
        tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      cardTheme: base.cardTheme.copyWith(
        color: Colors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: const BorderSide(color: _hairline),
        ),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: _primary,
        linearTrackColor: _hairline,
      ),
    );
  }
}

/// Soft tint that gives each part of the showcase its own identity.
enum Accent {
  teal(Color(0xFF0B7A75), Color(0xFFDDF3EF)),
  indigo(Color(0xFF4C55C4), Color(0xFFE8EAFB)),
  coral(Color(0xFFC2492A), Color(0xFFFDE9E2)),
  amber(Color(0xFF8A5B00), Color(0xFFFCF0D2));

  const Accent(this.foreground, this.background);

  final Color foreground;
  final Color background;
}
