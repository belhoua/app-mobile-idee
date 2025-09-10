import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../models/idea.dart';
import '../models/category.dart';
import '../providers/favorites_provider.dart';
import '../utils/constants.dart';

class IdeaCard extends StatelessWidget {
  final Idea idea;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onShare;
  final int index;
  final bool showActions;

  const IdeaCard({
    Key? key,
    required this.idea,
    this.onTap,
    this.onFavorite,
    this.onShare,
    this.index = 0,
    this.showActions = true,
  }) : super(key: key);

  Color _getDifficultyColor() {
    switch (idea.difficulty) {
      case 'Facile':
        return AppConstants.easyColor;
      case 'Moyen':
        return AppConstants.mediumColor;
      case 'Difficile':
        return AppConstants.hardColor;
      default:
        return AppConstants.mediumColor;
    }
  }

  Color _getBudgetColor() {
    switch (idea.budget) {
      case 'Gratuit':
        return AppConstants.freeColor;
      case 'Peu cher':
        return AppConstants.cheapColor;
      case 'Investissement':
        return AppConstants.investmentColor;
      default:
        return AppConstants.cheapColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = Category.findByName(idea.category);
    
    return AnimationConfiguration.staggeredList(
      position: index,
      duration: AppConstants.animationDuration,
      child: SlideAnimation(
        verticalOffset: 50.0,
        child: FadeInAnimation(
          child: Container(
            margin: EdgeInsets.symmetric(
              horizontal: AppConstants.paddingMedium,
              vertical: AppConstants.paddingSmall,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                onTap: onTap,
                child: Container(
                  padding: EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // En-tête avec catégorie et actions
                      Row(
                        children: [
                          if (category != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: AppConstants.paddingSmall,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: category.color.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    category.icon,
                                    color: category.color,
                                    size: AppConstants.iconSizeSmall,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    category.displayName,
                                                                         style: TextStyle(
                                       color: category.color,
                                       fontSize: 12,
                                       fontWeight: FontWeight.w600,
                                       // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
                                     ),
                                  ),
                                ],
                              ),
                            ),
                          Spacer(),
                          if (showActions) ...[
                            Consumer<FavoritesProvider>(
                              builder: (context, favoritesProvider, child) {
                                final isFavorite = favoritesProvider.isFavorite(idea);
                                return IconButton(
                                  onPressed: () {
                                    favoritesProvider.toggleFavorite(idea);
                                    if (onFavorite != null) onFavorite!();
                                  },
                                  icon: Icon(
                                    isFavorite ? Icons.favorite : Icons.favorite_border,
                                    color: isFavorite ? Colors.red : Colors.grey,
                                    size: AppConstants.iconSizeMedium,
                                  ),
                                );
                              },
                            ),
                            if (onShare != null)
                              IconButton(
                                onPressed: onShare,
                                icon: Icon(
                                  Icons.share,
                                  color: Colors.grey,
                                  size: AppConstants.iconSizeMedium,
                                ),
                              ),
                          ],
                        ],
                      ),
                      SizedBox(height: AppConstants.paddingMedium),
                      
                      // Titre
                      Text(
                        idea.title,
                                               style: Theme.of(context).textTheme.titleLarge?.copyWith(
                         fontWeight: FontWeight.w600,
                         // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
                       ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: AppConstants.paddingSmall),
                      
                      // Description
                      Text(
                        idea.description,
                                               style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                         color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                         // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
                       ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: AppConstants.paddingMedium),
                      
                      // Tags de difficulté et budget
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppConstants.paddingSmall,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getDifficultyColor().withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                            ),
                            child: Text(
                              idea.difficulty,
                                                             style: TextStyle(
                                 color: _getDifficultyColor(),
                                 fontSize: 12,
                                 fontWeight: FontWeight.w600,
                                 // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
                               ),
                            ),
                          ),
                          SizedBox(width: AppConstants.paddingSmall),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppConstants.paddingSmall,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getBudgetColor().withOpacity(0.1),
                              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                            ),
                            child: Text(
                              idea.budget,
                                                             style: TextStyle(
                                 color: _getBudgetColor(),
                                 fontSize: 12,
                                 fontWeight: FontWeight.w600,
                                 // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
                               ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class IdeaList extends StatelessWidget {
  final List<Idea> ideas;
  final VoidCallback? onIdeaTap;
  final Function(Idea)? onFavorite;
  final Function(Idea)? onShare;
  final bool showActions;

  const IdeaList({
    Key? key,
    required this.ideas,
    this.onIdeaTap,
    this.onFavorite,
    this.onShare,
    this.showActions = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (ideas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lightbulb_outline,
              size: 64,
              color: Colors.grey.withOpacity(0.5),
            ),
            SizedBox(height: AppConstants.paddingMedium),
            Text(
              AppConstants.noIdeasMessage,
                             style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                 color: Colors.grey.withOpacity(0.7),
                 // fontFamily: 'Poppins', // Décommenter quand les polices sont ajoutées
               ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
      itemCount: ideas.length,
      itemBuilder: (context, index) {
        final idea = ideas[index];
        return IdeaCard(
          idea: idea,
          index: index,
          onTap: onIdeaTap,
          onFavorite: onFavorite != null ? () => onFavorite!(idea) : null,
          onShare: onShare != null ? () => onShare!(idea) : null,
          showActions: showActions,
        );
      },
    );
  }
} 