import 'package:flutter/material.dart';

class SeasonalRecipesScreen extends StatelessWidget {
  static String routeName = "/seasonal_recipes";
  final String? ingredient;

  const SeasonalRecipesScreen({Key? key, this.ingredient}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Get the ingredient from route arguments if not provided directly
    final routeIngredient = ingredient ?? ModalRoute.of(context)?.settings.arguments as String?;

    return Scaffold(
      appBar: AppBar(
        title: Text(routeIngredient != null 
          ? 'Recipes with ${routeIngredient}'
          : 'Seasonal Recipes'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (routeIngredient != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Text(
                  'Discover delicious recipes featuring ${routeIngredient}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: 5, // Replace with actual recipe count
                itemBuilder: (context, index) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16.0),
                    child: ListTile(
                      leading: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.restaurant, color: Colors.grey),
                      ),
                      title: Text('Recipe ${index + 1}'), // Replace with actual recipe name
                      subtitle: const Text('30 mins | Easy'), // Replace with actual recipe details
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        // Navigate to recipe details
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Add functionality to filter or sort recipes
        },
        child: const Icon(Icons.filter_list),
      ),
    );
  }
}
