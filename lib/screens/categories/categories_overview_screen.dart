import 'package:flutter/material.dart';

class CategoriesOverviewScreen extends StatelessWidget {
  static String routeName = "/categories_overview";

  const CategoriesOverviewScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> categories = [
      {
        "name": "Asian",
        "icon": Icons.restaurant_menu,
        "color": Colors.red[400],
        "description": "Explore authentic Asian cuisines"
      },
      {
        "name": "Italian",
        "icon": Icons.local_pizza,
        "color": Colors.green[400],
        "description": "Classic Italian recipes"
      },
      {
        "name": "Japanese",
        "icon": Icons.rice_bowl,
        "color": Colors.pink[400],
        "description": "Traditional Japanese dishes"
      },
      {
        "name": "European",
        "icon": Icons.bakery_dining,
        "color": Colors.blue[400],
        "description": "European culinary delights"
      },
      {
        "name": "American",
        "icon": Icons.fastfood,
        "color": Colors.orange[400],
        "description": "American comfort food"
      },
      {
        "name": "Australian",
        "icon": Icons.set_meal,
        "color": Colors.purple[400],
        "description": "Australian specialties"
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Recipe Categories"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.85,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            return CategoryCard(
              name: categories[index]["name"],
              icon: categories[index]["icon"],
              color: categories[index]["color"]!,
              description: categories[index]["description"],
              onTap: () {
                Navigator.pushNamed(
                  context,
                  "/category_recipes",
                  arguments: categories[index]["name"],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class CategoryCard extends StatelessWidget {
  final String name;
  final IconData icon;
  final Color color;
  final String description;
  final VoidCallback onTap;

  const CategoryCard({
    Key? key,
    required this.name,
    required this.icon,
    required this.color,
    required this.description,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(height: 12),
              Text(
                name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                description,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
