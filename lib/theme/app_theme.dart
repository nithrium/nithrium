import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Exact handcrafted luxury color system (no pure black, no harsh white)
  static const Color background = Color(0xFF071021);
  static const Color surface = Color(0xFF101A35);
  static const Color card = Color(0xFF162347);
  static const Color cardBorder = Color(0x14FFFFFF); // rgba(255,255,255,0.08)
  static const Color glassBorder = Color(0x1FFFFFFF); // rgba(255,255,255,0.12)
  static const Color glassHighlight = Color(0x2EFFFFFF);

  // Accents
  static const Color primary = Color(0xFF4F8CFF);
  static const Color secondary = Color(0xFF7C5CFF);
  static const Color accent = Color(0xFF29D8FF);
  static const Color sky = Color(0xFF63C5FF);
  static const Color success = Color(0xFF14D27D);
  static const Color primaryDim = success;
  static const Color warning = Color(0xFFFFB547);
  static const Color danger = Color(0xFFFF5C72);

  // Typography colors
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFA8B4D6);
  static const Color textMuted = Color(0xFF7B8AA7);

  // Light theme counterpart
  static const Color lightBackground = Color(0xFFEEF3FC);
  static const Color lightSurface = Color(0xFFF8FAFE);
  static const Color lightCard = Color(0xFFE5ECF8);
  static const Color lightBorder = Color(0xFFCFD9EC);
  static const Color lightTextPrimary = Color(0xFF0B152B);
  static const Color lightTextSecondary = Color(0xFF334466);
  static const Color lightTextMuted = Color(0xFF5D6F91);
}

class AppGradients {
  static const LinearGradient brand = LinearGradient(
    colors: [AppColors.primary, AppColors.secondary, AppColors.accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.textPrimary, AppColors.accent, AppColors.primary, AppColors.secondary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient button = LinearGradient(
    colors: [AppColors.primary, AppColors.secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient hairline = LinearGradient(
    colors: [
      Color(0x004F8CFF),
      Color(0x994F8CFF),
      Color(0x9929D8FF),
      Color(0x997C5CFF),
      Color(0x007C5CFF),
    ],
  );
}

class AppTheme {
  static ThemeData get darkTheme => _build(Brightness.dark);
  static ThemeData get lightTheme => _build(Brightness.light);

  static ThemeData _build(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final bg = isDark ? AppColors.background : AppColors.lightBackground;
    final surface = isDark ? AppColors.surface : AppColors.lightSurface;
    final card = isDark ? AppColors.card : AppColors.lightSurface;
    final border = isDark ? AppColors.cardBorder : AppColors.lightBorder;
    final txtPrimary =
        isDark ? AppColors.textPrimary : AppColors.lightTextPrimary;
    final txtSecondary =
        isDark ? AppColors.textSecondary : AppColors.lightTextSecondary;
    final txtMuted = isDark ? AppColors.textMuted : AppColors.lightTextMuted;

    final base = GoogleFonts.interTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: AppColors.textPrimary,
        secondary: AppColors.secondary,
        onSecondary: AppColors.textPrimary,
        tertiary: AppColors.accent,
        error: AppColors.danger,
        onError: AppColors.textPrimary,
        surface: surface,
        onSurface: txtPrimary,
      ),
      textTheme: base.copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 64,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -2.0,
          height: 1.05,
        ),
        headlineLarge: GoogleFonts.sora(
          fontSize: 42,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -1.1,
          height: 1.15,
        ),
        headlineMedium: GoogleFonts.sora(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -0.9,
          height: 1.18,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -0.3,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: txtSecondary,
          height: 1.7,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: txtMuted,
          height: 1.6,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: (isDark ? AppColors.surface : Colors.white)
            .withValues(alpha: isDark ? 0.55 : 0.9),
        labelStyle: TextStyle(color: txtMuted, fontSize: 13.5),
        floatingLabelStyle: const TextStyle(
          color: AppColors.accent,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
        hintStyle: TextStyle(color: txtMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.4),
        ),
      ),
    );
  }

  static TextStyle display({
    double fontSize = 52,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.textPrimary,
    double letterSpacing = -1.6,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: 1.08,
    );
  }

  static TextStyle heading({
    double fontSize = 36,
    FontWeight fontWeight = FontWeight.w700,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.sora(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -0.9,
      height: 1.16,
    );
  }

  static TextStyle mono({
    double fontSize = 12.5,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.accent,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: 0.4,
    );
  }
}
