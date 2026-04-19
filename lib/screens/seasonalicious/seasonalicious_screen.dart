import 'package:flutter/material.dart';

class SeasonaliciousScreen extends StatefulWidget {
  static String routeName = "/seasonalicious";

  const SeasonaliciousScreen({super.key});

  @override
  State<SeasonaliciousScreen> createState() => _SeasonaliciousScreenState();
}

class _SeasonaliciousScreenState extends State<SeasonaliciousScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String _currentSeason;
  late String _location;
  final List<String> _locations = ['North America', 'Europe', 'Asia', 'Australia'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _currentSeason = _getCurrentSeason();
    _location = _locations[0]; // Default to North America

    // Set initial tab based on current season
    switch (_currentSeason) {
      case 'Spring':
        _tabController.index = 0;
        break;
      case 'Summer':
        _tabController.index = 1;
        break;
      case 'Fall':
        _tabController.index = 2;
        break;
      case 'Winter':
        _tabController.index = 3;
        break;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _getCurrentSeason() {
    final now = DateTime.now();
    final month = now.month;

    // Northern hemisphere seasons
    if (month >= 3 && month <= 5) return 'Spring';
    if (month >= 6 && month <= 8) return 'Summer';
    if (month >= 9 && month <= 11) return 'Fall';
    return 'Winter';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Seasonalicious", 
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              _showInfoDialog(context);
            },
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Spring'),
            Tab(text: 'Summer'),
            Tab(text: 'Fall'),
            Tab(text: 'Winter'),
          ],
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          indicatorColor: Colors.white,
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green[100],
            child: Row(
              children: [
                const Icon(Icons.location_on, color: Colors.green),
                const SizedBox(width: 8),
                const Text('Region:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                // Wrapped in Expanded to prevent overflow
                Expanded(
                  child: DropdownButton<String>(
                    value: _location,
                    isDense: true, // Makes the dropdown more compact
                    isExpanded: false, // Prevents it from taking full width
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _location = newValue;
                        });
                      }
                    },
                    items: _locations.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 8),
                // Wrap the Chip in a Flexible widget
                Flexible(
                  child: Chip(
                    avatar: const Icon(Icons.calendar_today, size: 16, color: Colors.white),
                    label: Text(
                      'Current: $_currentSeason',
                      style: const TextStyle(color: Colors.white),
                      overflow: TextOverflow.ellipsis, // Handle text overflow
                    ),
                    backgroundColor: Colors.green[700],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildSeasonalContent('Spring', _location),
                _buildSeasonalContent('Summer', _location),
                _buildSeasonalContent('Fall', _location),
                _buildSeasonalContent('Winter', _location),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).pushNamed('/seasonal_recipes');
        },
        backgroundColor: Colors.orange,
        child: const Icon(Icons.restaurant),
        tooltip: 'Seasonal Recipes',
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('About Seasonalicious'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Seasonalicious helps you discover which fruits and vegetables are in season.'),
                SizedBox(height: 8),
                Text('Eating seasonally has many benefits:'),
                SizedBox(height: 4),
                Text('• Better taste and nutrition'),
                Text('• Lower cost'),
                Text('• Reduced environmental impact'),
                Text('• Support for local farmers'),
                SizedBox(height: 8),
                Text('Switch between seasons and regions to see what\'s currently in season near you!'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Got it!'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Widget _buildSeasonalContent(String season, String location) {
    // Get the appropriate produce for the season and location
    final List<ProduceItem> seasonalProduce = _getSeasonalProduce(season, location);

    return Container(
      color: _getSeasonColor(season).withOpacity(0.1),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 8.0),
            child: Text(
              '$season Seasonal Produce in $location',
              style: TextStyle(
                fontSize: 18, // Slightly smaller font size
                fontWeight: FontWeight.bold,
                color: _getSeasonColor(season),
              ),
              textAlign: TextAlign.center, // Center text
              overflow: TextOverflow.ellipsis, // Handle potential overflow
            ),
          ),
          Expanded(
            // Make GridView more responsive for various screen sizes
            child: GridView.builder(
              padding: const EdgeInsets.all(12), // Slightly smaller padding
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.85, // Adjust for taller cards if needed
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: seasonalProduce.length,
              itemBuilder: (context, index) {
                return _buildProduceCard(seasonalProduce[index], season);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            color: _getSeasonColor(season).withOpacity(0.2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$season Seasonal Eating Tips:',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getSeasonalTips(season),
                  // Added maxLines and overflow properties to prevent text overflow
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProduceCard(ProduceItem produce, String season) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () {
          _showProduceDetails(context, produce);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 3, // Adjust flex for better proportions
              child: Container(
                decoration: BoxDecoration(
                  color: _getProduceColor(produce.category),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: Center(
                  child: Icon(
                    _getProduceIcon(produce.category),
                    size: 40, // Slightly smaller icon
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 2, // Adjust flex for better proportions
              child: Padding(
                padding: const EdgeInsets.all(8), // Smaller padding
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      produce.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14, // Smaller font
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2), // Smaller spacing
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          size: 12, // Smaller icon
                          color: _getSeasonColor(season),
                        ),
                        const SizedBox(width: 2), // Smaller spacing
                        Expanded(
                          child: Text(
                            produce.peakMonth,
                            style: TextStyle(
                              fontSize: 10, // Smaller font
                              color: Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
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

  void _showProduceDetails(BuildContext context, ProduceItem produce) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _getProduceColor(produce.category),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getProduceIcon(produce.category),
                            size: 32,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                produce.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                produce.category,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Peak Season',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Best during ${produce.peakMonth}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Nutrition Highlights',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...produce.nutritionHighlights.map((highlight) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Row(
                            children: [
                              const Icon(Icons.check_circle, color: Colors.green, size: 16),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  highlight,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        )),
                    const SizedBox(height: 16),
                    const Text(
                      'Storage Tips',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(produce.storageTip),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.of(context).pushNamed('/seasonal_recipes', arguments: produce.name);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Find Recipes',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Color _getSeasonColor(String season) {
    switch (season) {
      case 'Spring':
        return Colors.green;
      case 'Summer':
        return Colors.orange;
      case 'Fall':
        return Colors.deepOrange;
      case 'Winter':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  Color _getProduceColor(String category) {
    switch (category) {
      case 'Fruit':
        return Colors.red;
      case 'Vegetable':
        return Colors.green[700]!;
      case 'Herb':
        return Colors.teal;
      case 'Leafy Green':
        return Colors.lightGreen;
      default:
        return Colors.grey;
    }
  }

  IconData _getProduceIcon(String category) {
    switch (category) {
      case 'Fruit':
        return Icons.apple;
      case 'Vegetable':
        return Icons.eco;
      case 'Herb':
        return Icons.spa;
      case 'Leafy Green':
        return Icons.local_florist;
      default:
        return Icons.grass;
    }
  }

  String _getSeasonalTips(String season) {
    switch (season) {
      case 'Spring':
        return 'Spring brings tender greens and early fruits. Try light steaming and fresh salads to enjoy their delicate flavors.';
      case 'Summer':
        return 'Summer offers an abundance of fruits and vegetables. Enjoy them raw, grilled, or in refreshing smoothies and cold soups.';
      case 'Fall':
        return 'Fall is harvest season with hearty root vegetables and squashes. Roasting and baking help enhance their natural sweetness.';
      case 'Winter':
        return 'Winter features storage crops and hearty greens. Slow cooking methods like stewing and braising bring out their rich flavors.';
      default:
        return '';
    }
  }

  List<ProduceItem> _getSeasonalProduce(String season, String location) {
    // This would ideally come from a database or API
    // Simplified example data
    if (location == 'North America') {
      switch (season) {
        case 'Spring':
          return [
            ProduceItem(
              name: 'Asparagus',
              category: 'Vegetable',
              peakMonth: 'Apr-May',
              nutritionHighlights: ['Folate', 'Vitamin K', 'Fiber'],
              storageTip: 'Store upright in water like flowers, or wrap ends in damp paper towel and refrigerate.',
            ),
            ProduceItem(
              name: 'Strawberries',
              category: 'Fruit',
              peakMonth: 'May-Jun',
              nutritionHighlights: ['Vitamin C', 'Manganese', 'Antioxidants'],
              storageTip: 'Refrigerate unwashed berries in a single layer on paper towels. Use within 2-3 days.',
            ),
            ProduceItem(
              name: 'Peas',
              category: 'Vegetable',
              peakMonth: 'Apr-Jun',
              nutritionHighlights: ['Protein', 'Vitamin K', 'Manganese'],
              storageTip: 'Refrigerate in a perforated plastic bag. Shell just before cooking.',
            ),
            ProduceItem(
              name: 'Spinach',
              category: 'Leafy Green',
              peakMonth: 'Mar-May',
              nutritionHighlights: ['Iron', 'Vitamin A', 'Folate'],
              storageTip: 'Wrap in paper towels and store in a plastic bag in the refrigerator crisper drawer.',
            ),
            ProduceItem(
              name: 'Radishes',
              category: 'Vegetable',
              peakMonth: 'Apr-May',
              nutritionHighlights: ['Vitamin C', 'Potassium', 'Folate'],
              storageTip: 'Remove tops and store in a sealed container with water.',
            ),
            ProduceItem(
              name: 'Rhubarb',
              category: 'Vegetable',
              peakMonth: 'Apr-Jun',
              nutritionHighlights: ['Vitamin K', 'Calcium', 'Fiber'],
              storageTip: 'Wrap stalks in foil and refrigerate. Do not eat the leaves!',
            ),
          ];
        case 'Summer':
          return [
            ProduceItem(
              name: 'Tomatoes',
              category: 'Vegetable',
              peakMonth: 'Jul-Sep',
              nutritionHighlights: ['Vitamin C', 'Lycopene', 'Potassium'],
              storageTip: 'Store at room temperature away from direct sunlight. Never refrigerate tomatoes!',
            ),
            ProduceItem(
              name: 'Corn',
              category: 'Vegetable',
              peakMonth: 'Jul-Aug',
              nutritionHighlights: ['Fiber', 'Vitamin B1', 'Folate'],
              storageTip: 'Keep husks on and refrigerate. Best used within 1-2 days.',
            ),
            ProduceItem(
              name: 'Blueberries',
              category: 'Fruit',
              peakMonth: 'Jun-Aug',
              nutritionHighlights: ['Antioxidants', 'Vitamin K', 'Manganese'],
              storageTip: 'Refrigerate unwashed in their original container. Rinse just before eating.',
            ),
            ProduceItem(
              name: 'Zucchini',
              category: 'Vegetable',
              peakMonth: 'Jun-Aug',
              nutritionHighlights: ['Vitamin C', 'Vitamin B6', 'Manganese'],
              storageTip: 'Refrigerate in a perforated plastic bag. Use within one week.',
            ),
            ProduceItem(
              name: 'Basil',
              category: 'Herb',
              peakMonth: 'Jun-Sep',
              nutritionHighlights: ['Vitamin K', 'Manganese', 'Antioxidants'],
              storageTip: 'Treat like cut flowers: trim stems and place in water at room temperature.',
            ),
            ProduceItem(
              name: 'Peaches',
              category: 'Fruit',
              peakMonth: 'Jul-Aug',
              nutritionHighlights: ['Vitamin C', 'Vitamin A', 'Potassium'],
              storageTip: 'Ripen at room temperature, then refrigerate for up to 5 days.',
            ),
          ];
        case 'Fall':
          return [
            ProduceItem(
              name: 'Apples',
              category: 'Fruit',
              peakMonth: 'Sep-Oct',
              nutritionHighlights: ['Fiber', 'Vitamin C', 'Antioxidants'],
              storageTip: 'Store in a cool, dark place. Can be refrigerated for longer storage.',
            ),
            ProduceItem(
              name: 'Butternut Squash',
              category: 'Vegetable',
              peakMonth: 'Sep-Nov',
              nutritionHighlights: ['Vitamin A', 'Vitamin C', 'Magnesium'],
              storageTip: 'Store whole squash in a cool, dark place for up to 3 months.',
            ),
            ProduceItem(
              name: 'Brussels Sprouts',
              category: 'Vegetable',
              peakMonth: 'Sep-Nov',
              nutritionHighlights: ['Vitamin K', 'Vitamin C', 'Folate'],
              storageTip: 'Refrigerate unwashed in a sealed container for up to a week.',
            ),
            ProduceItem(
              name: 'Cranberries',
              category: 'Fruit',
              peakMonth: 'Oct-Dec',
              nutritionHighlights: ['Vitamin C', 'Manganese', 'Antioxidants'],
              storageTip: 'Refrigerate in original packaging. Freeze for longer storage.',
            ),
            ProduceItem(
              name: 'Kale',
              category: 'Leafy Green',
              peakMonth: 'Sep-Nov',
              nutritionHighlights: ['Vitamin K', 'Vitamin C', 'Manganese'],
              storageTip: 'Wrap unwashed leaves in damp paper towels and refrigerate.',
            ),
            ProduceItem(
              name: 'Sweet Potatoes',
              category: 'Vegetable',
              peakMonth: 'Sep-Dec',
              nutritionHighlights: ['Vitamin A', 'Vitamin C', 'Manganese'],
              storageTip: 'Store in a cool, dark place. Do not refrigerate raw sweet potatoes.',
            ),
          ];
        case 'Winter':
          return [
            ProduceItem(
              name: 'Citrus Fruits',
              category: 'Fruit',
              peakMonth: 'Dec-Feb',
              nutritionHighlights: ['Vitamin C', 'Folate', 'Potassium'],
              storageTip: 'Store at room temperature for up to a week or refrigerate for up to 3 weeks.',
            ),
            ProduceItem(
              name: 'Cabbage',
              category: 'Vegetable',
              peakMonth: 'Nov-Feb',
              nutritionHighlights: ['Vitamin C', 'Vitamin K', 'Fiber'],
              storageTip: 'Refrigerate whole heads unwashed in crisper drawer for up to 2 weeks.',
            ),
            ProduceItem(
              name: 'Carrots',
              category: 'Vegetable',
              peakMonth: 'Year-round',
              nutritionHighlights: ['Vitamin A', 'Vitamin K', 'Potassium'],
              storageTip: 'Remove tops and store in a perforated bag in the refrigerator.',
            ),
            ProduceItem(
              name: 'Leeks',
              category: 'Vegetable',
              peakMonth: 'Oct-Mar',
              nutritionHighlights: ['Vitamin A', 'Vitamin K', 'Manganese'],
              storageTip: 'Wrap unwashed leeks in a damp paper towel and refrigerate.',
            ),
            ProduceItem(
              name: 'Parsnips',
              category: 'Vegetable',
              peakMonth: 'Nov-Mar',
              nutritionHighlights: ['Vitamin C', 'Folate', 'Fiber'],
              storageTip: 'Store unwashed in a plastic bag in the refrigerator for up to 2 weeks.',
            ),
            ProduceItem(
              name: 'Turnips',
              category: 'Vegetable',
              peakMonth: 'Oct-Mar',
              nutritionHighlights: ['Vitamin C', 'Fiber', 'Calcium'],
              storageTip: 'Remove tops and store in a plastic bag in the refrigerator.',
            ),
          ];
        default:
          return [];
      }
    } else {
      // Simplified example data for other regions
      return [
        ProduceItem(
          name: 'Example Produce 1',
          category: 'Vegetable',
          peakMonth: 'Mid-season',
          nutritionHighlights: ['Vitamin A', 'Vitamin C', 'Fiber'],
          storageTip: 'Example storage tip for this produce item.',
        ),
        ProduceItem(
          name: 'Example Produce 2',
          category: 'Fruit',
          peakMonth: 'Mid-season',
          nutritionHighlights: ['Vitamin B', 'Potassium', 'Antioxidants'],
          storageTip: 'Example storage tip for this produce item.',
        ),
        ProduceItem(
          name: 'Example Produce 3',
          category: 'Leafy Green',
          peakMonth: 'Mid-season',
          nutritionHighlights: ['Iron', 'Calcium', 'Vitamin K'],
          storageTip: 'Example storage tip for this produce item.',
        ),
        ProduceItem(
          name: 'Example Produce 4',
          category: 'Herb',
          peakMonth: 'Mid-season',
          nutritionHighlights: ['Vitamin E', 'Antioxidants', 'Essential Oils'],
          storageTip: 'Example storage tip for this produce item.',
        ),
      ];
    }
  }
}

class ProduceItem {
  final String name;
  final String category;
  final String peakMonth;
  final List<String> nutritionHighlights;
  final String storageTip;

  ProduceItem({
    required this.name,
    required this.category,
    required this.peakMonth,
    required this.nutritionHighlights,
    required this.storageTip,
  });
}