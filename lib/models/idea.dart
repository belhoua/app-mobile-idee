class Idea {
  final int? id;
  final String title;
  final String description;
  final String category;
  final String difficulty; // 'Facile', 'Moyen', 'Difficile'
  final String budget; // 'Gratuit', 'Peu cher', 'Investissement'
  final bool isFavorite;
  final DateTime createdAt;

  Idea({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.budget,
    this.isFavorite = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Conversion pour la base de données
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'category': category,
      'difficulty': difficulty,
      'budget': budget,
      'isFavorite': isFavorite ? 1 : 0,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // Création depuis la base de données
  factory Idea.fromMap(Map<String, dynamic> map) {
    return Idea(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      difficulty: map['difficulty'],
      budget: map['budget'],
      isFavorite: map['isFavorite'] == 1,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
    );
  }

  // Copie avec modifications
  Idea copyWith({
    int? id,
    String? title,
    String? description,
    String? category,
    String? difficulty,
    String? budget,
    bool? isFavorite,
    DateTime? createdAt,
  }) {
    return Idea(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      budget: budget ?? this.budget,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
    );
  }
} 