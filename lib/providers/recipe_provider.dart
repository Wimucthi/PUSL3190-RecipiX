import 'package:flutter/material.dart';
import '../models/recipe_model.dart';

class RecipeProvider extends ChangeNotifier {
  Recipe? _lastGeneratedRecipe;
  
  Recipe? get lastGeneratedRecipe => _lastGeneratedRecipe;
  
  bool get hasRecipe => _lastGeneratedRecipe != null;
  
  void setLastGeneratedRecipe(Recipe recipe) {
    _lastGeneratedRecipe = recipe;
    notifyListeners();
  }
  
  void clearLastRecipe() {
    _lastGeneratedRecipe = null;
    notifyListeners();
  }
}
