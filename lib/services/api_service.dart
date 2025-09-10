import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../models/idea.dart';
import '../models/category.dart';
import '../utils/constants.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:3000/api';
  static const Duration timeout = Duration(seconds: 30);
  
  // Headers par défaut
  static Map<String, String> get _defaultHeaders => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // Vérifier la connectivité
  static Future<bool> isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  // Gestion des erreurs
  static String _handleError(dynamic error) {
    if (error is SocketException) {
      return 'Pas de connexion internet';
    } else if (error is HttpException) {
      return 'Erreur de connexion au serveur';
    } else if (error is FormatException) {
      return 'Erreur de format de données';
    } else {
      return 'Erreur inattendue: ${error.toString()}';
    }
  }

  // Requête GET générique
  static Future<Map<String, dynamic>> _get(String endpoint) async {
    if (!await isConnected()) {
      throw Exception('Pas de connexion internet');
    }

    try {
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: _defaultHeaders,
      ).timeout(timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw HttpException('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // Requête POST générique
  static Future<Map<String, dynamic>> _post(String endpoint, Map<String, dynamic> data) async {
    if (!await isConnected()) {
      throw Exception('Pas de connexion internet');
    }

    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: _defaultHeaders,
        body: jsonEncode(data),
      ).timeout(timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        throw HttpException('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // Requête PUT générique
  static Future<Map<String, dynamic>> _put(String endpoint, Map<String, dynamic> data) async {
    if (!await isConnected()) {
      throw Exception('Pas de connexion internet');
    }

    try {
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: _defaultHeaders,
        body: jsonEncode(data),
      ).timeout(timeout);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return jsonDecode(response.body);
      } else {
        throw HttpException('Erreur ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // Requête DELETE générique
  static Future<bool> _delete(String endpoint) async {
    if (!await isConnected()) {
      throw Exception('Pas de connexion internet');
    }

    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: _defaultHeaders,
      ).timeout(timeout);

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      throw Exception(_handleError(e));
    }
  }

  // === ENDPOINTS CATEGORIES ===

  // Récupérer toutes les catégories
  static Future<List<Category>> getCategories() async {
    try {
      final response = await _get('/categories');
      final List<dynamic> categoriesData = response['data'] ?? [];
      
      return categoriesData.map((data) => Category.fromMap(data)).toList();
    } catch (e) {
      // En cas d'erreur, retourner les catégories locales
      return Category.categories;
    }
  }

  // Récupérer une catégorie par ID
  static Future<Category?> getCategoryById(int id) async {
    try {
      final response = await _get('/categories/$id');
      return Category.fromMap(response['data']);
    } catch (e) {
      return null;
    }
  }

  // === ENDPOINTS IDEAS ===

  // Récupérer toutes les idées
  static Future<List<Idea>> getIdeas() async {
    try {
      final response = await _get('/ideas');
      final List<dynamic> ideasData = response['data'] ?? [];
      
      return ideasData.map((data) => Idea.fromMap(data)).toList();
    } catch (e) {
      // En cas d'erreur, retourner les idées locales
      return IdeaService.getAllIdeas();
    }
  }

  // Récupérer les idées par catégorie
  static Future<List<Idea>> getIdeasByCategory(String category) async {
    try {
      final response = await _get('/ideas/category/$category');
      final List<dynamic> ideasData = response['data'] ?? [];
      
      return ideasData.map((data) => Idea.fromMap(data)).toList();
    } catch (e) {
      // En cas d'erreur, retourner les idées locales
      return IdeaService.getIdeasByCategory(category);
    }
  }

  // Rechercher des idées
  static Future<List<Idea>> searchIdeas(String query) async {
    try {
      final response = await _get('/ideas/search?q=${Uri.encodeComponent(query)}');
      final List<dynamic> ideasData = response['data'] ?? [];
      
      return ideasData.map((data) => Idea.fromMap(data)).toList();
    } catch (e) {
      // En cas d'erreur, faire une recherche locale
      final allIdeas = IdeaService.getAllIdeas();
      return allIdeas.where((idea) => 
        idea.title.toLowerCase().contains(query.toLowerCase()) ||
        idea.description.toLowerCase().contains(query.toLowerCase())
      ).toList();
    }
  }

  // Générer une idée aléatoire
  static Future<Idea> generateRandomIdea() async {
    try {
      final response = await _get('/ideas/random');
      return Idea.fromMap(response['data']);
    } catch (e) {
      // En cas d'erreur, utiliser le service local
      return IdeaService.generateRandomIdea();
    }
  }

  // Générer une idée par catégorie
  static Future<Idea> generateIdeaByCategory(String category) async {
    try {
      final response = await _get('/ideas/random?category=$category');
      return Idea.fromMap(response['data']);
    } catch (e) {
      // En cas d'erreur, utiliser le service local
      return IdeaService.generateIdeaByCategory(category);
    }
  }

  // Générer une idée avec filtres
  static Future<Idea> generateIdeaWithFilters({
    String? category,
    String? difficulty,
    String? budget,
  }) async {
    try {
      String endpoint = '/ideas/random?';
      List<String> params = [];
      
      if (category != null) params.add('category=$category');
      if (difficulty != null) params.add('difficulty=$difficulty');
      if (budget != null) params.add('budget=$budget');
      
      endpoint += params.join('&');
      
      final response = await _get(endpoint);
      return Idea.fromMap(response['data']);
    } catch (e) {
      // En cas d'erreur, utiliser le service local
      return IdeaService.generateIdeaWithFilters(
        category: category,
        difficulty: difficulty,
        budget: budget,
      );
    }
  }

  // Créer une nouvelle idée
  static Future<Idea> createIdea(Idea idea) async {
    try {
      final response = await _post('/ideas', idea.toMap());
      return Idea.fromMap(response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'idée: ${e.toString()}');
    }
  }

  // Mettre à jour une idée
  static Future<Idea> updateIdea(Idea idea) async {
    try {
      final response = await _put('/ideas/${idea.id}', idea.toMap());
      return Idea.fromMap(response['data']);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'idée: ${e.toString()}');
    }
  }

  // Supprimer une idée
  static Future<bool> deleteIdea(int id) async {
    try {
      return await _delete('/ideas/$id');
    } catch (e) {
      throw Exception('Erreur lors de la suppression de l\'idée: ${e.toString()}');
    }
  }

  // === ENDPOINTS FAVORIS ===

  // Récupérer les favoris
  static Future<List<Idea>> getFavorites() async {
    try {
      final response = await _get('/favorites');
      final List<dynamic> ideasData = response['data'] ?? [];
      
      return ideasData.map((data) => Idea.fromMap(data)).toList();
    } catch (e) {
      // En cas d'erreur, retourner une liste vide
      return [];
    }
  }

  // Ajouter aux favoris
  static Future<bool> addToFavorites(int ideaId) async {
    try {
      final response = await _post('/favorites/$ideaId', {});
      return response['success'] ?? false;
    } catch (e) {
      return false;
    }
  }

  // Retirer des favoris
  static Future<bool> removeFromFavorites(int ideaId) async {
    try {
      return await _delete('/favorites/$ideaId');
    } catch (e) {
      return false;
    }
  }

  // === ENDPOINTS STATISTIQUES ===

  // Récupérer les statistiques
  static Future<Map<String, dynamic>> getStatistics() async {
    try {
      final response = await _get('/analytics/stats');
      return response['data'] ?? {};
    } catch (e) {
      return {
        'totalIdeas': 0,
        'totalFavorites': 0,
        'categoriesCount': 0,
      };
    }
  }

  // === ENDPOINTS AUTHENTIFICATION ===

  // Connexion
  static Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _post('/auth/login', {
        'email': email,
        'password': password,
      });
      return response['data'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors de la connexion: ${e.toString()}');
    }
  }

  // Inscription
  static Future<Map<String, dynamic>> register(Map<String, dynamic> userData) async {
    try {
      final response = await _post('/auth/register', userData);
      return response['data'] ?? {};
    } catch (e) {
      throw Exception('Erreur lors de l\'inscription: ${e.toString()}');
    }
  }

  // Vérifier le token
  static Future<bool> verifyToken(String token) async {
    try {
      final response = await _get('/auth/verify');
      return response['valid'] ?? false;
    } catch (e) {
      return false;
    }
  }
}
