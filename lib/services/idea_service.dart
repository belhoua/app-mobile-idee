import 'dart:math';
import '../models/idea.dart';
import '../models/category.dart';
import '../utils/constants.dart';
import 'api_service.dart';

class IdeaService {
  static final Random _random = Random();

  // Données d'idées par catégorie
  static final Map<String, List<Idea>> _ideasByCategory = {
    'business': [
      Idea(
        title: 'Service de location de plantes d\'intérieur',
        description: 'Créer un service de location de plantes d\'intérieur avec entretien inclus et rotation mensuelle',
        category: 'business',
        difficulty: 'Moyen',
        budget: 'Investissement',
      ),
      Idea(
        title: 'Plateforme de troc local',
        description: 'Application mobile pour échanger des objets et services entre voisins',
        category: 'business',
        difficulty: 'Facile',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Service de préparation de repas healthy',
        description: 'Livraison de repas équilibrés préparés par des nutritionnistes',
        category: 'business',
        difficulty: 'Difficile',
        budget: 'Investissement',
      ),
    ],
    'creativity': [
      Idea(
        title: 'Autoportrait en 3 couleurs',
        description: 'Peindre un autoportrait en utilisant seulement 3 couleurs primaires',
        category: 'creativity',
        difficulty: 'Facile',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Sculpture en matériaux recyclés',
        description: 'Créer une sculpture d\'animal en utilisant uniquement des matériaux recyclés',
        category: 'creativity',
        difficulty: 'Moyen',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Photographie urbaine abstraite',
        description: 'Série de photos mettant en valeur les formes géométriques de la ville',
        category: 'creativity',
        difficulty: 'Facile',
        budget: 'Gratuit',
      ),
    ],
    'technology': [
      Idea(
        title: 'App traducteur d\'aboiements',
        description: 'Application qui traduit les aboiements de chiens en émotions humaines',
        category: 'technology',
        difficulty: 'Difficile',
        budget: 'Investissement',
      ),
      Idea(
        title: 'Assistant de jardinage IA',
        description: 'App qui identifie les plantes et donne des conseils d\'entretien',
        category: 'technology',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Plateforme de micro-learning',
        description: 'App pour apprendre des compétences en sessions de 5 minutes',
        category: 'technology',
        difficulty: 'Moyen',
        budget: 'Investissement',
      ),
    ],
    'hobbies': [
      Idea(
        title: 'Collection de cartes postales vintage',
        description: 'Créer une collection de cartes postales anciennes de sa ville',
        category: 'hobbies',
        difficulty: 'Facile',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Apprentissage de la calligraphie',
        description: 'Maîtriser l\'art de la calligraphie japonaise ou arabe',
        category: 'hobbies',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Création de podcasts thématiques',
        description: 'Lancer un podcast sur un sujet passion avec des invités experts',
        category: 'hobbies',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
    ],
    'cooking': [
      Idea(
        title: 'Tacos fusion franco-japonais',
        description: 'Créer des tacos avec wasabi, fromage français et saumon fumé',
        category: 'cooking',
        difficulty: 'Facile',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Pâtisserie moléculaire',
        description: 'Expérimenter avec la cuisine moléculaire pour créer des desserts uniques',
        category: 'cooking',
        difficulty: 'Difficile',
        budget: 'Investissement',
      ),
      Idea(
        title: 'Menu de saison local',
        description: 'Créer un menu complet avec uniquement des produits locaux de saison',
        category: 'cooking',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
    ],
    'travel': [
      Idea(
        title: 'Weekend dans un village voisin',
        description: 'Explorer un village à moins de 50km de chez soi comme un touriste',
        category: 'travel',
        difficulty: 'Facile',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Road trip culinaire',
        description: 'Parcourir sa région en goûtant les spécialités locales',
        category: 'travel',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Voyage en mode minimaliste',
        description: 'Partir avec seulement un sac à dos de 10kg pour une semaine',
        category: 'travel',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
    ],
    'fitness': [
      Idea(
        title: 'Défi 30 jours de yoga',
        description: 'Pratiquer le yoga tous les jours pendant 30 jours avec des vidéos YouTube',
        category: 'fitness',
        difficulty: 'Facile',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Entraînement en escaliers',
        description: 'Monter et descendre les escaliers de son immeuble pendant 30 minutes',
        category: 'fitness',
        difficulty: 'Facile',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Sport urbain créatif',
        description: 'Inventer un nouveau sport utilisant les éléments urbains de sa ville',
        category: 'fitness',
        difficulty: 'Moyen',
        budget: 'Gratuit',
      ),
    ],
    'diy': [
      Idea(
        title: 'Mobilier en palettes',
        description: 'Créer une table basse ou des étagères avec des palettes recyclées',
        category: 'diy',
        difficulty: 'Moyen',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Jardin vertical d\'intérieur',
        description: 'Créer un système de jardinage vertical avec des bouteilles recyclées',
        category: 'diy',
        difficulty: 'Facile',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Lampes en matériaux naturels',
        description: 'Fabriquer des lampes avec du bois flotté et des LED',
        category: 'diy',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
    ],
    'social': [
      Idea(
        title: 'Soirée à thème culinaire',
        description: 'Organiser une soirée où chaque invité apporte un plat d\'un pays différent',
        category: 'social',
        difficulty: 'Facile',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Club de lecture en ligne',
        description: 'Créer un groupe de lecture virtuel avec des amis éloignés',
        category: 'social',
        difficulty: 'Facile',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Jeu de piste urbain',
        description: 'Organiser un jeu de piste dans sa ville avec des énigmes et des défis',
        category: 'social',
        difficulty: 'Moyen',
        budget: 'Gratuit',
      ),
    ],
    'education': [
      Idea(
        title: 'Apprentissage d\'une langue rare',
        description: 'Apprendre une langue rare comme le finnois ou le hongrois',
        category: 'education',
        difficulty: 'Difficile',
        budget: 'Peu cher',
      ),
      Idea(
        title: 'Cours de philosophie en ligne',
        description: 'Suivre un MOOC sur la philosophie antique et organiser des discussions',
        category: 'education',
        difficulty: 'Moyen',
        budget: 'Gratuit',
      ),
      Idea(
        title: 'Projet de recherche personnel',
        description: 'Conduire une mini-recherche sur un sujet qui passionne',
        category: 'education',
        difficulty: 'Moyen',
        budget: 'Peu cher',
      ),
    ],
  };

  // Générer une idée aléatoire
  static Future<Idea> generateRandomIdea() async {
    try {
      // Essayer d'abord l'API
      return await ApiService.generateRandomIdea();
    } catch (e) {
      // Fallback vers les données locales
      List<String> categories = _ideasByCategory.keys.toList();
      String randomCategory = categories[_random.nextInt(categories.length)];
      List<Idea> ideas = _ideasByCategory[randomCategory]!;
      return ideas[_random.nextInt(ideas.length)];
    }
  }

  // Générer une idée par catégorie
  static Future<Idea> generateIdeaByCategory(String category) async {
    try {
      // Essayer d'abord l'API
      return await ApiService.generateIdeaByCategory(category);
    } catch (e) {
      // Fallback vers les données locales
      List<Idea> ideas = _ideasByCategory[category] ?? [];
      if (ideas.isEmpty) {
        return await generateRandomIdea();
      }
      return ideas[_random.nextInt(ideas.length)];
    }
  }

  // Générer une idée avec filtres
  static Future<Idea> generateIdeaWithFilters({
    String? category,
    String? difficulty,
    String? budget,
  }) async {
    try {
      // Essayer d'abord l'API
      return await ApiService.generateIdeaWithFilters(
        category: category,
        difficulty: difficulty,
        budget: budget,
      );
    } catch (e) {
      // Fallback vers les données locales
      List<Idea> filteredIdeas = [];
      
      // Filtrer par catégorie
      if (category != null && _ideasByCategory.containsKey(category)) {
        filteredIdeas = _ideasByCategory[category]!;
      } else {
        // Toutes les idées
        for (List<Idea> ideas in _ideasByCategory.values) {
          filteredIdeas.addAll(ideas);
        }
      }
      
      // Filtrer par difficulté
      if (difficulty != null) {
        filteredIdeas = filteredIdeas.where((idea) => idea.difficulty == difficulty).toList();
      }
      
      // Filtrer par budget
      if (budget != null) {
        filteredIdeas = filteredIdeas.where((idea) => idea.budget == budget).toList();
      }
      
      // Si aucun résultat, retourner une idée aléatoire
      if (filteredIdeas.isEmpty) {
        return await generateRandomIdea();
      }
      
      return filteredIdeas[_random.nextInt(filteredIdeas.length)];
    }
  }

  // Obtenir toutes les idées d'une catégorie
  static Future<List<Idea>> getIdeasByCategory(String category) async {
    try {
      return await ApiService.getIdeasByCategory(category);
    } catch (e) {
      return _ideasByCategory[category] ?? [];
    }
  }

  // Obtenir toutes les idées
  static Future<List<Idea>> getAllIdeas() async {
    try {
      return await ApiService.getIdeas();
    } catch (e) {
      List<Idea> allIdeas = [];
      for (List<Idea> ideas in _ideasByCategory.values) {
        allIdeas.addAll(ideas);
      }
      return allIdeas;
    }
  }

  // Obtenir les statistiques
  static Map<String, int> getStatistics() {
    Map<String, int> stats = {};
    for (String category in _ideasByCategory.keys) {
      stats[category] = _ideasByCategory[category]!.length;
    }
    return stats;
  }
} 