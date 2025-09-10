import 'package:flutter/material.dart';
import '../models/idea.dart';
import '../services/idea_service.dart';
import '../utils/constants.dart';
import 'idea_card.dart';

class IdeaSearchDelegate extends SearchDelegate<String> {
  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.arrow_back),
      onPressed: () {
        close(context, '');
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _buildSearchResults();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _buildSearchResults();
  }

  Widget _buildSearchResults() {
    if (query.isEmpty) {
      return _buildSuggestionsList();
    }

    final allIdeas = IdeaService.getAllIdeas();
    final filteredIdeas = allIdeas.where((idea) {
      final queryLower = query.toLowerCase();
      return idea.title.toLowerCase().contains(queryLower) ||
             idea.description.toLowerCase().contains(queryLower) ||
             idea.category.toLowerCase().contains(queryLower) ||
             idea.difficulty.toLowerCase().contains(queryLower) ||
             idea.budget.toLowerCase().contains(queryLower);
    }).toList();

    if (filteredIdeas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: Colors.grey.withOpacity(0.5),
            ),
            SizedBox(height: AppConstants.paddingLarge),
            Text(
              'Aucun résultat trouvé',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey.withOpacity(0.7),
              ),
            ),
            SizedBox(height: AppConstants.paddingSmall),
            Text(
              'Essayez avec d\'autres mots-clés',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.withOpacity(0.5),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: filteredIdeas.length,
      itemBuilder: (context, index) {
        final idea = filteredIdeas[index];
        return IdeaCard(
          idea: idea,
          index: index,
          showActions: true,
          onFavorite: () {
            // TODO: Implémenter la fonctionnalité de favoris
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppConstants.ideaSavedMessage),
                backgroundColor: AppConstants.primaryColor,
              ),
            );
          },
          onShare: () {
            // TODO: Implémenter le partage
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppConstants.ideaSharedMessage),
                backgroundColor: AppConstants.primaryColor,
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSuggestionsList() {
    final suggestions = [
      'Business',
      'Créativité',
      'Technologie',
      'Cuisine',
      'Voyage',
      'Fitness',
      'DIY',
      'Social',
      'Éducation',
      'Facile',
      'Moyen',
      'Difficile',
      'Gratuit',
      'Peu cher',
      'Investissement',
    ];

    return ListView.builder(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = suggestions[index];
        return ListTile(
          leading: Icon(Icons.search, color: AppConstants.primaryColor),
          title: Text(suggestion),
          onTap: () {
            query = suggestion;
            showResults(context);
          },
        );
      },
    );
  }

  @override
  String get searchFieldLabel => 'Rechercher des idées...';

  @override
  ThemeData appBarTheme(BuildContext context) {
    return Theme.of(context).copyWith(
      appBarTheme: AppBarTheme(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        iconTheme: IconThemeData(color: AppConstants.primaryColor),
        titleTextStyle: TextStyle(
          color: AppConstants.primaryColor,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
} 