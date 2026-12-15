import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Dark Luxury Midnight Palette (no pure black)
  static const Color background = Color(0xFF060B1E);
  static const Color surface = Color(0xFF0B132B);
  static const Color card = Color(0xFF111C3A);
  static const Color cardElevated = Color(0xFF17254A);
  static const Color cardBorder = Color(0xFF23355E);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Light Luxury Palette
  static const Color lightBackground = Color(0xFFF3F6FC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFEAF0FA);
  static const Color lightBorder = Color(0xFFD5E0F2);

  // Brand & Accents
  static const Color primary = Color(0xFF2563EB); // Electric Blue
  static const Color secondary = Color(0xFF8B5CF6); // Royal Purple
  static const Color accent = Color(0xFF06B6D4); // Soft Cyan / Turquoise
  static const Color sky = Color(0xFF38BDF8); // Sky Blue
  static const Color success = Color(0xFF10B981); // Emerald
  static const Color primaryDim = success;
  static const Color warmHighlight = Color(0xFFF59E0B); // Subtle Amber
  static const Color danger = Color(0xFFEF4444);
  static const Color warning = Color(0xFFF59E0B);

  // Text
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFFCBD5E1);
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF334155);
  static const Color lightTextMuted = Color(0xFF64748B);
}

class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: [AppColors.sky, AppColors.primary, AppColors.secondary, AppColors.accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient button = LinearGradient(
    colors: [AppColors.primary, AppColors.secondary],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient aurora = LinearGradient(
    colors: [
      Color(0xFF060B1E),
      Color(0xFF0B132B),
      Color(0xFF131B3E),
    ],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class AppTheme {
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);
  static ThemeData get lightTheme => _buildTheme(Brightness.light);

  static ThemeData _buildTheme(Brightness brightness) {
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

    final baseText = GoogleFonts.manropeTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: AppColors.primary,
        onPrimary: Colors.white,
        secondary: AppColors.secondary,
        onSecondary: Colors.white,
        tertiary: AppColors.accent,
        error: AppColors.danger,
        onError: Colors.white,
        surface: surface,
        onSurface: txtPrimary,
      ),
      textTheme: baseText.copyWith(
        displayLarge: GoogleFonts.spaceGrotesk(
          fontSize: 54,
          fontWeight: FontWeight.w800,
          color: txtPrimary,
          letterSpacing: -1.3,
          height: 1.1,
        ),
        headlineMedium: GoogleFonts.sora(
          fontSize: 34,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -0.7,
          height: 1.2,
        ),
        titleLarge: GoogleFonts.spaceGrotesk(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: txtPrimary,
          letterSpacing: -0.2,
        ),
        bodyLarge: GoogleFonts.inter(
          fontSize: 16,
          color: txtSecondary,
          height: 1.65,
        ),
        bodyMedium: GoogleFonts.inter(
          fontSize: 14,
          color: txtMuted,
          height: 1.55,
        ),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: border, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface.withValues(alpha: isDark ? 0.72 : 0.92),
        labelStyle: TextStyle(color: txtMuted),
        floatingLabelStyle: const TextStyle(
          color: AppColors.accent,
          fontWeight: FontWeight.w600,
        ),
        hintStyle: TextStyle(color: txtMuted),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.accent, width: 1.6),
        ),
      ),
    );
  }

  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = AppColors.accent,
  }) {
    return GoogleFonts.jetBrainsMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static TextStyle display({
    double fontSize = 42,
    FontWeight fontWeight = FontWeight.w800,
    Color color = AppColors.textPrimary,
  }) {
    return GoogleFonts.spaceGrotesk(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: -0.8,
      height: 1.15,
    );
  }
}
