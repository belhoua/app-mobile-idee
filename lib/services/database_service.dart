import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/idea.dart';
import '../utils/constants.dart';

class DatabaseService {
  static Database? _database;

  // Obtenir l'instance de la base de données
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  // Initialiser la base de données
  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), AppConstants.databaseName);
    return await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _createTables,
    );
  }

  // Créer les tables
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ideas(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        category TEXT NOT NULL,
        difficulty TEXT NOT NULL,
        budget TEXT NOT NULL,
        isFavorite INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL
      )
    ''');
  }

  // Insérer une idée
  Future<int> insertIdea(Idea idea) async {
    final db = await database;
    return await db.insert('ideas', idea.toMap());
  }

  // Récupérer toutes les idées
  Future<List<Idea>> getAllIdeas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('ideas', orderBy: 'createdAt DESC');
    return List.generate(maps.length, (i) => Idea.fromMap(maps[i]));
  }

  // Récupérer les idées par catégorie
  Future<List<Idea>> getIdeasByCategory(String category) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ideas',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Idea.fromMap(maps[i]));
  }

  // Récupérer les favoris
  Future<List<Idea>> getFavoriteIdeas() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'ideas',
      where: 'isFavorite = ?',
      whereArgs: [1],
      orderBy: 'createdAt DESC',
    );
    return List.generate(maps.length, (i) => Idea.fromMap(maps[i]));
  }

  // Mettre à jour une idée
  Future<int> updateIdea(Idea idea) async {
    final db = await database;
    return await db.update(
      'ideas',
      idea.toMap(),
      where: 'id = ?',
      whereArgs: [idea.id],
    );
  }

  // Supprimer une idée
  Future<int> deleteIdea(int id) async {
    final db = await database;
    return await db.delete(
      'ideas',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Basculer le statut favori
  Future<int> toggleFavorite(int id, bool isFavorite) async {
    final db = await database;
    return await db.update(
      'ideas',
      {'isFavorite': isFavorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Supprimer toutes les idées
  Future<int> deleteAllIdeas() async {
    final db = await database;
    return await db.delete('ideas');
  }

  // Fermer la base de données
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
} 