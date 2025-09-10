import 'package:flutter/material.dart';

class AppConstants {
  // Couleurs principales
  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color secondaryColor = Color(0xFF03DAC6);
  static const Color accentColor = Color(0xFFFF6B6B);
  
  // Couleurs de fond
  static const Color backgroundColor = Color(0xFFF8F9FA);
  static const Color surfaceColor = Color(0xFFFFFFFF);
  static const Color cardColor = Color(0xFFFFFFFF);
  
  // Couleurs de texte
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textLight = Color(0xFF999999);
  
  // Couleurs pour les difficultés
  static const Color easyColor = Color(0xFF4CAF50);
  static const Color mediumColor = Color(0xFFFF9800);
  static const Color hardColor = Color(0xFFF44336);
  
  // Couleurs pour les budgets
  static const Color freeColor = Color(0xFF4CAF50);
  static const Color cheapColor = Color(0xFFFF9800);
  static const Color investmentColor = Color(0xFF9C27B0);
  
  // Espacements
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  
  // Rayons de bordure
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  
  // Tailles d'icônes
  static const double iconSizeSmall = 16.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 32.0;
  
  // Textes de l'application
  static const String appName = 'Idée';
  static const String appTagline = 'Générateur d\'idées créatives';
  static const String generateButtonText = 'Générer une idée';
  static const String randomButtonText = 'Idée aléatoire';
  static const String favoritesTitle = 'Mes Favoris';
  static const String historyTitle = 'Historique';
  static const String categoriesTitle = 'Catégories';
  
  // Messages
  static const String noIdeasMessage = 'Aucune idée générée pour le moment';
  static const String noFavoritesMessage = 'Aucun favori pour le moment';
  static const String ideaSavedMessage = 'Idée sauvegardée dans les favoris';
  static const String ideaRemovedMessage = 'Idée retirée des favoris';
  static const String ideaSharedMessage = 'Idée partagée';
  
  // Difficultés
  static const List<String> difficulties = ['Facile', 'Moyen', 'Difficile'];
  
  // Budgets
  static const List<String> budgets = ['Gratuit', 'Peu cher', 'Investissement'];
  
  // Animations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
  
  // Base de données
  static const String databaseName = 'idee_database.db';
  static const int databaseVersion = 1;
} 