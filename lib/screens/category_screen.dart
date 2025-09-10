import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/idea.dart';
import '../services/idea_service.dart';
import '../utils/constants.dart';
import '../widgets/category_tile.dart';
import '../widgets/idea_card.dart';
import '../widgets/custom_button.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({Key? key}) : super(key: key);

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  Category? _selectedCategory;
  String? _selectedDifficulty;
  String? _selectedBudget;
  Idea? _generatedIdea;
  bool _isGenerating = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppConstants.categoriesTitle),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Filtres
            Container(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Filtres',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingMedium),
                  
                  // Filtre de difficulté
                  Text(
                    'Difficulté',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingSmall),
                  Wrap(
                    spacing: AppConstants.paddingSmall,
                    children: AppConstants.difficulties.map((difficulty) {
                      final isSelected = _selectedDifficulty == difficulty;
                      return FilterChip(
                        label: Text(difficulty),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedDifficulty = selected ? difficulty : null;
                          });
                        },
                        backgroundColor: Colors.grey.withOpacity(0.1),
                        selectedColor: AppConstants.primaryColor.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: isSelected ? AppConstants.primaryColor : null,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                  
                  SizedBox(height: AppConstants.paddingMedium),
                  
                  // Filtre de budget
                  Text(
                    'Budget',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: AppConstants.paddingSmall),
                  Wrap(
                    spacing: AppConstants.paddingSmall,
                    children: AppConstants.budgets.map((budget) {
                      final isSelected = _selectedBudget == budget;
                      return FilterChip(
                        label: Text(budget),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedBudget = selected ? budget : null;
                          });
                        },
                        backgroundColor: Colors.grey.withOpacity(0.1),
                        selectedColor: AppConstants.primaryColor.withOpacity(0.2),
                        labelStyle: TextStyle(
                          color: isSelected ? AppConstants.primaryColor : null,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Grille des catégories
            Container(
              padding: EdgeInsets.all(AppConstants.paddingMedium),
              child: GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: AppConstants.paddingMedium,
                  mainAxisSpacing: AppConstants.paddingMedium,
                  childAspectRatio: 1.0,
                ),
                itemCount: Category.categories.length,
                itemBuilder: (context, index) {
                  final category = Category.categories[index];
                  final isSelected = _selectedCategory?.name == category.name;
                  
                  return CategoryTile(
                    category: category,
                    index: index,
                    isSelected: isSelected,
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                      _generateIdeaWithFilters();
                    },
                  );
                },
              ),
            ),

            // Bouton de génération avec filtres
            if (_selectedCategory != null || _selectedDifficulty != null || _selectedBudget != null)
              Container(
                padding: EdgeInsets.all(AppConstants.paddingLarge),
                child: GradientButton(
                  text: _isGenerating ? 'Génération...' : 'Générer avec filtres',
                  onPressed: _isGenerating ? () {} : _generateIdeaWithFilters,
                  icon: Icons.tune,
                  width: double.infinity,
                  height: 56,
                  isLoading: _isGenerating,
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _generateIdeaWithFilters() async {
    setState(() {
      _isGenerating = true;
    });

    // Simuler un délai pour l'animation
    await Future.delayed(Duration(milliseconds: 800));

    setState(() {
      _generatedIdea = IdeaService.generateIdeaWithFilters(
        category: _selectedCategory?.name,
        difficulty: _selectedDifficulty,
        budget: _selectedBudget,
      );
      _isGenerating = false;
    });

    // Afficher l'idée générée dans une modal
    if (_generatedIdea != null) {
      _showGeneratedIdeaModal();
    }
  }

  void _showGeneratedIdeaModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppConstants.radiusLarge)),
        ),
        child: Column(
          children: [
            // Poignée
            Container(
              margin: EdgeInsets.only(top: AppConstants.paddingMedium),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Titre
            Padding(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              child: Text(
                'Idée générée',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            
            // Idée
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: AppConstants.paddingLarge),
                child: IdeaCard(
                  idea: _generatedIdea!,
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
                ),
              ),
            ),
            
            // Boutons d'action
            Padding(
              padding: EdgeInsets.all(AppConstants.paddingLarge),
              child: Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Nouvelle idée',
                      onPressed: _generateIdeaWithFilters,
                      icon: Icons.refresh,
                      backgroundColor: Colors.grey.withOpacity(0.1),
                      textColor: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: GradientButton(
                      text: 'Fermer',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}