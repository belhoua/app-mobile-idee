import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/idea.dart';
import '../providers/favorites_provider.dart';
import '../utils/constants.dart';
import '../widgets/idea_card.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mes Favoris'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          Consumer<FavoritesProvider>(
            builder: (context, favoritesProvider, child) {
              if (favoritesProvider.favorites.isNotEmpty) {
                return IconButton(
                  onPressed: () => _showClearDialog(context),
                  icon: Icon(Icons.clear_all),
                  tooltip: 'Effacer tous les favoris',
                );
              }
              return SizedBox.shrink();
            },
          ),
        ],
      ),
      body: Consumer<FavoritesProvider>(
        builder: (context, favoritesProvider, child) {
          if (favoritesProvider.favorites.isEmpty) {
            return _buildEmptyState();
          }
          
          return _buildFavoritesList(favoritesProvider);
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 80,
            color: Colors.grey.withOpacity(0.5),
          ),
          SizedBox(height: AppConstants.paddingLarge),
          Text(
            'Aucun favori',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: Colors.grey.withOpacity(0.7),
            ),
          ),
          SizedBox(height: AppConstants.paddingMedium),
          Text(
            'Les idées que vous aimez apparaîtront ici',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppConstants.paddingLarge),
          Container(
            padding: EdgeInsets.all(AppConstants.paddingMedium),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
              border: Border.all(color: AppConstants.primaryColor.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.lightbulb,
                  color: AppConstants.primaryColor,
                  size: 32,
                ),
                SizedBox(height: AppConstants.paddingSmall),
                Text(
                  'Comment ajouter des favoris',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppConstants.primaryColor,
                  ),
                ),
                SizedBox(height: AppConstants.paddingSmall),
                Text(
                  '1. Générez une idée\n2. Cliquez sur le cœur\n3. Elle apparaîtra ici',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppConstants.primaryColor.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoritesList(FavoritesProvider favoritesProvider) {
    return ListView.builder(
      padding: EdgeInsets.all(AppConstants.paddingMedium),
      itemCount: favoritesProvider.favorites.length,
      itemBuilder: (context, index) {
        final idea = favoritesProvider.favorites[index];
        return Container(
          margin: EdgeInsets.only(bottom: AppConstants.paddingMedium),
          child: IdeaCard(
            idea: idea,
            onFavorite: () => favoritesProvider.toggleFavorite(idea),
            onShare: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(AppConstants.ideaSharedMessage),
                  backgroundColor: AppConstants.primaryColor,
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Effacer tous les favoris'),
        content: Text('Êtes-vous sûr de vouloir supprimer tous vos favoris ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              final favoritesProvider = Provider.of<FavoritesProvider>(context, listen: false);
              favoritesProvider.clearAllFavorites();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Tous les favoris ont été supprimés'),
                  backgroundColor: Colors.red,
                ),
              );
            },
            child: Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
} 