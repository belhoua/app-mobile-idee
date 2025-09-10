import 'package:flutter/material.dart';

class Category {
  final String name;
  final String displayName;
  final IconData icon;
  final Color color;
  final String description;

  const Category({
    required this.name,
    required this.displayName,
    required this.icon,
    required this.color,
    required this.description,
  });

  // Liste des catégories disponibles
  static const List<Category> categories = [
    Category(
      name: 'business',
      displayName: 'Business/Startup',
      icon: Icons.business,
      color: Color(0xFF2196F3),
      description: 'Idées d\'entreprise et modèles économiques',
    ),
    Category(
      name: 'creativity',
      displayName: 'Créativité/Art',
      icon: Icons.palette,
      color: Color(0xFFE91E63),
      description: 'Projets artistiques et créatifs',
    ),
    Category(
      name: 'technology',
      displayName: 'Technologie',
      icon: Icons.computer,
      color: Color(0xFF9C27B0),
      description: 'Apps, sites web et gadgets innovants',
    ),
    Category(
      name: 'hobbies',
      displayName: 'Loisirs/Hobbies',
      icon: Icons.sports_esports,
      color: Color(0xFFFF9800),
      description: 'Activités weekend et nouveaux hobbies',
    ),
    Category(
      name: 'cooking',
      displayName: 'Cuisine',
      icon: Icons.restaurant,
      color: Color(0xFF4CAF50),
      description: 'Recettes créatives et fusion culinaire',
    ),
    Category(
      name: 'travel',
      displayName: 'Voyage',
      icon: Icons.flight,
      color: Color(0xFF00BCD4),
      description: 'Destinations et activités locales',
    ),
    Category(
      name: 'fitness',
      displayName: 'Fitness/Sport',
      icon: Icons.fitness_center,
      color: Color(0xFFFF5722),
      description: 'Exercices originaux et défis sportifs',
    ),
    Category(
      name: 'diy',
      displayName: 'DIY/Bricolage',
      icon: Icons.build,
      color: Color(0xFF795548),
      description: 'Projets maison et upcycling',
    ),
    Category(
      name: 'social',
      displayName: 'Social/Events',
      icon: Icons.people,
      color: Color(0xFF607D8B),
      description: 'Idées de soirées et activités de groupe',
    ),
    Category(
      name: 'education',
      displayName: 'Éducation',
      icon: Icons.school,
      color: Color(0xFF3F51B5),
      description: 'Méthodes d\'apprentissage et projets étudiants',
    ),
  ];

  // Trouver une catégorie par son nom
  static Category? findByName(String name) {
    try {
      return categories.firstWhere((category) => category.name == name);
    } catch (e) {
      return null;
    }
  }
} 