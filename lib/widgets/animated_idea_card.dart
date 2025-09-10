import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import '../models/idea.dart';
import '../models/category.dart';
import '../utils/constants.dart';

class AnimatedIdeaCard extends StatefulWidget {
  final Idea idea;
  final VoidCallback? onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onShare;
  final int index;
  final bool showActions;

  const AnimatedIdeaCard({
    Key? key,
    required this.idea,
    this.onTap,
    this.onFavorite,
    this.onShare,
    this.index = 0,
    this.showActions = true,
  }) : super(key: key);

  @override
  State<AnimatedIdeaCard> createState() => _AnimatedIdeaCardState();
}

class _AnimatedIdeaCardState extends State<AnimatedIdeaCard>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _favoriteController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _favoriteAnimation;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.idea.isFavorite;
    
    _scaleController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );
    
    _favoriteController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.easeInOut,
    ));
    
    _favoriteAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _favoriteController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _favoriteController.dispose();
    super.dispose();
  }

  Color _getDifficultyColor() {
    switch (widget.idea.difficulty) {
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
    switch (widget.idea.budget) {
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

  void _onFavoritePressed() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    
    _favoriteController.forward().then((_) {
      _favoriteController.reverse();
    });
    
    widget.onFavorite?.call();
  }

  @override
  Widget build(BuildContext context) {
    final category = Category.findByName(widget.idea.category);
    
    return AnimationConfiguration.staggeredList(
      position: widget.index,
      duration: AppConstants.animationDuration,
      child: SlideAnimation(
        verticalOffset: 50.0,
        child: FadeInAnimation(
          child: GestureDetector(
            onTapDown: (_) => _scaleController.forward(),
            onTapUp: (_) => _scaleController.reverse(),
            onTapCancel: () => _scaleController.reverse(),
            onTap: widget.onTap,
            child: AnimatedBuilder(
              animation: _scaleAnimation,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Container(
                    margin: EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingMedium,
                      vertical: AppConstants.paddingSmall,
                    ),
                    child: Material(
                      color: Colors.transparent,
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
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Spacer(),
                                if (widget.showActions) ...[
                                  if (widget.onFavorite != null)
                                    AnimatedBuilder(
                                      animation: _favoriteAnimation,
                                      builder: (context, child) {
                                        return Transform.scale(
                                          scale: _favoriteAnimation.value,
                                          child: IconButton(
                                            onPressed: _onFavoritePressed,
                                            icon: Icon(
                                              _isFavorite ? Icons.favorite : Icons.favorite_border,
                                              color: _isFavorite ? Colors.red : Colors.grey,
                                              size: AppConstants.iconSizeMedium,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  if (widget.onShare != null)
                                    IconButton(
                                      onPressed: widget.onShare,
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
                            
                            // Titre avec animation de typewriter
                            _buildAnimatedTitle(),
                            SizedBox(height: AppConstants.paddingSmall),
                            
                            // Description
                            Text(
                              widget.idea.description,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.8),
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: AppConstants.paddingMedium),
                            
                            // Tags de difficulté et budget avec animations
                            _buildAnimatedTags(),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedTitle() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + widget.index * 100),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: Text(
              widget.idea.title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedTags() {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 1000 + widget.index * 150),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - value)),
            child: Row(
              children: [
                _buildAnimatedTag(
                  widget.idea.difficulty,
                  _getDifficultyColor(),
                  delay: 0,
                ),
                SizedBox(width: AppConstants.paddingSmall),
                _buildAnimatedTag(
                  widget.idea.budget,
                  _getBudgetColor(),
                  delay: 100,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedTag(String text, Color color, {int delay = 0}) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 600 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: AppConstants.paddingSmall,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusSmall),
            ),
            child: Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      },
    );
  }
} 