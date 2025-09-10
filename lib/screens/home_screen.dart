import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:provider/provider.dart';
import '../models/idea.dart';
import '../models/category.dart';
import '../services/idea_service.dart';
import '../services/notification_service.dart';
import '../utils/constants.dart';
import '../providers/theme_provider.dart';
import '../widgets/custom_button.dart';
import '../widgets/category_tile.dart';
import '../widgets/idea_card.dart' as original;
import '../widgets/animated_logo.dart';
import '../widgets/animated_lamp_icon.dart';
import '../widgets/simple_lamp_icon.dart';
import '../widgets/app_logo.dart';
import '../widgets/search_bar_widget.dart';
import '../widgets/featured_ideas.dart';
import '../widgets/dynamic_cards.dart';
import 'category_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  Idea? _currentIdea;
  bool _isGenerating = false;
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppConstants.animationDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    // Programmer les notifications si activées
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
      if (themeProvider.notificationsEnabled) {
        _notificationService.scheduleDailyReminder();
        _notificationService.scheduleRandomReminders();
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _generateRandomIdea() async {
    setState(() {
      _isGenerating = true;
    });

    _animationController.forward();

    // Simuler un délai pour l'animation
    await Future.delayed(Duration(milliseconds: 800));

    setState(() {
      _currentIdea = IdeaService.generateRandomIdea();
      _isGenerating = false;
    });

    _animationController.reverse();
  }

  void _generateIdeaByCategory(Category category) async {
    setState(() {
      _isGenerating = true;
    });

    _animationController.forward();

    await Future.delayed(Duration(milliseconds: 800));

    setState(() {
      _currentIdea = IdeaService.generateIdeaByCategory(category.name);
      _isGenerating = false;
    });

    _animationController.reverse();
  }

  void _navigateToCategories() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => CategoryScreen()),
    );
  }

  void _navigateToFavorites() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FavoritesScreen()),
    );
  }

  void _navigateToSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );
  }

  void _showSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SearchScreen()),
    );
  }

  void _showNotifications() {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    if (themeProvider.notificationsEnabled) {
      _notificationService.showMotivationalNotification();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notification envoyée !'),
          backgroundColor: AppConstants.primaryColor,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Notifications désactivées'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Widget _buildQuickStats() {
    return Row(
      children: [
        Expanded(
          child: StatsCard(
            title: 'Idées générées',
            value: '47',
            icon: Icons.lightbulb,
            color: AppConstants.primaryColor,
            subtitle: '+12 cette semaine',
          ),
        ),
        SizedBox(width: AppConstants.paddingSmall),
        Expanded(
          child: StatsCard(
            title: 'Favoris',
            value: '12',
            icon: Icons.favorite,
            color: Colors.red,
            subtitle: '3 nouveaux',
          ),
        ),
        SizedBox(width: AppConstants.paddingSmall),
        Expanded(
          child: StatsCard(
            title: 'Catégories',
            value: '8',
            icon: Icons.category,
            color: AppConstants.secondaryColor,
            subtitle: 'Toutes explorées',
          ),
        ),
      ],
    );
  }

  Widget _buildDynamicCards() {
    return Column(
      children: [
        DynamicCard(
          title: 'Mode Créatif',
          subtitle: 'Générez des idées aléatoires',
          icon: Icons.auto_awesome,
          color: AppConstants.primaryColor,
          onTap: _generateRandomIdea,
          child: Icon(
            Icons.arrow_forward_ios,
            color: AppConstants.primaryColor,
            size: 16,
          ),
        ),
        DynamicCard(
          title: 'Notifications',
          subtitle: 'Rappels quotidiens activés',
          icon: Icons.notifications,
          color: Colors.orange,
          onTap: _showNotifications,
          child: Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return Switch(
                value: themeProvider.notificationsEnabled,
                onChanged: (value) {
                  themeProvider.toggleNotifications();
                  if (value) {
                    _notificationService.scheduleDailyReminder();
                    _notificationService.scheduleRandomReminders();
                  } else {
                    _notificationService.cancelAllNotifications();
                  }
                },
                activeColor: Colors.orange,
              );
            },
          ),
        ),
        DynamicCard(
          title: 'Mode Sombre',
          subtitle: 'Protégez vos yeux',
          icon: Icons.dark_mode,
          color: Colors.indigo,
          onTap: () {
            final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
            final currentMode = themeProvider.themeMode;
            if (currentMode == ThemeMode.light) {
              themeProvider.setThemeMode(ThemeMode.dark);
            } else if (currentMode == ThemeMode.dark) {
              themeProvider.setThemeMode(ThemeMode.system);
            } else {
              themeProvider.setThemeMode(ThemeMode.light);
            }
          },
          child: Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              IconData icon;
              switch (themeProvider.themeMode) {
                case ThemeMode.light:
                  icon = Icons.light_mode;
                  break;
                case ThemeMode.dark:
                  icon = Icons.dark_mode;
                  break;
                case ThemeMode.system:
                  icon = Icons.brightness_auto;
                  break;
              }
              return Icon(
                icon,
                color: Colors.indigo,
                size: 20,
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // En-tête avec statistiques rapides
            Container(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      AnimatedAppLogo(size: 60),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              AppConstants.appName,
                              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                color: AppConstants.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              AppConstants.appTagline,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _navigateToFavorites,
                        icon: Icon(Icons.favorite, color: AppConstants.primaryColor),
                      ),
                      IconButton(
                        onPressed: _navigateToSettings,
                        icon: Icon(Icons.settings, color: AppConstants.primaryColor),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  SearchBarWidget(onTap: _showSearch),
                  SizedBox(height: AppConstants.paddingMedium),
                  _buildQuickStats(),
                ],
              ),
            ),

            // Contenu principal
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
                child: Column(
                  children: [
                    // Bouton de génération principal
                    AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: GradientButton(
                            text: _isGenerating ? 'Génération...' : AppConstants.generateButtonText,
                            onPressed: _isGenerating ? () {} : _generateRandomIdea,
                            icon: Icons.lightbulb,
                            width: double.infinity,
                            height: 64,
                            isLoading: _isGenerating,
                          ),
                        );
                      },
                    ),

                    SizedBox(height: AppConstants.paddingLarge),

                    // Icône de lampe animé
                    Center(
                      child: Column(
                        children: [
                          SimpleLampIcon(
                            size: 120,
                            color: AppConstants.primaryColor,
                          ),
                          SizedBox(height: 16),
                          Text(
                            '💡 Générez des idées brillantes',
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: AppConstants.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: AppConstants.paddingLarge),

                    // Idée générée
                    if (_currentIdea != null)
                      AnimationConfiguration.staggeredList(
                        position: 0,
                        duration: AppConstants.animationDuration,
                        child: SlideAnimation(
                          verticalOffset: 50.0,
                          child: FadeInAnimation(
                            child: original.IdeaCard(
                              idea: _currentIdea!,
                              onFavorite: () {
                                // Le provider gère automatiquement l'ajout/suppression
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
                            ),
                          ),
                        ),
                      ),

                    SizedBox(height: AppConstants.paddingXLarge),

                    // Cartes dynamiques
                    Text(
                      'Fonctionnalités',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: AppConstants.paddingMedium),
                    _buildDynamicCards(),

                    SizedBox(height: AppConstants.paddingXLarge),

                    // Idées populaires
                    FeaturedIdeas(),

                    SizedBox(height: AppConstants.paddingXLarge),

                    // Section des catégories
                    Row(
                      children: [
                        Text(
                          AppConstants.categoriesTitle,
                          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Spacer(),
                        TextButton(
                          onPressed: _navigateToCategories,
                          child: Text(
                            'Voir tout',
                            style: TextStyle(
                              color: AppConstants.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: AppConstants.paddingMedium),

                    // Grille des catégories avec nouvelles cartes
                    GridView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.4,
                      ),
                      itemCount: Category.categories.take(6).length,
                      itemBuilder: (context, index) {
                        final category = Category.categories[index];
                        return CategoryCard(
                          category: category,
                          onTap: () => _generateIdeaByCategory(category),
                        );
                      },
                    ),

                    SizedBox(height: AppConstants.paddingLarge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
} 