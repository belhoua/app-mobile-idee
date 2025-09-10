import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/idea.dart';
import '../services/api_service.dart';

class FavoritesProvider extends ChangeNotifier {
  static const String _favoritesKey = 'favorites';
  
  List<Idea> _favorites = [];
  
  List<Idea> get favorites => _favorites;
  
  FavoritesProvider() {
    _loadFavorites();
  }
  
  Future<void> _loadFavorites() async {
    try {
      // Essayer d'abord l'API
      _favorites = await ApiService.getFavorites();
      notifyListeners();
    } catch (e) {
      // Fallback vers SharedPreferences
      try {
        final prefs = await SharedPreferences.getInstance();
        final favoritesJson = prefs.getStringList(_favoritesKey) ?? [];
        
        _favorites = favoritesJson.map((json) {
          final map = jsonDecode(json);
          return Idea.fromMap(map);
        }).toList();
        
        notifyListeners();
      } catch (e) {
        print('Erreur lors du chargement des favoris: $e');
      }
    }
  }
  
  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = _favorites.map((idea) => jsonEncode(idea.toMap())).toList();
      await prefs.setStringList(_favoritesKey, favoritesJson);
    } catch (e) {
      print('Erreur lors de la sauvegarde des favoris: $e');
    }
  }
  
  bool isFavorite(Idea idea) {
    return _favorites.any((fav) => fav.id == idea.id || 
        (fav.title == idea.title && fav.description == idea.description));
  }
  
  Future<void> toggleFavorite(Idea idea) async {
    try {
      if (isFavorite(idea)) {
        // Retirer des favoris via API
        if (idea.id != null) {
          await ApiService.removeFromFavorites(idea.id!);
        }
        _favorites.removeWhere((fav) => fav.id == idea.id || 
            (fav.title == idea.title && fav.description == idea.description));
      } else {
        // Ajouter aux favoris via API
        if (idea.id != null) {
          await ApiService.addToFavorites(idea.id!);
        }
        // Créer une copie avec un ID unique si l'idée n'en a pas
        final ideaToAdd = idea.id != null ? idea : idea.copyWith(id: DateTime.now().millisecondsSinceEpoch);
        _favorites.add(ideaToAdd);
      }
      
      // Sauvegarder localement aussi
      await _saveFavorites();
      notifyListeners();
    } catch (e) {
      // Fallback vers le comportement local
      if (isFavorite(idea)) {
        _favorites.removeWhere((fav) => fav.id == idea.id || 
            (fav.title == idea.title && fav.description == idea.description));
      } else {
        final ideaToAdd = idea.id != null ? idea : idea.copyWith(id: DateTime.now().millisecondsSinceEpoch);
        _favorites.add(ideaToAdd);
      }
      
      await _saveFavorites();
      notifyListeners();
    }
  }
  
  Future<void> removeFavorite(Idea idea) async {
    _favorites.removeWhere((fav) => fav.id == idea.id || 
        (fav.title == idea.title && fav.description == idea.description));
    
    await _saveFavorites();
    notifyListeners();
  }
  
  Future<void> clearAllFavorites() async {
    _favorites.clear();
    await _saveFavorites();
    notifyListeners();
  }
  
  int get favoritesCount => _favorites.length;
} 