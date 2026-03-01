import 'package:flutter/material.dart';

class AllergyInformationScreen extends StatefulWidget {
  static String routeName = "/allergy_information";

  const AllergyInformationScreen({Key? key}) : super(key: key);

  @override
  State<AllergyInformationScreen> createState() => _AllergyInformationScreenState();
}

class _AllergyInformationScreenState extends State<AllergyInformationScreen> {
  final Map<String, bool> _allergies = {
    'Peanuts': false,
    'Tree Nuts': false,
    'Milk': false,
    'Eggs': false,
    'Soy': false,
    'Wheat': false,
    'Fish': false,
    'Shellfish': false,
    'Sesame': false,
    'Mustard': false,
    'Celery': false,
    'Sulphites': false,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Allergy Information'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'Select your allergies:',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Text(
                  'This information will help us filter out recipes that contain allergens.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 24),
                ...List.generate(
                  _allergies.length,
                  (index) {
                    String allergen = _allergies.keys.elementAt(index);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: CheckboxListTile(
                        title: Text(allergen),
                        value: _allergies[allergen],
                        onChanged: (bool? value) {
                          setState(() {
                            _allergies[allergen] = value ?? false;
                          });
                        },
                        secondary: const Icon(Icons.warning_amber),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text(
                  'Note: Always check ingredient labels as product formulations may change.',
                  style: TextStyle(color: Colors.red, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      // Save allergy information
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Allergy information saved!')),
                      );
                      Navigator.pop(context);
                    },
                    child: const Text('Save Allergy Information'),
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
