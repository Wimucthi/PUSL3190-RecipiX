import 'package:flutter/material.dart';

// AR Overlay Types
enum AROverlayType {
  temperature,
  timer,
  measurement,
  technique,
  plating,
}

// Detected Ingredient Model
class DetectedIngredient {
  final String name;
  final double confidence;
  final String emoji;
  
  DetectedIngredient({
    required this.name,
    required this.confidence,
    required this.emoji,
  });
}

// Ingredient Model for AR Recipe
class ARIngredient {
  final String name;
  final String amount;
  final String emoji;
  bool isChecked;
  
  ARIngredient({
    required this.name,
    required this.amount,
    required this.emoji,
    this.isChecked = false,
  });
}

// Nutrition Info Model
class NutritionInfo {
  final int calories;
  final double protein;
  final double carbs;
  final double fat;
  final double fiber;
  
  NutritionInfo({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
  });
  
  double get totalMacros => protein + carbs + fat;
}

// AR Overlay Model
class AROverlay {
  final AROverlayType type;
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  
  AROverlay({
    required this.type,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
  });
}

// Recipe Step Model
class RecipeStep {
  final int stepNumber;
  final String instruction;
  final String? tip;
  final int? timerSeconds;
  final AROverlay? overlay;
  
  RecipeStep({
    required this.stepNumber,
    required this.instruction,
    this.tip,
    this.timerSeconds,
    this.overlay,
  });
}

// AR Recipe Model
class ARRecipe {
  final String id;
  final String name;
  final String cuisine;
  final String imageUrl;
  final String difficulty;
  final int prepTimeMinutes;
  final int cookTimeMinutes;
  final int servings;
  final double rating;
  final List<ARIngredient> ingredients;
  final List<RecipeStep> steps;
  final NutritionInfo nutrition;
  final String category;
  
  ARRecipe({
    required this.id,
    required this.name,
    required this.cuisine,
    required this.imageUrl,
    required this.difficulty,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.rating,
    required this.ingredients,
    required this.steps,
    required this.nutrition,
    required this.category,
  });
  
  int get totalTime => prepTimeMinutes + cookTimeMinutes;
}
