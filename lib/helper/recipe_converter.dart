import 'package:flutter/material.dart';
import '../models/recipe_model.dart';
import '../models/ar_models.dart';

class RecipeConverter {
  /// Converts a Gemini-generated Recipe to ARRecipe for AR cooking
  static ARRecipe convertToARRecipe(Recipe recipe) {
    // Convert ingredients
    List<ARIngredient> arIngredients = recipe.ingredients.map((ingredient) {
      return ARIngredient(
        name: ingredient['item'] ?? '',
        amount: ingredient['amount'] ?? '',
        emoji: _getEmojiForIngredient(ingredient['item'] ?? ''),
      );
    }).toList();
    
    // Convert instructions to recipe steps
    List<RecipeStep> steps = recipe.instructions.asMap().entries.map((entry) {
      int index = entry.key;
      String instruction = entry.value;
      
      return RecipeStep(
        stepNumber: index + 1,
        instruction: instruction,
        tip: _generateTip(instruction),
        timerSeconds: _estimateTimerSeconds(instruction),
        overlay: _generateOverlay(instruction, index),
      );
    }).toList();
    
    // Parse cooking time to get total minutes
    int totalMinutes = _parseCookingTime(recipe.cookingTime);
    int prepMinutes = (totalMinutes * 0.3).round(); // Estimate 30% for prep
    int cookMinutes = totalMinutes - prepMinutes;
    
    // Create nutrition info
    NutritionInfo nutrition = _parseNutrition(recipe.nutritionalInfo);
    
    return ARRecipe(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: recipe.name,
      cuisine: recipe.cuisine,
      imageUrl: _getDefaultImageForCuisine(recipe.cuisine),
      difficulty: recipe.difficulty,
      prepTimeMinutes: prepMinutes,
      cookTimeMinutes: cookMinutes,
      servings: 4, // Default servings
      rating: 4.5, // Default rating
      category: recipe.cuisine,
      ingredients: arIngredients,
      steps: steps,
      nutrition: nutrition,
    );
  }
  
  /// Get emoji for ingredient based on common food items
  static String _getEmojiForIngredient(String ingredient) {
    final ingredientLower = ingredient.toLowerCase();
    
    if (ingredientLower.contains('chicken')) return '🍗';
    if (ingredientLower.contains('beef') || ingredientLower.contains('meat')) return '🥩';
    if (ingredientLower.contains('pork') || ingredientLower.contains('bacon')) return '🥓';
    if (ingredientLower.contains('fish')) return '🐟';
    if (ingredientLower.contains('shrimp') || ingredientLower.contains('prawn')) return '🦐';
    if (ingredientLower.contains('egg')) return '🥚';
    if (ingredientLower.contains('rice')) return '🍚';
    if (ingredientLower.contains('pasta') || ingredientLower.contains('spaghetti') || ingredientLower.contains('noodle')) return '🍝';
    if (ingredientLower.contains('bread')) return '🍞';
    if (ingredientLower.contains('cheese')) return '🧀';
    if (ingredientLower.contains('milk')) return '🥛';
    if (ingredientLower.contains('butter')) return '🧈';
    if (ingredientLower.contains('tomato')) return '🍅';
    if (ingredientLower.contains('onion')) return '🧅';
    if (ingredientLower.contains('garlic')) return '🧄';
    if (ingredientLower.contains('potato')) return '🥔';
    if (ingredientLower.contains('carrot')) return '🥕';
    if (ingredientLower.contains('pepper') || ingredientLower.contains('chili')) return '🌶️';
    if (ingredientLower.contains('mushroom')) return '🍄';
    if (ingredientLower.contains('broccoli')) return '🥦';
    if (ingredientLower.contains('cucumber')) return '🥒';
    if (ingredientLower.contains('avocado')) return '🥑';
    if (ingredientLower.contains('lemon')) return '🍋';
    if (ingredientLower.contains('apple')) return '🍎';
    if (ingredientLower.contains('oil')) return '🫒';
    if (ingredientLower.contains('salt')) return '🧂';
    if (ingredientLower.contains('sugar')) return '🍬';
    if (ingredientLower.contains('water')) return '💧';
    
    return '🥘'; // Default cooking emoji
  }
  
  /// Generate a helpful tip based on the instruction
  static String? _generateTip(String instruction) {
    final instructionLower = instruction.toLowerCase();
    
    if (instructionLower.contains('boil') || instructionLower.contains('water')) {
      return 'Save some cooking water - it helps adjust consistency!';
    }
    if (instructionLower.contains('chop') || instructionLower.contains('cut')) {
      return 'Keep your fingers curled when chopping for safety.';
    }
    if (instructionLower.contains('fry') || instructionLower.contains('sauté')) {
      return 'Heat the pan before adding ingredients.';
    }
    if (instructionLower.contains('bake') || instructionLower.contains('oven')) {
      return 'Preheat your oven for best results.';
    }
    if (instructionLower.contains('season') || instructionLower.contains('salt')) {
      return 'Taste as you go and adjust seasoning gradually.';
    }
    if (instructionLower.contains('mix') || instructionLower.contains('combine')) {
      return 'Mix gently to preserve texture.';
    }
    
    return null;
  }
  
  /// Estimate timer seconds based on instruction keywords
  static int? _estimateTimerSeconds(String instruction) {
    final instructionLower = instruction.toLowerCase();
    
    // Extract time if mentioned explicitly
    final timePatterns = [
      RegExp(r'(\d+)\s*minutes?', caseSensitive: false),
      RegExp(r'(\d+)\s*mins?', caseSensitive: false),
      RegExp(r'(\d+)\s*seconds?', caseSensitive: false),
      RegExp(r'(\d+)\s*secs?', caseSensitive: false),
    ];
    
    for (var pattern in timePatterns) {
      final match = pattern.firstMatch(instructionLower);
      if (match != null) {
        int time = int.parse(match.group(1)!);
        if (instructionLower.contains('minute') || instructionLower.contains('min')) {
          return time * 60;
        }
        return time;
      }
    }
    
    // Estimate based on cooking action
    if (instructionLower.contains('boil')) return 600; // 10 minutes
    if (instructionLower.contains('simmer')) return 900; // 15 minutes
    if (instructionLower.contains('fry') || instructionLower.contains('sauté')) return 300; // 5 minutes
    if (instructionLower.contains('bake')) return 1200; // 20 minutes
    if (instructionLower.contains('rest') || instructionLower.contains('cool')) return 180; // 3 minutes
    
    return null;
  }
  
  /// Generate AR overlay based on instruction content
  static AROverlay? _generateOverlay(String instruction, int stepIndex) {
    final instructionLower = instruction.toLowerCase();
    
    // Temperature/Heat related overlays
    if (instructionLower.contains('heat') || instructionLower.contains('temperature')) {
      return AROverlay(
        type: AROverlayType.temperature,
        title: 'Heat Control',
        description: _getHeatDescription(instructionLower),
        icon: Icons.local_fire_department,
        color: const Color(0xFFFF6B35),
      );
    }
    
    if (instructionLower.contains('boil')) {
      return AROverlay(
        type: AROverlayType.temperature,
        title: 'Boiling',
        description: 'High heat - Wait for rolling boil',
        icon: Icons.bubble_chart,
        color: const Color(0xFFFF6B35),
      );
    }
    
    if (instructionLower.contains('fry') || instructionLower.contains('sauté')) {
      return AROverlay(
        type: AROverlayType.temperature,
        title: 'Frying',
        description: 'Medium-high heat - Watch for sizzle',
        icon: Icons.whatshot,
        color: const Color(0xFFFF6B35),
      );
    }
    
    // Mixing/Stirring techniques
    if (instructionLower.contains('mix') || instructionLower.contains('combine')) {
      return AROverlay(
        type: AROverlayType.technique,
        title: 'Mixing',
        description: 'Combine ingredients thoroughly',
        icon: Icons.blur_circular,
        color: const Color(0xFFFFE66D),
      );
    }
    
    if (instructionLower.contains('stir')) {
      return AROverlay(
        type: AROverlayType.technique,
        title: 'Stirring',
        description: 'Stir gently in circular motion',
        icon: Icons.loop,
        color: const Color(0xFFFFE66D),
      );
    }
    
    if (instructionLower.contains('whisk') || instructionLower.contains('beat')) {
      return AROverlay(
        type: AROverlayType.technique,
        title: 'Whisking',
        description: 'Whisk vigorously for smooth texture',
        icon: Icons.gesture,
        color: const Color(0xFFFFE66D),
      );
    }
    
    // Cutting techniques
    if (instructionLower.contains('chop') || instructionLower.contains('dice')) {
      return AROverlay(
        type: AROverlayType.technique,
        title: 'Chopping',
        description: 'Cut into uniform pieces',
        icon: Icons.content_cut,
        color: const Color(0xFF2EC4B6),
      );
    }
    
    if (instructionLower.contains('slice')) {
      return AROverlay(
        type: AROverlayType.technique,
        title: 'Slicing',
        description: 'Cut into thin, even slices',
        icon: Icons.content_cut,
        color: const Color(0xFF2EC4B6),
      );
    }
    
    // Measurement related
    if (instructionLower.contains('measure') || instructionLower.contains('cup') || 
        instructionLower.contains('tablespoon') || instructionLower.contains('teaspoon')) {
      return AROverlay(
        type: AROverlayType.measurement,
        title: 'Precise Measurement',
        description: 'Use measuring tools for accuracy',
        icon: Icons.straighten,
        color: const Color(0xFF2EC4B6),
      );
    }
    
    // Seasoning
    if (instructionLower.contains('season') || instructionLower.contains('salt') || 
        instructionLower.contains('pepper')) {
      return AROverlay(
        type: AROverlayType.technique,
        title: 'Seasoning',
        description: 'Season to taste gradually',
        icon: Icons.grain,
        color: const Color(0xFFFFE66D),
      );
    }
    
    // Plating
    if (instructionLower.contains('serve') || instructionLower.contains('plate') || 
        instructionLower.contains('garnish')) {
      return AROverlay(
        type: AROverlayType.plating,
        title: 'Plating',
        description: 'Arrange beautifully on plate',
        icon: Icons.restaurant_menu,
        color: const Color(0xFF2EC4B6),
      );
    }
    
    // Add timer overlay for time-critical steps
    if (instructionLower.contains('minute') || instructionLower.contains('second')) {
      return AROverlay(
        type: AROverlayType.timer,
        title: 'Timed Step',
        description: 'Follow timing carefully',
        icon: Icons.timer,
        color: const Color(0xFFFF6B35),
      );
    }
    
    return null;
  }
  
  /// Get heat description based on instruction
  static String _getHeatDescription(String instruction) {
    if (instruction.contains('high')) return 'High heat - Maximum temperature';
    if (instruction.contains('medium-high')) return 'Medium-high heat - 70-80%';
    if (instruction.contains('medium-low')) return 'Medium-low heat - 30-40%';
    if (instruction.contains('low')) return 'Low heat - Gentle simmer';
    if (instruction.contains('medium')) return 'Medium heat - 50% power';
    return 'Adjust heat as needed';
  }
  
  /// Parse cooking time string to minutes
  static int _parseCookingTime(String cookingTime) {
    final timePattern = RegExp(r'(\d+)\s*(hour|hr|minute|min)', caseSensitive: false);
    final matches = timePattern.allMatches(cookingTime);
    
    int totalMinutes = 0;
    for (var match in matches) {
      int value = int.parse(match.group(1)!);
      String unit = match.group(2)!.toLowerCase();
      
      if (unit.startsWith('hour') || unit.startsWith('hr')) {
        totalMinutes += value * 60;
      } else {
        totalMinutes += value;
      }
    }
    
    return totalMinutes > 0 ? totalMinutes : 30; // Default 30 minutes
  }
  
  /// Parse nutritional information
  static NutritionInfo _parseNutrition(Map<String, String> nutritionalInfo) {
    int calories = _parseNutrientValue(nutritionalInfo['calories'] ?? '0');
    double protein = _parseNutrientValue(nutritionalInfo['protein'] ?? '0').toDouble();
    double carbs = _parseNutrientValue(nutritionalInfo['carbohydrates'] ?? '0').toDouble();
    double fat = _parseNutrientValue(nutritionalInfo['fat'] ?? '0').toDouble();
    double fiber = _parseNutrientValue(nutritionalInfo['fiber'] ?? '0').toDouble();
    
    return NutritionInfo(
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      fiber: fiber,
    );
  }
  
  /// Parse nutrient value from string (removes units like 'g', 'kcal', etc.)
  static int _parseNutrientValue(String value) {
    final numberPattern = RegExp(r'(\d+\.?\d*)');
    final match = numberPattern.firstMatch(value);
    if (match != null) {
      return double.parse(match.group(1)!).round();
    }
    return 0;
  }
  
  /// Get default image URL for cuisine type
  static String _getDefaultImageForCuisine(String cuisine) {
    final cuisineLower = cuisine.toLowerCase();
    
    if (cuisineLower.contains('italian')) {
      return 'https://images.unsplash.com/photo-1551183053-bf91a1d81141?w=800';
    }
    if (cuisineLower.contains('asian') || cuisineLower.contains('chinese') || cuisineLower.contains('japanese')) {
      return 'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=800';
    }
    if (cuisineLower.contains('indian')) {
      return 'https://images.unsplash.com/photo-1585937421612-70a008356fbe?w=800';
    }
    if (cuisineLower.contains('mexican')) {
      return 'https://images.unsplash.com/photo-1565299507177-b0ac66763828?w=800';
    }
    if (cuisineLower.contains('american')) {
      return 'https://images.unsplash.com/photo-1568901346375-23c9450c58cd?w=800';
    }
    
    // Default food image
    return 'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=800';
  }
}
