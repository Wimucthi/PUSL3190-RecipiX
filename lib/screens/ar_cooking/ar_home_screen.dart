import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/ar_recipe_service.dart';
import '../../widgets/ar_widgets/recipe_card.dart';
import 'ingredient_scanner_screen.dart';
import 'recipe_detail_screen.dart';

class ARHomeScreen extends StatefulWidget {
  static String routeName = "/ar_home";
  
  const ARHomeScreen({Key? key}) : super(key: key);

  @override
  State<ARHomeScreen> createState() => _ARHomeScreenState();
}

class _ARHomeScreenState extends State<ARHomeScreen> {
  final List<String> _categories = ['All', 'Italian', 'Indian', 'American', 'Breakfast'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2EC4B6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.kitchen, color: Colors.white, size: 28),
                  ),
                  const SizedBox(width: 15),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AR Kitchen',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'Cook with AR Guidance',
                        style: TextStyle(
                          fontSize: 14,
                          color: Color(0xFFFFE66D),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // AR Scanner Button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, IngredientScannerScreen.routeName);
                },
                icon: const Icon(Icons.camera_alt, size: 24),
                label: const Text(
                  'Scan Ingredients with AR',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 60),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 20),
            
            // Category Filters
            SizedBox(
              height: 50,
              child: Consumer<ARRecipeService>(
                builder: (context, recipeService, child) {
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = recipeService.selectedCategory == category;
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            recipeService.setCategory(category);
                          },
                          backgroundColor: const Color(0xFF1A1A2E),
                          selectedColor: const Color(0xFF2EC4B6),
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.white : const Color(0xFFFFE66D),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            
            const SizedBox(height: 10),
            
            // Recipe List
            Expanded(
              child: Consumer<ARRecipeService>(
                builder: (context, recipeService, child) {
                  final recipes = recipeService.filteredRecipes;
                  
                  if (recipes.isEmpty) {
                    return const Center(
                      child: Text(
                        'No recipes found',
                        style: TextStyle(color: Colors.white70, fontSize: 16),
                      ),
                    );
                  }
                  
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      final recipe = recipes[index];
                      return ARRecipeCard(
                        recipe: recipe,
                        onTap: () {
                          Navigator.pushNamed(
                            context,
                            RecipeDetailScreen.routeName,
                            arguments: recipe.id,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
