import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

/// ✅ Global App Theme using Material 3 and Google Fonts
final ThemeData appTheme = ThemeData(
  // Primary color used across components (e.g., buttons, app bar)
  primaryColor: AppColors.primary,

  // Scaffold background (default screen background)
  scaffoldBackgroundColor: AppColors.bg,

  // Enable Material 3 design system (recommended)
  useMaterial3: true,

  // Generate a ColorScheme from a seed color
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),

  // AppBar styling
  appBarTheme: AppBarTheme(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
  ),

  // Text styling using Google Fonts + custom sizes/colors
  textTheme: GoogleFonts.poppinsTextTheme(
    TextTheme(
      bodyLarge: TextStyle(color: AppColors.black, fontSize: 16),
      bodyMedium: TextStyle(color: AppColors.info, fontSize: 14),
      labelSmall: TextStyle(color: AppColors.muted, fontSize: 12),
    ),
  ),

  // ElevatedButton default styles (used across all ElevatedButtons)
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary, // button color
      foregroundColor: Colors.white, // text/icon color
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  ),

  // Default styling for all TextField / TextFormField widgets
  inputDecorationTheme: InputDecorationTheme(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),

    // Default border (when not focused or in error)
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.border)),

    // Border when input is focused
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.primary)),

    // Border when input has error
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.danger)),

    // Hint text styling (placeholder text)
    hintStyle: TextStyle(color: AppColors.muted),
  ),
);
