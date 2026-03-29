import 'package:flutter/material.dart';
import '../../models/recipe_model.dart';

class NutrifactsScreen extends StatelessWidget {
  static String routeName = "/nutrifacts";

  const NutrifactsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Safely get the recipe from arguments with null check
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args == null || args is! Recipe) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Nutritional Information'),
        ),
        body: const Center(
          child: Text('No recipe data available'),
        ),
      );
    }

    final recipe = args as Recipe;

    return Scaffold(
      appBar: AppBar(
        title: Text('${recipe.name} - Nutrition'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Nutritional Information',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 24),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2,
                        crossAxisSpacing: 16,
                        mainAxisSpacing: 16,
                      ),
                      itemCount: recipe.nutritionalInfo.length,
                      itemBuilder: (context, index) {
                        final entry = recipe.nutritionalInfo.entries.elementAt(index);
                        return _NutrientCard(
                          name: entry.key,
                          value: entry.value,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Health Tips',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HealthTip(
                      icon: Icons.local_fire_department,
                      title: 'Calorie Balance',
                      description: 'This recipe contains ${recipe.nutritionalInfo['calories']} calories. Adjust portion sizes based on your daily caloric needs.',
                    ),
                    const Divider(),
                    _HealthTip(
                      icon: Icons.fitness_center,
                      title: 'Protein Content',
                      description: 'With ${recipe.nutritionalInfo['protein']} of protein, this recipe supports muscle maintenance and growth.',
                    ),
                    const Divider(),
                    _HealthTip(
                      icon: Icons.energy_savings_leaf,
                      title: 'Carbohydrates',
                      description: 'Contains ${recipe.nutritionalInfo['carbs']} of carbs, providing energy for your daily activities.',
                    ),
                    const Divider(),
                    _HealthTip(
                      icon: Icons.water_drop,
                      title: 'Fat Content',
                      description: 'Includes ${recipe.nutritionalInfo['fat']} of healthy fats, essential for nutrient absorption.',
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NutrientCard extends StatelessWidget {
  final String name;
  final String value;

  const _NutrientCard({
    required this.name,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            name.toUpperCase(),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _HealthTip extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _HealthTip({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).primaryColor),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
