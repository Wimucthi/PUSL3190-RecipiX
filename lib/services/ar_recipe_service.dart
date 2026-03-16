import 'package:flutter/material.dart';
import '../models/ar_models.dart';

class ARRecipeService extends ChangeNotifier {
  List<ARRecipe> _recipes = [];
  String _selectedCategory = 'All';
  
  ARRecipeService() {
    _loadSampleRecipes();
  }
  
  List<ARRecipe> get recipes => _recipes;
  String get selectedCategory => _selectedCategory;
  
  List<ARRecipe> get filteredRecipes {
    if (_selectedCategory == 'All') {
      return _recipes;
    }
    return _recipes.where((recipe) => recipe.category == _selectedCategory).toList();
  }
  
  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }
  
  ARRecipe? getRecipeById(String id) {
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }
  
  void _loadSampleRecipes() {
    _recipes = [
      // 1. Spaghetti Carbonara
      ARRecipe(
        id: '1',
        name: 'Spaghetti Carbonara',
        cuisine: 'Italian',
        imageUrl: 'https://images.unsplash.com/photo-1612874742237-6526221588e3?w=800',
        difficulty: 'Medium',
        prepTimeMinutes: 10,
        cookTimeMinutes: 20,
        servings: 4,
        rating: 4.8,
        category: 'Italian',
        ingredients: [
          ARIngredient(name: 'Spaghetti', amount: '400g', emoji: '🍝'),
          ARIngredient(name: 'Bacon/Pancetta', amount: '200g', emoji: '🥓'),
          ARIngredient(name: 'Eggs', amount: '4 large', emoji: '🥚'),
          ARIngredient(name: 'Parmesan Cheese', amount: '100g', emoji: '🧀'),
          ARIngredient(name: 'Black Pepper', amount: '2 tsp', emoji: '🌶️'),
          ARIngredient(name: 'Salt', amount: 'to taste', emoji: '🧂'),
        ],
        steps: [
          RecipeStep(
            stepNumber: 1,
            instruction: 'Boil water in a large pot and add salt. Cook spaghetti according to package directions.',
            tip: 'Save 1 cup of pasta water before draining!',
            timerSeconds: 600,
            overlay: AROverlay(
              type: AROverlayType.temperature,
              title: 'Water Temperature',
              description: '100°C - Rolling boil',
              icon: Icons.water_drop,
              color: const Color(0xFF2EC4B6),
            ),
          ),
          RecipeStep(
            stepNumber: 2,
            instruction: 'Cut bacon into small pieces and cook in a large pan until crispy.',
            timerSeconds: 300,
            overlay: AROverlay(
              type: AROverlayType.temperature,
              title: 'Pan Temperature',
              description: 'Medium-high heat',
              icon: Icons.local_fire_department,
              color: const Color(0xFFFF6B35),
            ),
          ),
          RecipeStep(
            stepNumber: 3,
            instruction: 'Beat eggs with grated Parmesan and black pepper in a bowl.',
            overlay: AROverlay(
              type: AROverlayType.technique,
              title: 'Mixing Technique',
              description: 'Whisk until fully combined',
              icon: Icons.self_improvement,
              color: const Color(0xFFFFE66D),
            ),
          ),
          RecipeStep(
            stepNumber: 4,
            instruction: 'Remove pan from heat. Add drained pasta and toss with bacon.',
            tip: 'Off the heat prevents eggs from scrambling!',
          ),
          RecipeStep(
            stepNumber: 5,
            instruction: 'Pour egg mixture over pasta and toss quickly. Add pasta water to reach desired creaminess.',
            overlay: AROverlay(
              type: AROverlayType.plating,
              title: 'Final Plating',
              description: 'Serve immediately with extra Parmesan',
              icon: Icons.restaurant,
              color: const Color(0xFF2EC4B6),
            ),
          ),
        ],
        nutrition: NutritionInfo(
          calories: 650,
          protein: 32.0,
          carbs: 68.0,
          fat: 24.0,
          fiber: 3.5,
        ),
      ),
      
      // 2. Chicken Tikka Masala
      ARRecipe(
        id: '2',
        name: 'Chicken Tikka Masala',
        cuisine: 'Indian',
        imageUrl: 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?w=800',
        difficulty: 'Hard',
        prepTimeMinutes: 30,
        cookTimeMinutes: 40,
        servings: 6,
        rating: 4.9,
        category: 'Indian',
        ingredients: [
          ARIngredient(name: 'Chicken Breast', amount: '800g', emoji: '🍗'),
          ARIngredient(name: 'Yogurt', amount: '200ml', emoji: '🥛'),
          ARIngredient(name: 'Tomato Puree', amount: '400g', emoji: '🍅'),
          ARIngredient(name: 'Heavy Cream', amount: '200ml', emoji: '🥛'),
          ARIngredient(name: 'Garam Masala', amount: '2 tbsp', emoji: '🌶️'),
          ARIngredient(name: 'Ginger-Garlic Paste', amount: '3 tbsp', emoji: '🧄'),
          ARIngredient(name: 'Onions', amount: '2 large', emoji: '🧅'),
          ARIngredient(name: 'Butter', amount: '50g', emoji: '🧈'),
        ],
        steps: [
          RecipeStep(
            stepNumber: 1,
            instruction: 'Marinate chicken pieces with yogurt, ginger-garlic paste, and spices for 30 minutes.',
            timerSeconds: 1800,
            tip: 'Longer marination (up to 24 hours) gives better flavor!',
          ),
          RecipeStep(
            stepNumber: 2,
            instruction: 'Grill or pan-fry marinated chicken until slightly charred.',
            timerSeconds: 480,
            overlay: AROverlay(
              type: AROverlayType.temperature,
              title: 'Grill Temperature',
              description: '200°C - High heat',
              icon: Icons.local_fire_department,
              color: const Color(0xFFFF6B35),
            ),
          ),
          RecipeStep(
            stepNumber: 3,
            instruction: 'Sauté onions in butter until golden. Add ginger-garlic paste and cook for 2 minutes.',
            timerSeconds: 420,
          ),
          RecipeStep(
            stepNumber: 4,
            instruction: 'Add tomato puree, garam masala, and spices. Simmer for 15 minutes. Add cream and cooked chicken.',
            timerSeconds: 900,
            overlay: AROverlay(
              type: AROverlayType.plating,
              title: 'Final Touch',
              description: 'Garnish with cilantro and cream swirl',
              icon: Icons.restaurant,
              color: const Color(0xFFFFE66D),
            ),
          ),
        ],
        nutrition: NutritionInfo(
          calories: 520,
          protein: 42.0,
          carbs: 18.0,
          fat: 32.0,
          fiber: 3.0,
        ),
      ),
      
      // 3. Avocado Toast Supreme
      ARRecipe(
        id: '3',
        name: 'Avocado Toast Supreme',
        cuisine: 'American',
        imageUrl: 'https://images.unsplash.com/photo-1541519227354-08fa5d50c44d?w=800',
        difficulty: 'Easy',
        prepTimeMinutes: 5,
        cookTimeMinutes: 5,
        servings: 2,
        rating: 4.6,
        category: 'Breakfast',
        ingredients: [
          ARIngredient(name: 'Sourdough Bread', amount: '4 slices', emoji: '🍞'),
          ARIngredient(name: 'Ripe Avocados', amount: '2 large', emoji: '🥑'),
          ARIngredient(name: 'Cherry Tomatoes', amount: '10 pieces', emoji: '🍅'),
          ARIngredient(name: 'Feta Cheese', amount: '50g', emoji: '🧀'),
          ARIngredient(name: 'Lemon', amount: '1/2', emoji: '🍋'),
          ARIngredient(name: 'Red Pepper Flakes', amount: '1 tsp', emoji: '🌶️'),
          ARIngredient(name: 'Olive Oil', amount: '2 tbsp', emoji: '🫒'),
        ],
        steps: [
          RecipeStep(
            stepNumber: 1,
            instruction: 'Toast sourdough slices until golden brown.',
            timerSeconds: 180,
            overlay: AROverlay(
              type: AROverlayType.temperature,
              title: 'Toast Level',
              description: 'Medium-high setting',
              icon: Icons.local_fire_department,
              color: const Color(0xFFFF6B35),
            ),
          ),
          RecipeStep(
            stepNumber: 2,
            instruction: 'Mash avocados with lemon juice, salt, and pepper.',
            overlay: AROverlay(
              type: AROverlayType.technique,
              title: 'Texture Check',
              description: 'Chunky texture works best',
              icon: Icons.touch_app,
              color: const Color(0xFF2EC4B6),
            ),
          ),
          RecipeStep(
            stepNumber: 3,
            instruction: 'Spread avocado mixture generously on toasted bread.',
          ),
          RecipeStep(
            stepNumber: 4,
            instruction: 'Top with halved cherry tomatoes, crumbled feta, olive oil, and red pepper flakes.',
            overlay: AROverlay(
              type: AROverlayType.plating,
              title: 'Plating Perfection',
              description: 'Arrange tomatoes in a pattern',
              icon: Icons.restaurant,
              color: const Color(0xFFFFE66D),
            ),
          ),
        ],
        nutrition: NutritionInfo(
          calories: 380,
          protein: 12.0,
          carbs: 36.0,
          fat: 22.0,
          fiber: 11.0,
        ),
      ),
    ];
    
    notifyListeners();
  }
}
