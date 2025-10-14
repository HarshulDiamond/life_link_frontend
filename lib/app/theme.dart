import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static ThemeData get lightTheme {
    final textTheme = GoogleFonts.figtreeTextTheme();
    final primaryColor = Colors.red.shade700;
    final activeColor = Colors.blue.shade700; // Active color changed to blue

    return ThemeData(
      primaryColor: primaryColor,
      colorScheme: ColorScheme.fromSwatch(primarySwatch: Colors.red)
          .copyWith(secondary: primaryColor),
      scaffoldBackgroundColor: Colors.grey.shade100,
      textTheme: textTheme.copyWith(
        displaySmall: textTheme.displaySmall
            ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        headlineMedium: textTheme.headlineMedium
            ?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        titleLarge: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold, color: const Color(0xFF333333)),
        bodyLarge: textTheme.bodyLarge?.copyWith(color: Colors.black54),
        labelLarge: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 1.0,
        scrolledUnderElevation: 1.0,
        shadowColor: Colors.black26,
        iconTheme: const IconThemeData(color: Colors.black),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: Colors.black),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: activeColor, width: 1.5), // Using blue for focus
        ),
        labelStyle: textTheme.bodyLarge?.copyWith(color: Colors.grey.shade700),
        floatingLabelStyle:
        textTheme.bodyLarge?.copyWith(color: activeColor), // Using blue for floating label
        contentPadding:
        const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: activeColor,
        selectionColor: activeColor.withOpacity(0.3),
        selectionHandleColor: activeColor,
      ),
      cardTheme: CardTheme(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: BorderSide(color: Colors.grey.shade200),
        ),
      ),
    );
  }
}

