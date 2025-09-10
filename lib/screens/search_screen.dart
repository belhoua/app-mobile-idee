import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../utils/constants.dart';
import '../widgets/search_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Idea> _searchResults = [];
  bool _hasSearched = false;
  final GlobalKey<SearchWidgetState> _searchWidgetKey = GlobalKey<SearchWidgetState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Recherche'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          if (_hasSearched)
            IconButton(
              onPressed: _clearSearch,
              icon: Icon(Icons.clear_all),
              tooltip: 'Effacer la recherche',
            ),
        ],
      ),
      body: Column(
        children: [
          // Widget de recherche
          SearchWidget(
            key: _searchWidgetKey,
            onSearchResults: (results) {
              setState(() {
                _searchResults = results;
                _hasSearched = true;
              });
            },
          ),

          // Résultats de recherche
          Expanded(
            child: SingleChildScrollView(
              child: _hasSearched
                  ? SearchResultsWidget(
                      results: _searchResults,
                      onFavorite: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppConstants.ideaSavedMessage),
                            backgroundColor: AppConstants.primaryColor,
                          ),
                        );
                      },
                      onShare: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(AppConstants.ideaSharedMessage),
                            backgroundColor: AppConstants.primaryColor,
                          ),
                        );
                      },
                    )
                  : _buildSearchSuggestions(),
            ),
          ),
        ],
      ),
    );
  }

  void _clearSearch() {
    setState(() {
      _searchResults = [];
      _hasSearched = false;
    });
  }

  Widget _buildSearchSuggestions() {
    return Container(
      padding: EdgeInsets.all(AppConstants.paddingLarge),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Suggestions de recherche',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppConstants.paddingMedium),
          
          // Catégories populaires
          Text(
            'Catégories populaires',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppConstants.paddingSmall),
          Wrap(
            spacing: AppConstants.paddingSmall,
            runSpacing: AppConstants.paddingSmall,
            children: [
              _buildSuggestionChip('Business', Icons.business, AppConstants.primaryColor),
              _buildSuggestionChip('Créativité', Icons.palette, Colors.pink),
              _buildSuggestionChip('Technologie', Icons.computer, Colors.purple),
              _buildSuggestionChip('Cuisine', Icons.restaurant, Colors.green),
              _buildSuggestionChip('Voyage', Icons.flight, Colors.blue),
              _buildSuggestionChip('Fitness', Icons.fitness_center, Colors.orange),
            ],
          ),

          SizedBox(height: AppConstants.paddingMedium),

          // Difficultés
          Text(
            'Par difficulté',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppConstants.paddingSmall),
          Wrap(
            spacing: AppConstants.paddingSmall,
            runSpacing: AppConstants.paddingSmall,
            children: [
              _buildSuggestionChip('Facile', Icons.star, AppConstants.easyColor),
              _buildSuggestionChip('Moyen', Icons.star_half, AppConstants.mediumColor),
              _buildSuggestionChip('Difficile', Icons.star_border, AppConstants.hardColor),
            ],
          ),

          SizedBox(height: AppConstants.paddingMedium),

          // Budgets
          Text(
            'Par budget',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(height: AppConstants.paddingSmall),
          Wrap(
            spacing: AppConstants.paddingSmall,
            runSpacing: AppConstants.paddingSmall,
            children: [
              _buildSuggestionChip('Gratuit', Icons.money_off, AppConstants.freeColor),
              _buildSuggestionChip('Peu cher', Icons.attach_money, AppConstants.cheapColor),
              _buildSuggestionChip('Investissement', Icons.account_balance, AppConstants.investmentColor),
            ],
          ),

          SizedBox(height: AppConstants.paddingMedium),

          // Conseils de recherche
          Container(
            padding: EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              border: Border.all(color: AppConstants.primaryColor.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.lightbulb, color: AppConstants.primaryColor, size: 20),
                    SizedBox(width: AppConstants.paddingSmall),
                    Text(
                      'Conseils de recherche',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: AppConstants.paddingSmall),
                Text(
                  '• Utilisez des mots-clés simples\n• Combinez avec les filtres\n• Essayez différentes catégories\n• Explorez par difficulté ou budget',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                  ),
                ),
              ],
            ),
          ),
          
          SizedBox(height: AppConstants.paddingLarge),
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(String label, IconData icon, Color color) {
    return ActionChip(
      avatar: Icon(icon, color: color, size: 16),
      label: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
      backgroundColor: color.withOpacity(0.1),
      onPressed: () {
        _performSuggestionSearch(label);
      },
    );
  }

  void _performSuggestionSearch(String suggestion) {
    // Mapper les suggestions françaises aux catégories du service
    Map<String, String> suggestionToCategory = {
      'Business': 'business',
      'Créativité': 'creativity',
      'Technologie': 'technology',
      'Cuisine': 'cooking',
      'Voyage': 'travel',
      'Fitness': 'fitness',
      'Facile': 'Facile',
      'Moyen': 'Moyen',
      'Difficile': 'Difficile',
      'Gratuit': 'Gratuit',
      'Peu cher': 'Peu cher',
      'Investissement': 'Investissement',
    };

    String? category = suggestionToCategory[suggestion];
    
    if (category != null) {
      // Déclencher la recherche via le SearchWidget
      _searchWidgetKey.currentState?.performSuggestionSearch(category, suggestion);
    }
  }
} 