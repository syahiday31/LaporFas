import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF286BCC);
  static const darkBlue = Color(0xFF1D5CBE);
  static const yellow = Color(0xFFFEC31D);
  static const background = Color(0xFFF5F8FF);
  static const border = Color(0xFF8EB5FF);
  static const muted = Color(0xFF7898CB);
  static const text = Color(0xFF343E4C);
  static const skyline = Color(0xFFDCE9FF);
}

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.background,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
    textTheme: ThemeData.light().textTheme.apply(
      fontFamily: GoogleFonts.poppins().fontFamily,
    ),
  );
}
