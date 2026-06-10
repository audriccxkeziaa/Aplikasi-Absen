import 'package:flutter/material.dart';

/// Tema warna & gaya aplikasi. Sederhana, kontras tinggi agar mudah
/// dibaca di warung (kadang layar HP kena sinar matahari).
class AppTheme {
  AppTheme._();

  static const Color primary = Color(0xFF2E7D32); // hijau
  static const Color masuk = Color(0xFF2E7D32); // hijau = masuk
  static const Color pulang = Color(0xFFC62828); // merah = pulang
  static const Color terlambat = Color(0xFFEF6C00); // oranye = terlambat

  static ThemeData get light {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: primary,
        brightness: Brightness.light,
      ),
      useMaterial3: true,
    );

    return base.copyWith(
      scaffoldBackgroundColor: const Color(0xFFF5F6F8),
      appBarTheme: const AppBarTheme(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
