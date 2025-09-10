import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/idea.dart';
import '../services/idea_service.dart';
import '../utils/constants.dart';

class SearchWidget extends StatefulWidget {
  final Function(List<Idea>) onSearchResults;

  const SearchWidget({
    Key? key,
    required this.onSearchResults,
  }) : super(key: key);

  @override
  State<SearchWidget> createState() => SearchWidgetState();
}

class SearchWidgetState extends State<SearchWidget> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  List<Idea> _searchResults = [];
  bool _isSearching = false;
  String _selectedCategory = '';
  String _selectedDifficulty = '';
  String _selectedBudget = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _performSearch();
  }

  void _performSearch() {
    final query = _searchController.text.toLowerCase().trim();
    
    if (query.isEmpty && _selectedCategory.isEmpty && 
        _selectedDifficulty.isEmpty && _selectedBudget.isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      widget.onSearchResults([]);
      return;
    }

    setState(() {
      _isSearching = true;
    });

    // Simuler un délai de recherche
    Future.delayed(Duration(milliseconds: 300), () {
      List<Idea> allIdeas = IdeaService.getAllIdeas();
      List<Idea> filteredIdeas = [];

      for (Idea idea in allIdeas) {
        bool matchesQuery = query.isEmpty || 
            idea.title.toLowerCase().contains(query) ||
            idea.description.toLowerCase().contains(query) ||
            idea.category.toLowerCase().contains(query);

        bool matchesCategory = _selectedCategory.isEmpty || 
            idea.category == _selectedCategory;

        bool matchesDifficulty = _selectedDifficulty.isEmpty || 
            idea.difficulty == _selectedDifficulty;

        bool matchesBudget = _selectedBudget.isEmpty || 
            idea.budget == _selectedBudget;

        if (matchesQuery && matchesCategory && matchesDifficulty && matchesBudget) {
          filteredIdeas.add(idea);
        }
      }

      setState(() {
        _searchResults = filteredIdeas;
        _isSearching = false;
      });

      widget.onSearchResults(filteredIdeas);
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _selectedCategory = '';
    _selectedDifficulty = '';
    _selectedBudget = '';
    setState(() {
      _searchResults = [];
      _isSearching = false;
    });
    widget.onSearchResults([]);
  }

  void performSuggestionSearch(String value, String displayValue) {
    // Déterminer le type de suggestion et appliquer le filtre approprié
    if (['business', 'creativity', 'technology', 'hobbies', 'cooking', 'travel', 'fitness', 'diy', 'social', 'education'].contains(value)) {
      // C'est une catégorie
      setState(() {
        _selectedCategory = value;
        // Ne pas effacer les autres filtres pour permettre la combinaison
      });
    } else if (['Facile', 'Moyen', 'Difficile'].contains(value)) {
      // C'est une difficulté
      setState(() {
        _selectedDifficulty = value;
        // Ne pas effacer les autres filtres pour permettre la combinaison
      });
    } else if (['Gratuit', 'Peu cher', 'Investissement'].contains(value)) {
      // C'est un budget
      setState(() {
        _selectedBudget = value;
        // Ne pas effacer les autres filtres pour permettre la combinaison
      });
    }
    
    // Effectuer la recherche avec le nouveau filtre
    _performSearch();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Barre de recherche
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  decoration: InputDecoration(
                    hintText: 'Rechercher des idées...',
                    prefixIcon: Icon(Icons.search, color: AppConstants.primaryColor),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: Icon(Icons.clear),
                            onPressed: _clearSearch,
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                      borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                      borderSide: BorderSide(color: AppConstants.primaryColor),
                    ),
                  ),
                  onSubmitted: (value) {
                    _performSearch();
                  },
                ),
              ),
              if (_isSearching)
                Padding(
                  padding: EdgeInsets.only(left: AppConstants.paddingMedium),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(AppConstants.primaryColor),
                    ),
                  ),
                ),
            ],
          ),

          SizedBox(height: AppConstants.paddingMedium),

          // Filtres
          Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _buildFilterDropdown(
                      'Catégorie',
                      _selectedCategory,
                      ['', 'business', 'creativity', 'technology', 'hobbies', 'cooking', 'travel', 'fitness', 'diy', 'social', 'education'],
                      ['Toutes', 'Business', 'Créativité', 'Technologie', 'Loisirs', 'Cuisine', 'Voyage', 'Fitness', 'DIY', 'Social', 'Éducation'],
                      (value) {
                        setState(() {
                          _selectedCategory = value;
                        });
                        _performSearch();
                      },
                    ),
                  ),
                  SizedBox(width: AppConstants.paddingSmall),
                  Expanded(
                    child: _buildFilterDropdown(
                      'Difficulté',
                      _selectedDifficulty,
                      ['', 'Facile', 'Moyen', 'Difficile'],
                      ['Toutes', 'Facile', 'Moyen', 'Difficile'],
                      (value) {
                        setState(() {
                          _selectedDifficulty = value;
                        });
                        _performSearch();
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: AppConstants.paddingSmall),
              Row(
                children: [
                  Expanded(
                    child: _buildFilterDropdown(
                      'Budget',
                      _selectedBudget,
                      ['', 'Gratuit', 'Peu cher', 'Investissement'],
                      ['Tous', 'Gratuit', 'Peu cher', 'Investissement'],
                      (value) {
                        setState(() {
                          _selectedBudget = value;
                        });
                        _performSearch();
                      },
                    ),
                  ),
                  SizedBox(width: AppConstants.paddingSmall),
                  Expanded(child: SizedBox()), // Espace vide pour équilibrer
                ],
              ),
            ],
          ),

          // Filtres actifs
          if (_selectedCategory.isNotEmpty || _selectedDifficulty.isNotEmpty || _selectedBudget.isNotEmpty) ...[
            SizedBox(height: AppConstants.paddingMedium),
            Wrap(
              spacing: AppConstants.paddingSmall,
              runSpacing: AppConstants.paddingSmall,
              children: [
                if (_selectedCategory.isNotEmpty)
                  _buildActiveFilterChip('Catégorie: ${_getCategoryDisplayName(_selectedCategory)}', () {
                    setState(() {
                      _selectedCategory = '';
                    });
                    _performSearch();
                  }),
                if (_selectedDifficulty.isNotEmpty)
                  _buildActiveFilterChip('Difficulté: $_selectedDifficulty', () {
                    setState(() {
                      _selectedDifficulty = '';
                    });
                    _performSearch();
                  }),
                if (_selectedBudget.isNotEmpty)
                  _buildActiveFilterChip('Budget: $_selectedBudget', () {
                    setState(() {
                      _selectedBudget = '';
                    });
                    _performSearch();
                  }),
              ],
            ),
          ],

          // Résultats de recherche
          if (_searchResults.isNotEmpty) ...[
            SizedBox(height: AppConstants.paddingMedium),
            Row(
              children: [
                Text(
                  '${_searchResults.length} résultat${_searchResults.length > 1 ? 's' : ''} trouvé${_searchResults.length > 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                  ),
                ),
                Spacer(),
                TextButton(
                  onPressed: _clearSearch,
                  child: Text(
                    'Effacer',
                    style: TextStyle(color: AppConstants.primaryColor),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String selectedValue,
    List<String> values,
    List<String> displayValues,
    Function(String) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: selectedValue.isEmpty ? null : selectedValue,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
          borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
          borderSide: BorderSide(color: AppConstants.primaryColor),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      items: values.asMap().entries.map((entry) {
        int index = entry.key;
        String value = entry.value;
        return DropdownMenuItem<String>(
          value: value.isEmpty ? null : value,
          child: Text(
            displayValues[index],
            style: TextStyle(fontSize: 12),
          ),
        );
      }).toList(),
      onChanged: (value) {
        onChanged(value ?? '');
      },
      icon: Icon(Icons.arrow_drop_down, color: AppConstants.primaryColor),
      dropdownColor: Theme.of(context).cardColor,
    );
  }

  Widget _buildActiveFilterChip(String label, VoidCallback onRemove) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppConstants.primaryColor.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppConstants.primaryColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: Icon(
              Icons.close,
              size: 16,
              color: AppConstants.primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  String _getCategoryDisplayName(String category) {
    Map<String, String> categoryNames = {
      'business': 'Business',
      'creativity': 'Créativité',
      'technology': 'Technologie',
      'hobbies': 'Loisirs',
      'cooking': 'Cuisine',
      'travel': 'Voyage',
      'fitness': 'Fitness',
      'diy': 'DIY',
      'social': 'Social',
      'education': 'Éducation',
    };
    return categoryNames[category] ?? category;
  }
}

class SearchResultsWidget extends StatelessWidget {
  final List<Idea> results;
  final VoidCallback? onFavorite;
  final VoidCallback? onShare;

  const SearchResultsWidget({
    Key? key,
    required this.results,
    this.onFavorite,
    this.onShare,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (results.isEmpty) {
      return Container(
        padding: EdgeInsets.all(AppConstants.paddingLarge),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.search_off,
                size: 64,
                color: Colors.grey.withOpacity(0.5),
              ),
              SizedBox(height: AppConstants.paddingMedium),
              Text(
                'Aucun résultat trouvé',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.grey.withOpacity(0.7),
                ),
              ),
              Text(
                'Essayez de modifier vos critères de recherche',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey.withOpacity(0.5),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final idea = results[index];
        return Container(
          margin: EdgeInsets.only(bottom: AppConstants.paddingMedium),
          padding: EdgeInsets.all(AppConstants.paddingMedium),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
            border: Border.all(color: Colors.grey.withOpacity(0.2)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      idea.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: onFavorite,
                        icon: Icon(
                          Icons.favorite_border,
                          color: Colors.red,
                          size: 20,
                        ),
                      ),
                      IconButton(
                        onPressed: onShare,
                        icon: Icon(
                          Icons.share,
                          color: AppConstants.primaryColor,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: AppConstants.paddingSmall),
              Text(
                idea.description,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              SizedBox(height: AppConstants.paddingSmall),
              Row(
                children: [
                  _buildChip(idea.category, AppConstants.primaryColor),
                  SizedBox(width: AppConstants.paddingSmall),
                  _buildChip(idea.difficulty, _getDifficultyColor(idea.difficulty)),
                  SizedBox(width: AppConstants.paddingSmall),
                  _buildChip(idea.budget, _getBudgetColor(idea.budget)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty) {
      case 'Facile':
        return AppConstants.easyColor;
      case 'Moyen':
        return AppConstants.mediumColor;
      case 'Difficile':
        return AppConstants.hardColor;
      default:
        return Colors.grey;
    }
  }

  Color _getBudgetColor(String budget) {
    switch (budget) {
      case 'Gratuit':
        return AppConstants.freeColor;
      case 'Peu cher':
        return AppConstants.cheapColor;
      case 'Investissement':
        return AppConstants.investmentColor;
      default:
        return Colors.grey;
    }
  }
} 