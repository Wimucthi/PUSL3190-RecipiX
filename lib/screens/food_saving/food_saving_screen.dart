import 'package:flutter/material.dart';

class FoodSavingScreen extends StatefulWidget {
  static String routeName = "/food_saving";

  const FoodSavingScreen({super.key});

  @override
  State<FoodSavingScreen> createState() => _FoodSavingScreenState();
}

class _FoodSavingScreenState extends State<FoodSavingScreen> {
  final List<FoodSavingTip> _foodSavingTips = [
    FoodSavingTip(
      title: 'Proper Storage',
      description: 'Store fruits and vegetables separately. Many fruits release ethylene gas which can make vegetables spoil faster.',
      icon: Icons.kitchen,
      expanded: false,
    ),
    FoodSavingTip(
      title: 'Meal Planning',
      description: 'Plan your meals for the week and only buy what you need. Make a shopping list and stick to it to avoid impulse purchases.',
      icon: Icons.list_alt,
      expanded: false,
    ),
    FoodSavingTip(
      title: 'Freeze Leftovers',
      description: 'Freeze leftovers in portion-sized containers for quick and easy meals later. Label containers with contents and date.',
      icon: Icons.ac_unit,
      expanded: false,
    ),
    FoodSavingTip(
      title: 'Use the FIFO Method',
      description: 'First In, First Out: Place newly bought foods at the back of the refrigerator and move older items to the front to use them first.',
      icon: Icons.swap_horiz,
      expanded: false,
    ),
    FoodSavingTip(
      title: 'Understand Date Labels',
      description: '"Best before" indicates quality, not safety. Many foods are still safe to eat after this date. "Use by" dates are about safety.',
      icon: Icons.calendar_today,
      expanded: false,
    ),
    FoodSavingTip(
      title: 'Creative Leftovers',
      description: 'Transform leftovers into new meals: vegetable scraps for soup stock, stale bread for croutons, overripe fruit for smoothies.',
      icon: Icons.restaurant,
      expanded: false,
    ),
  ];

  final List<FoodStorageGuide> _storageGuides = [
    FoodStorageGuide(
      foodType: 'Leafy Greens',
      storageTips: 'Wash, thoroughly dry, and store in airtight containers lined with paper towels. Replace paper towels when damp.',
      shelfLife: '5-7 days',
    ),
    FoodStorageGuide(
      foodType: 'Berries',
      storageTips: 'Don\'t wash until ready to eat. Store in breathable containers lined with paper towels in the refrigerator.',
      shelfLife: '3-5 days',
    ),
    FoodStorageGuide(
      foodType: 'Bread',
      storageTips: 'Store at room temperature for short-term use. Freeze sliced bread for longer storage.',
      shelfLife: '3-5 days (room temp), 3 months (frozen)',
    ),
    FoodStorageGuide(
      foodType: 'Meat',
      storageTips: 'Store on the bottom shelf of the refrigerator. Use within 1-2 days or freeze immediately.',
      shelfLife: '1-2 days (refrigerated), 3-6 months (frozen)',
    ),
    FoodStorageGuide(
      foodType: 'Cheese',
      storageTips: 'Wrap in wax paper or parchment, then loosely in plastic. Store in the warmest part of the refrigerator.',
      shelfLife: '2-4 weeks (hard cheese), 1-2 weeks (soft cheese)',
    ),
  ];

  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Food Saving"),
        backgroundColor: Colors.green,
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildTipsPage(),
          _buildStoragePage(),
          _buildWasteLessPage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.lightbulb_outline),
            label: 'Tips',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.kitchen),
            label: 'Storage',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.delete_outline),
            label: 'Waste Less',
          ),
        ],
        selectedItemColor: Colors.green,
      ),
    );
  }

  Widget _buildTipsPage() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text(
          'Food Saving Tips',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Simple ways to reduce food waste and save money',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        ..._foodSavingTips.map((tip) => _buildExpandableTipCard(tip)).toList(),
      ],
    );
  }

  Widget _buildExpandableTipCard(FoodSavingTip tip) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: ExpansionTile(
        leading: Icon(
          tip.icon,
          color: Colors.green,
          size: 30,
        ),
        title: Text(
          tip.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: 18,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              tip.description,
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoragePage() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text(
          'Food Storage Guide',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Proper storage extends the life of your food',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 16),
        // Wrap the DataTable in a SingleChildScrollView with horizontal scrolling
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Food Type', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Storage Tips', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Shelf Life', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: _storageGuides
                .map((guide) => DataRow(cells: [
                      DataCell(Text(guide.foodType)),
                      DataCell(Text(guide.storageTips)),
                      DataCell(Text(guide.shelfLife)),
                    ]))
                .toList(),
            columnSpacing: 20,
          ),
        ),
        const SizedBox(height: 20),
        // Alternative: Use a ListView.builder for a different layout approach
        const Text(
          'Quick Reference',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          _storageGuides.length,
          (index) => Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _storageGuides[index].foodType,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_storageGuides[index].storageTips),
                  const SizedBox(height: 4),
                  Text(
                    'Shelf Life: ${_storageGuides[index].shelfLife}',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Card(
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Temperature Guide',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text('• Refrigerator: Keep at 40°F (4°C) or below'),
                Text('• Freezer: Keep at 0°F (-18°C) or below'),
                Text('• Pantry: Store in cool, dry place between 50-70°F (10-21°C)'),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWasteLessPage() {
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Text(
          'Waste Less Challenge',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Track your progress in reducing food waste',
          style: TextStyle(
            fontSize: 16,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 20),
        // Waste tracking tracker
        Card(
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weekly Waste Tracker',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                LinearProgressIndicator(
                  value: 0.3,
                  backgroundColor: Colors.grey[300],
                  valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                ),
                const SizedBox(height: 8),
                const Text('30% less waste than last week'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    // Add logic to log waste
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Waste logged successfully!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Log Today\'s Waste'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        // Recipe suggestions
        const Card(
          elevation: 4,
          child: Padding(
            padding: EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Use What You Have',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 16),
                Text('Recipe ideas for common leftovers:'),
                SizedBox(height: 8),
                ListTile(
                  leading: Icon(Icons.restaurant, color: Colors.green),
                  title: Text('Stir-Fry with Leftover Vegetables'),
                ),
                ListTile(
                  leading: Icon(Icons.restaurant, color: Colors.green),
                  title: Text('Bread Pudding from Stale Bread'),
                ),
                ListTile(
                  leading: Icon(Icons.restaurant, color: Colors.green),
                  title: Text('Smoothies from Overripe Fruit'),
                ),
                ListTile(
                  leading: Icon(Icons.restaurant, color: Colors.green),
                  title: Text('Soup from Vegetable Scraps'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class FoodSavingTip {
  final String title;
  final String description;
  final IconData icon;
  bool expanded;

  FoodSavingTip({
    required this.title,
    required this.description,
    required this.icon,
    required this.expanded,
  });
}

class FoodStorageGuide {
  final String foodType;
  final String storageTips;
  final String shelfLife;

  FoodStorageGuide({
    required this.foodType,
    required this.storageTips,
    required this.shelfLife,
  });
}