class Recipe {
  final String name;
  final String cuisine;
  final List<Map<String, String>> ingredients;  
  final List<String> instructions;
  final String cookingTime;
  final String difficulty;
  final Map<String, String> nutritionalInfo;

  Recipe({
    required this.name,
    required this.cuisine,
    required this.ingredients,
    required this.instructions,
    required this.cookingTime,
    required this.difficulty,
    required this.nutritionalInfo,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      name: json['name'] as String,
      cuisine: json['cuisine'] as String,
      ingredients: (json['ingredients'] as List).map((ingredient) {
        if (ingredient is Map) {
          return {
            'item': ingredient['item'] as String,
            'amount': ingredient['amount'] as String,
          };
        } else {
          return {
            'item': ingredient.toString(),
            'amount': '',
          };
        }
      }).toList(),
      instructions: (json['instructions'] as List).map((e) => e.toString()).toList(),
      cookingTime: json['cookingTime'] as String,
      difficulty: json['difficulty'] as String,
      nutritionalInfo: Map<String, String>.from(json['nutritionalInfo']),
    );
  }
}
