import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../utils/constants.dart';

class FeaturedIdeas extends StatelessWidget {
  const FeaturedIdeas({super.key});

  @override
  Widget build(BuildContext context) {
    final featuredIdeas = [
      {
        'title': 'Application de recettes rapides',
        'description': 'Une app qui suggère des recettes basées sur les ingrédients disponibles',
        'category': 'Technologie',
        'difficulty': 'Facile',
        'budget': 'Gratuit',
        'icon': Icons.restaurant,
        'color': Colors.orange,
      },
      {
        'title': 'Système de jardinage urbain',
        'description': 'Créer un jardin vertical avec des plantes comestibles',
        'category': 'Lifestyle',
        'difficulty': 'Moyen',
        'budget': 'Peu cher',
        'icon': Icons.eco,
        'color': Colors.green,
      },
      {
        'title': 'Plateforme d\'échange de compétences',
        'description': 'Connecter les gens pour échanger des connaissances',
        'category': 'Social',
        'difficulty': 'Difficile',
        'budget': 'Investissement',
        'icon': Icons.people,
        'color': Colors.blue,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Idées populaires',
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppConstants.textPrimary,
          ),
        ),
        SizedBox(height: AppConstants.paddingMedium),
        ...featuredIdeas.asMap().entries.map((entry) {
          final index = entry.key;
          final idea = entry.value;
          
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: AppConstants.animationDuration,
            child: SlideAnimation(
              verticalOffset: 50.0,
              child: FadeInAnimation(
                child: Container(
                  margin: EdgeInsets.only(bottom: AppConstants.paddingMedium),
                  padding: EdgeInsets.all(AppConstants.paddingMedium),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: idea['color'] as Color,
                          borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
                        ),
                        child: Icon(
                          idea['icon'] as IconData,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      SizedBox(width: AppConstants.paddingMedium),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              idea['title'] as String,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: AppConstants.textPrimary,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              idea['description'] as String,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppConstants.textSecondary,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Flexible(child: _buildChip(idea['category'] as String, Colors.grey)),
                                SizedBox(width: 8),
                                Flexible(child: _buildChip(idea['difficulty'] as String, _getDifficultyColor(idea['difficulty'] as String))),
                                SizedBox(width: 8),
                                Flexible(child: _buildChip(idea['budget'] as String, _getBudgetColor(idea['budget'] as String))),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          // TODO: Implémenter la fonctionnalité de favoris
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Idée ajoutée aux favoris'),
                              backgroundColor: AppConstants.primaryColor,
                            ),
                          );
                        },
                        icon: Icon(
                          Icons.favorite_border,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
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