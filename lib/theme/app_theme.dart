import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Architectural Engineering Lab palette.
/// Light-mode first (warm alabaster drafting paper) with a matte obsidian dark mode.
class AppColors {
  AppColors._();

  // Light Mode (Default — warm drafting paper)
  static const Color lightBackground = Color(0xFFF5F5F0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFECECE6);
  static const Color lightBorder = Color(0xFFD4D4CC);
  static const Color lightTextPrimary = Color(0xFF111110);
  static const Color lightTextSecondary = Color(0xFF4A4A45);
  static const Color lightTextMuted = Color(0xFF707069);

  // Dark Mode (Toggle — matte anodized carbon)
  static const Color background = Color(0xFF0E0F11);
  static const Color surface = Color(0xFF15171A);
  static const Color card = Color(0xFF1C1F23);
  static const Color cardBorder = Color(0xFF2A2E34);
  static const Color glassBorder = Color(0xFF363B42);
  static const Color glassHighlight = Color(0xFF454B54);
  static const Color textPrimary = Color(0xFFF3F3EE);
  static const Color textSecondary = Color(0xFFB0B5BC);
  static const Color textMuted = Color(0xFF7F8790);

  // Surgical Engineering Accents (shared, crisp on both themes)
  static const Color primary = Color(0xFFE8501A); // International Signal Orange
  static const Color primaryHover = Color(0xFFFF622B);
  static const Color secondary = Color(0xFF1D4ED8); // Blueprint Technical Blue
  static const Color accent = Color(0xFFE8501A); // Alias for surgical highlights
  static const Color sky = Color(0xFF2563EB); // Technical data accent
  static const Color success = Color(0xFF0E9F6E); // Verified live status emerald
  static const Color primaryDim = Color(0xFF0E9F6E); // Alias
  static const Color warning = Color(0xFFD97706); // Caution amber
  static const Color danger = Color(0xFFDC2626); // Alert red

  // Theme-aware convenience accessors
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color bgOf(BuildContext context) =>
      isDark(context) ? background : lightBackground;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? surface : lightSurface;

  static Color recessedOf(BuildContext context) =>
      isDark(context) ? card : lightCard;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? cardBorder : lightBorder;

  static Color strongBorderOf(BuildContext context) =>
      isDark(context) ? glassHighlight : const Color(0xFFB4B4A9);

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? textPrimary : lightTextPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? textSecondary : lightTextSecondary;

  static Color textMutedOf(BuildContext context) =>
      isDark(context) ? textMuted : lightTextMuted;
}

/// Crisp, restrained structural gradients (no neon/aurora washes).
class AppGradients {
  AppGradients._();

  static const LinearGradient brand = LinearGradient(
    colors: [AppColors.primary, AppColors.primaryHover],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.primary, Color(0xFFC93D10)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient button = LinearGradient(
    colors: [AppColors.primaryHover, AppColors.primary],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient blueprintTint = LinearGradient(
    colors: [
      Color(0x0B1D4ED8),
      Color(0x001D4ED8),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient hairline = LinearGradient(
    colors: [
      Color(0x00D4D4CC),
      Color(0xFFD4D4CC),
      Color(0xFFE8501A),
      Color(0xFFD4D4CC),
      Color(0x00D4D4CC),
    ],
  );

  static const LinearGradient hairlineDark = LinearGradient(
    colors: [
      Color(0x002A2E34),
      Color(0xFF2A2E34),
      Color(0xFFE8501A),
      Color(0xFF2A2E34),
      Color(0x002A2E34),
    ],
  );

  static const LinearGradient surfaceLight = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFFAFAF7)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient surfaceDark = LinearGradient(
    colors: [Color(0xFF1A1D21), Color(0xFF15171A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _build(Brightness.light);
  static ThemeData get darkTheme => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.lightBackground;
    final surface = isDark ? AppColors.surface : AppColors.lightSurface;
    final recessed = isDark ? AppColors.card : AppColors.lightCard;
    final border = isDark ? AppColors.cardBorder : AppColors.lightBorder;
    final txtPrimary =
        isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final txtSecondary =
        isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;
    final txtMuted = isDark ? AppColors.textMuted : AppColors.lightTextMuted;

    final base = GoogleFonts.interTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primary,
      onPrimary: const Color(0xFFFFFFFF),
      secondary: AppColors.secondary,
      onSecondary: const Color(0xFFFFFFFF),
      tertiary: AppColors.sky,
      onTertiary: const Color(0xFFFFFFFF),
      error: AppColors.danger,
      onError: const Color(0xFFFFFFFF),
      surface: surface,
      onSurface: txtPrimary,
      surfaceContainerHighest: recessed,
      outline: border,
      outlineVariant: isDark ? AppColors.glassBorder : const Color(0xFFE0E0D8),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      canvasColor: bg,
      dividerColor: border,
      colorScheme: colorScheme,
      iconTheme: IconThemeData(color: txtPrimary, size: 20),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppColors.primary,
        selectionColor: AppColors.primary.withValues(alpha: 0.22),
        selectionHandleColor: AppColors.primary,
      ),
      textTheme: base.copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 68,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -2.2,
          height: 1.02,
        ),
        displayMedium: GoogleFonts.spaceGrotesk(
          fontSize: 52,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -1.8,
          height: 1.05,
        ),
        headlineLarge: GoogleFonts.spaceGrotesk(
          fontSize: 42,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -1.2,
          height: 1.1,
        ),
        headlineMedium: GoogleFonts.spaceGrotesk(
          fontSize: 32,
          fontWeight: FontWeight.w600,
          color: txtPrimary,
          letterSpacing: -0.9,
          height: 1.14,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 21,
          fontWeight: FontWeight.w600,
          color: txtPrimary,
          letterSpacing: -0.5,
          height: 1.24,
        ),
        titleMedium: GoogleFonts.spaceGrotesk(
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: txtPrimary,
          letterSpacing: -0.3,
          height: 1.3,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: txtSecondary,
          height: 1.65,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: txtSecondary,
          height: 1.6,
        ),
        bodySmall: GoogleFonts.inter(
          fontSize: 12.5,
          fontWeight: FontWeight.w400,
          color: txtMuted,
          height: 1.5,
        ),
        labelLarge: GoogleFonts.inter(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: txtPrimary,
          letterSpacing: -0.1,
        ),
        labelMedium: GoogleFonts.jetBrainsMono(
          fontSize: 11.5,
          fontWeight: FontWeight.w500,
          color: txtMuted,
          letterSpacing: 0.4,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        labelSmall: GoogleFonts.jetBrainsMono(
          fontSize: 10.5,
          fontWeight: FontWeight.w500,
          color: txtMuted,
          letterSpacing: 0.6,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor:
            isDark ? AppColors.textPrimary : AppColors.lightTextPrimary,
        contentTextStyle: GoogleFonts.inter(
          fontSize: 13.5,
          fontWeight: FontWeight.w500,
          color: isDark ? AppColors.background : AppColors.lightSurface,
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border.withValues(alpha: 0.25)),
        ),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.all(6),
        radius: const Radius.circular(3),
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.hovered) ||
              states.contains(WidgetState.dragged)) {
            return AppColors.primary.withValues(alpha: 0.7);
          }
          return txtMuted.withValues(alpha: 0.35);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        isDense: false,
        labelStyle: GoogleFonts.inter(
          color: txtMuted,
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
        ),
        floatingLabelStyle: GoogleFonts.jetBrainsMono(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
          fontSize: 11.5,
          letterSpacing: 0.4,
        ),
        hintStyle: GoogleFonts.inter(
          color: txtMuted.withValues(alpha: 0.8),
          fontSize: 13.5,
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger, width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
        ),
      ),
    );
  }

  /// Display typography (Space Grotesk, tight tracking).
  /// Leave [color] null to automatically adapt to the active light/dark theme.
  static TextStyle display({
    double fontSize = 56,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double letterSpacing = -2.0,
    double height = 1.04,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Section/card heading typography (Space Grotesk, crisp geometric tracking).
  /// Leave [color] null to automatically adapt to the active light/dark theme.
  static TextStyle heading({
    double fontSize = 36,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
    double letterSpacing = -1.0,
    double height = 1.12,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Technical metadata/spec typography (JetBrains Mono, tabular figures).
  /// Leave [color] null to automatically adapt to the active light/dark theme.
  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0.4,
    double height = 1.4,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
