import 'package:flutter/material.dart';

class DietaryRestrictionsScreen extends StatefulWidget {
  static String routeName = "/dietary_restrictions";

  const DietaryRestrictionsScreen({Key? key}) : super(key: key);

  @override
  State<DietaryRestrictionsScreen> createState() => _DietaryRestrictionsScreenState();
}

class _DietaryRestrictionsScreenState extends State<DietaryRestrictionsScreen> {
  final Map<String, bool> _dietaryRestrictions = {
    'Vegetarian': false,
    'Vegan': false,
    'Gluten-Free': false,
    'Dairy-Free': false,
    'Keto': false,
    'Paleo': false,
    'Low-Carb': false,
    'Low-Fat': false,
    'Mediterranean': false,
    'Kosher': false,
    'Halal': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dietary Restrictions'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select your dietary preferences:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _dietaryRestrictions.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                String key = _dietaryRestrictions.keys.elementAt(index);
                return SwitchListTile(
                  title: Text(key),
                  value: _dietaryRestrictions[key]!,
                  onChanged: (bool value) {
                    setState(() {
                      _dietaryRestrictions[key] = value;
                    });
                  },
                  secondary: Icon(
                    Icons.food_bank,
                    color: _dietaryRestrictions[key]! ? Colors.green : Colors.grey,
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Save preferences
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Preferences saved!')),
                  );
                  Navigator.pop(context);
                },
                child: const Text('Save Preferences'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
