import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/recipe_model.dart';
import '../../providers/recipe_provider.dart';
import '../../services/ar_service.dart';
import '../../helper/recipe_converter.dart';
import '../../screens/ar_cooking/ar_cooking_screen.dart';

class RecipanlScreen extends StatefulWidget {
  static String routeName = "/recipanl";

  const RecipanlScreen({Key? key}) : super(key: key);

  @override
  State<RecipanlScreen> createState() => _RecipanlScreenState();
}

class _RecipanlScreenState extends State<RecipanlScreen> {

  @override
  Widget build(BuildContext context) {
    // Safely get the recipe from arguments with null check
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args == null || args is! Recipe) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Recipe Details'),
        ),
        body: const Center(
          child: Text('No recipe data available'),
        ),
      );
    }

    final recipe = args as Recipe;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              recipe.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Chip(
                  label: Text(recipe.cuisine),
                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(recipe.cookingTime),
                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(recipe.difficulty),
                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Ingredients:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recipe.ingredients.length,
              itemBuilder: (context, index) {
                final ingredient = recipe.ingredients[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(ingredient['item'] ?? ''),
                    subtitle: Text(ingredient['amount'] ?? ''),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            Text(
              'Instructions:',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: recipe.instructions.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            backgroundColor: Theme.of(context).primaryColor,
                            child: Text(
                              '${index + 1}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              recipe.instructions[index],
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            
            // AR Cooking Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _startARCooking(recipe),
                icon: const Icon(Icons.view_in_ar),
                label: const Text('Start AR Cooking'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: const Color(0xFF2EC4B6),
                  foregroundColor: Colors.white,
                  elevation: 5,
                ),
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Nutritional Information Button
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/nutrifacts',
                    arguments: recipe,
                  );
                },
                icon: const Icon(Icons.restaurant),
                label: const Text('View Nutritional Information'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  foregroundColor: Theme.of(context).primaryColor,
                  side: BorderSide(color: Theme.of(context).primaryColor),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Future<void> _startARCooking(Recipe recipe) async {
    try {
      // Save this recipe as the last generated recipe
      context.read<RecipeProvider>().setLastGeneratedRecipe(recipe);
      
      // Convert Recipe to ARRecipe
      final arRecipe = RecipeConverter.convertToARRecipe(recipe);
      
      // Start AR mode with the converted recipe
      final arService = context.read<ARService>();
      await arService.startARMode(arRecipe);
      
      // Navigate to AR Cooking Screen
      if (mounted) {
        Navigator.pushNamed(context, ARCookingScreen.routeName);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error starting AR mode: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
