import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PixelTheme {
  static const Color background = Color(0xFF1A1A1A);
  static const Color surface = Color(0xFF262626);
  static const Color primaryAccess = Color(0xFF5DB85D);
  static const Color borderColor = Colors.white24;

  static ThemeData get theme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      primaryColor: primaryAccess,
      colorScheme: const ColorScheme.dark(
        primary: primaryAccess,
        surface: surface,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: false,
        shape: const Border(bottom: BorderSide(color: borderColor, width: 2)),
        titleTextStyle: GoogleFonts.pressStart2p(
          fontSize: 18,
          color: Colors.white,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primaryAccess,
        unselectedLabelColor: Colors.grey,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: const BoxDecoration(
          border: Border(bottom: BorderSide(color: primaryAccess, width: 4)),
        ),
        labelStyle: GoogleFonts.vt323(
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        unselectedLabelStyle: GoogleFonts.vt323(fontSize: 20),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.pressStart2p(
          fontSize: 24,
          color: Colors.white,
        ),
        displayMedium: GoogleFonts.pressStart2p(
          fontSize: 20,
          color: Colors.white,
        ),
        displaySmall: GoogleFonts.pressStart2p(
          fontSize: 16,
          color: Colors.white,
        ),
        bodyLarge: GoogleFonts.vt323(fontSize: 22, color: Colors.white),
        bodyMedium: GoogleFonts.vt323(fontSize: 18, color: Colors.white),
        bodySmall: GoogleFonts.vt323(fontSize: 14, color: Colors.white70),
      ),
    );
  }

  static Color getFrameworkColor(String framework) {
    switch (framework) {
      case 'Flutter':
        return const Color(0xFF54C5F8);
      case 'React Native':
        return const Color(0xFF61DAFB);
      case 'Xamarin':
        return const Color(0xFF3498DB);
      case 'Cordova/Ionic':
        return const Color(0xFF4B8BF5);
      case 'Unity':
        return const Color(0xFFFFFFFF);
      case 'Lynx':
        return const Color(0xFFFF6B35);
      case 'Native':
        return const Color(0xFF7F52FF);
      default:
        return const Color(0xFF888888);
    }
  }
}
