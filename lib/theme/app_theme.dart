import 'package:flutter/material.dart';

/// Design tokens matching the Go Flight Figma UI/UX
class AppColors {
  AppColors._();

  /// Vibrant primary header blue (Home, Menu, Flight Status, Pesan Tiket, Pembayaran, Pengaturan)
  static const Color primaryBlue = Color(0xFF0A58FF);

  /// Deep royal blue (Splash, Search header, Class picker sheet)
  static const Color royalBlue = Color(0xFF2B3BFF);

  /// Action CTA button blue (Login, Search, Pesan Tiket, Bayar, Edit Profil Saya, Simpan Perubahan)
  static const Color ctaBlue = Color(0xFF4254FF);

  /// Floating center FAB blue
  static const Color fabBlue = Color(0xFF2F80ED);

  /// Highlighted location row blue
  static const Color selectedBlue = Color(0xFF2678F3);

  /// Soft light surface background
  static const Color scaffoldBg = Color(0xFFF5F6FA);

  /// Pure white surface
  static const Color surface = Colors.white;

  /// Soft grey input fill on Login screen
  static const Color inputFillGrey = Color(0xFFDCDCDC);

  /// Subtle section header grey
  static const Color sectionGrey = Color(0xFFE9EBEF);

  /// Primary text color
  static const Color textDark = Color(0xFF111827);

  /// Secondary muted text
  static const Color textMuted = Color(0xFF6B7280);

  /// Divider border
  static const Color borderLight = Color(0xFFE5E7EB);

  /// Error banner background & foreground (Login error state)
  static const Color errorBg = Color(0xFFFFC8C8);
  static const Color errorRed = Color(0xFFE51919);

  /// Success checkmark bright green (Transaksi Berhasil)
  static const Color successGreen = Color(0xFF2CE619);

  /// Flight status indicator dots
  static const Color statusOnTime = Color(0xFF2BB627);
  static const Color statusDelayed = Color(0xFFE5DF17);
  static const Color statusCancelled = Color(0xFFFF1A1A);
}

class AppShadows {
  AppShadows._();

  static List<BoxShadow> get card => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get soft => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.06),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ];

  static List<BoxShadow> get button => [
        BoxShadow(
          color: AppColors.ctaBlue.withValues(alpha: 0.28),
          blurRadius: 12,
          offset: const Offset(0, 5),
        ),
      ];
}

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryBlue,
      primary: AppColors.primaryBlue,
      secondary: AppColors.ctaBlue,
      surface: AppColors.surface,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      primaryColor: AppColors.primaryBlue,
      scaffoldBackgroundColor: AppColors.surface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: Colors.white, size: 24),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.ctaBlue,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: AppColors.ctaBlue.withValues(alpha: 0.3),
          minimumSize: const Size(double.infinity, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryBlue,
          side: const BorderSide(color: AppColors.primaryBlue, width: 1.4),
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.borderLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.primaryBlue, width: 1.8),
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
