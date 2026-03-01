import 'package:flutter/material.dart';

class FavoriteCuisinesScreen extends StatefulWidget {
  static String routeName = "/favorite_cuisines";

  const FavoriteCuisinesScreen({Key? key}) : super(key: key);

  @override
  State<FavoriteCuisinesScreen> createState() => _FavoriteCuisinesScreenState();
}

class _FavoriteCuisinesScreenState extends State<FavoriteCuisinesScreen> {
  final List<Map<String, dynamic>> _cuisines = [
    {'name': 'Italian', 'icon': Icons.local_pizza, 'selected': false},
    {'name': 'Chinese', 'icon': Icons.rice_bowl, 'selected': false},
    {'name': 'Japanese', 'icon': Icons.set_meal, 'selected': false},
    {'name': 'Mexican', 'icon': Icons.local_dining, 'selected': false},
    {'name': 'Indian', 'icon': Icons.restaurant, 'selected': false},
    {'name': 'Thai', 'icon': Icons.soup_kitchen, 'selected': false},
    {'name': 'French', 'icon': Icons.bakery_dining, 'selected': false},
    {'name': 'Greek', 'icon': Icons.local_restaurant, 'selected': false},
    {'name': 'Spanish', 'icon': Icons.tapas, 'selected': false},
    {'name': 'Korean', 'icon': Icons.ramen_dining, 'selected': false},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Cuisines'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Select your favorite cuisines',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.5,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: _cuisines.length,
              itemBuilder: (context, index) {
                return Card(
                  color: _cuisines[index]['selected'] 
                      ? Theme.of(context).primaryColor.withOpacity(0.2)
                      : null,
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        _cuisines[index]['selected'] = !_cuisines[index]['selected'];
                      });
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _cuisines[index]['icon'],
                          size: 32,
                          color: _cuisines[index]['selected']
                              ? Theme.of(context).primaryColor
                              : Colors.grey,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _cuisines[index]['name'],
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: _cuisines[index]['selected']
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: _cuisines[index]['selected']
                                ? Theme.of(context).primaryColor
                                : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Save selected cuisines
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Preferences saved!')),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Save Preferences'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
