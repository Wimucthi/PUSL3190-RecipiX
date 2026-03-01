import 'package:flutter/material.dart';

class FavoriteRecipesScreen extends StatelessWidget {
  static String routeName = "/favorite_recipes";

  const FavoriteRecipesScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Dummy data for favorite recipes
    final List<Map<String, dynamic>> favoriteRecipes = [
      {
        'name': 'Spaghetti Carbonara',
        'cuisine': 'Italian',
        'time': '30 mins',
        'difficulty': 'Medium',
      },
      {
        'name': 'Chicken Tikka Masala',
        'cuisine': 'Indian',
        'time': '45 mins',
        'difficulty': 'Medium',
      },
      {
        'name': 'Sushi Rolls',
        'cuisine': 'Japanese',
        'time': '60 mins',
        'difficulty': 'Hard',
      },
      // Add more recipes as needed
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Recipes'),
      ),
      body: favoriteRecipes.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.favorite_border, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No favorite recipes yet',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Start exploring recipes and save your favorites!',
                    style: TextStyle(color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: favoriteRecipes.length,
              itemBuilder: (context, index) {
                final recipe = favoriteRecipes[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(16),
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).primaryColor,
                      child: const Icon(Icons.restaurant_menu, color: Colors.white),
                    ),
                    title: Text(
                      recipe['name'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        Text('Cuisine: ${recipe['cuisine']}'),
                        Text('Time: ${recipe['time']}'),
                        Text('Difficulty: ${recipe['difficulty']}'),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.favorite, color: Colors.red),
                      onPressed: () {
                        // Remove from favorites
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Recipe removed from favorites'),
                          ),
                        );
                      },
                    ),
                    onTap: () {
                      // Navigate to recipe details
                    },
                  ),
                );
              },
            ),
    );
  }
}
