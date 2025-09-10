import 'package:flutter/material.dart';
import 'constants.dart';

class AppThemes {
  // Thème clair
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppConstants.primaryColor,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: AppConstants.backgroundColor,
    cardTheme: CardThemeData(
      color: AppConstants.cardColor,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: AppConstants.surfaceColor,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppConstants.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      iconTheme: IconThemeData(color: AppConstants.textPrimary),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        ),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        color: AppConstants.textPrimary,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      headlineMedium: TextStyle(
        color: AppConstants.textPrimary,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      titleLarge: TextStyle(
        color: AppConstants.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      titleMedium: TextStyle(
        color: AppConstants.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      bodyLarge: TextStyle(
        color: AppConstants.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.normal,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      bodyMedium: TextStyle(
        color: AppConstants.textSecondary,
        fontSize: 14,
        fontWeight: FontWeight.normal,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
    ),
  );

  // Thème sombre
  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppConstants.primaryColor,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: Color(0xFF121212),
    cardTheme: CardThemeData(
      color: Color(0xFF1E1E1E),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFF1E1E1E),
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      iconTheme: IconThemeData(color: Colors.white),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        padding: EdgeInsets.symmetric(
          horizontal: AppConstants.paddingLarge,
          vertical: AppConstants.paddingMedium,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        ),
        textStyle: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
        ),
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: AppConstants.primaryColor,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
      ),
    ),
    textTheme: TextTheme(
      headlineLarge: TextStyle(
        color: Colors.white,
        fontSize: 32,
        fontWeight: FontWeight.bold,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      headlineMedium: TextStyle(
        color: Colors.white,
        fontSize: 24,
        fontWeight: FontWeight.w600,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      titleLarge: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      titleMedium: TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w500,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      bodyLarge: TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.normal,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
      bodyMedium: TextStyle(
        color: Colors.grey[300],
        fontSize: 14,
        fontWeight: FontWeight.normal,
        // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
      ),
    ),
  );
} 