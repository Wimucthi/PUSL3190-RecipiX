import 'package:flutter/material.dart';

class LocalizeScreen extends StatefulWidget {
  static String routeName = "/localize";

  const LocalizeScreen({super.key});

  @override
  State<LocalizeScreen> createState() => _LocalizeScreenState();
}

class _LocalizeScreenState extends State<LocalizeScreen> {
  final List<String> _locationTypes = [
    'Farmers Markets',
    'CSA Programs',
    'Farm Stands',
    'Food Co-ops',
    'Pick Your Own'
  ];
  
  String _selectedType = 'Farmers Markets';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Local Food Sources",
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
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green[100],
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by location or name...',
                    prefixIcon: const Icon(Icons.search, color: Colors.green),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.green[200]!),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _locationTypes.map((type) => 
                      Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ChoiceChip(
                          label: Text(type),
                          selected: _selectedType == type,
                          selectedColor: Colors.green[700],
                          labelStyle: TextStyle(
                            color: _selectedType == type ? Colors.white : Colors.black,
                          ),
                          onSelected: (selected) {
                            if (selected) {
                              setState(() {
                                _selectedType = type;
                              });
                            }
                          },
                        ),
                      )
                    ).toList(),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _buildLocationsListView(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddLocationDialog(context);
        },
        backgroundColor: Colors.green[700],
        child: const Icon(Icons.add_location_alt),
        tooltip: 'Suggest a Location',
      ),
    );
  }

  Widget _buildLocationsListView() {
    // Filter locations based on search query and selected type
    final List<LocalFoodSource> filteredLocations = _getLocalFoodSources()
        .where((location) => 
            location.type == _selectedType &&
            (location.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             location.address.toLowerCase().contains(_searchQuery.toLowerCase())))
        .toList();
    
    if (filteredLocations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No ${_selectedType.toLowerCase()} found',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Try changing your filters or search term',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredLocations.length,
      itemBuilder: (context, index) {
        final location = filteredLocations[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: InkWell(
            onTap: () => _showLocationDetails(context, location),
            borderRadius: BorderRadius.circular(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: 100,
                  decoration: BoxDecoration(
                    color: _getLocationColor(location.type),
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                  ),
                  child: Center(
                    child: Icon(
                      _getLocationIcon(location.type),
                      size: 48,
                      color: Colors.white,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              location.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              location.distance,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.green[700],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              location.address,
                              style: TextStyle(color: Colors.grey[600]),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                          const SizedBox(width: 4),
                          Text(
                            location.hours,
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: location.features.map((feature) => 
                          Chip(
                            label: Text(
                              feature,
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor: Colors.grey[200],
                            padding: EdgeInsets.zero,
                            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          )
                        ).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
  
  void _showLocationDetails(BuildContext context, LocalFoodSource location) {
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
                            color: _getLocationColor(location.type),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            _getLocationIcon(location.type),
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
                                location.name,
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                location.type,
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
                    ListTile(
                      leading: Icon(Icons.location_on, color: Colors.green[700]),
                      title: const Text('Address'),
                      subtitle: Text(location.address),
                      contentPadding: EdgeInsets.zero,
                    ),
                    ListTile(
                      leading: Icon(Icons.access_time, color: Colors.green[700]),
                      title: const Text('Hours'),
                      subtitle: Text(location.hours),
                      contentPadding: EdgeInsets.zero,
                    ),
                    if (location.phone.isNotEmpty)
                      ListTile(
                        leading: Icon(Icons.phone, color: Colors.green[700]),
                        title: const Text('Phone'),
                        subtitle: Text(location.phone),
                        contentPadding: EdgeInsets.zero,
                      ),
                    if (location.website.isNotEmpty)
                      ListTile(
                        leading: Icon(Icons.language, color: Colors.green[700]),
                        title: const Text('Website'),
                        subtitle: Text(location.website),
                        contentPadding: EdgeInsets.zero,
                      ),
                    const SizedBox(height: 16),
                    const Text(
                      'Available Products',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: location.products.map((product) => 
                        Chip(
                          label: Text(product),
                          backgroundColor: Colors.green[100],
                          labelStyle: TextStyle(color: Colors.green[700]),
                        )
                      ).toList(),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Features',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...location.features.map((feature) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.green, size: 16),
                          const SizedBox(width: 8),
                          Text(feature),
                        ],
                      ),
                    )),
                    const SizedBox(height: 24),
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(location.description),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          // Here you would launch maps with the location
                          Navigator.pop(context); // Just close for now
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[700],
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text(
                          'Get Directions',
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

  void _showAddLocationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Suggest a Local Food Source'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Thank you for helping our community find local food sources!'),
                SizedBox(height: 8),
                Text('This feature will be available soon. In the meantime, you can email your suggestions to:'),
                SizedBox(height: 8),
                Text('support@seasonalicious.app', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('About Local Food Sources'),
          content: const SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Supporting local food systems has many benefits:'),
                SizedBox(height: 8),
                Text('• Fresher, more nutritious produce'),
                Text('• Lower carbon footprint from reduced transportation'),
                Text('• Support for local farmers and the local economy'),
                Text('• Greater food security for your community'),
                Text('• Connection to the people who grow your food'),
                SizedBox(height: 8),
                Text('Find the perfect local food source for your needs using the filters and search options.'),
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

  Color _getLocationColor(String type) {
    switch (type) {
      case 'Farmers Markets':
        return Colors.green[700]!;
      case 'CSA Programs':
        return Colors.teal;
      case 'Farm Stands':
        return Colors.lightGreen;
      case 'Food Co-ops':
        return Colors.amber[700]!;
      case 'Pick Your Own':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  IconData _getLocationIcon(String type) {
    switch (type) {
      case 'Farmers Markets':
        return Icons.store;
      case 'CSA Programs':
        return Icons.inventory;
      case 'Farm Stands':
        return Icons.agriculture;
      case 'Food Co-ops':
        return Icons.group;
      case 'Pick Your Own':
        return Icons.nature_people;
      default:
        return Icons.place;
    }
  }

  List<LocalFoodSource> _getLocalFoodSources() {
    // This would ideally come from a database or API
    // Sample data for demonstration
    return [
      LocalFoodSource(
        name: 'Downtown Farmers Market',
        type: 'Farmers Markets',
        address: '123 Main Street, Cityville',
        hours: 'Saturdays 8am-1pm',
        distance: '0.8 mi',
        phone: '(555) 123-4567',
        website: 'www.downtownfarmersmarket.org',
        description: 'A vibrant farmers market featuring over 40 local vendors offering fresh produce, artisanal foods, and handcrafted goods. The market runs year-round with seasonal offerings.',
        features: ['Organic Options', 'Credit Cards Accepted', 'Pet Friendly'],
        products: ['Vegetables', 'Fruits', 'Eggs', 'Honey', 'Bread', 'Cheese'],
      ),
      LocalFoodSource(
        name: 'Green Valley CSA',
        type: 'CSA Programs',
        address: '456 Valley Road, Farmington',
        hours: 'Pick-up Thursdays 3pm-7pm',
        distance: '5.2 mi',
        phone: '(555) 987-6543',
        website: 'www.greenvalleyfarm.com',
        description: 'Family-owned farm offering seasonal CSA shares with weekly or bi-weekly pickup options. Members receive a box of freshly harvested produce and can add on options like eggs, honey, and flowers.',
        features: ['Organic Certified', 'Payment Plans', 'Farm Events'],
        products: ['Seasonal Produce Box', 'Eggs Add-on', 'Flower Share'],
      ),
      LocalFoodSource(
        name: 'Johnson Family Farm Stand',
        type: 'Farm Stands',
        address: '789 Rural Route, Countryside',
        hours: 'Daily 9am-6pm',
        distance: '7.5 mi',
        phone: '(555) 345-6789',
        website: 'www.johnsonfamilyfarm.com',
        description: 'Fourth-generation family farm with a year-round farm stand offering seasonal produce, fresh eggs, homemade preserves, and local honey. Known for their heirloom tomatoes and sweet corn in summer.',
        features: ['No Sprays Used', 'Self-Service Options', 'Seasonal U-Pick'],
        products: ['Vegetables', 'Fruits', 'Eggs', 'Preserves', 'Honey'],
      ),
      LocalFoodSource(
        name: 'Community Food Co-op',
        type: 'Food Co-ops',
        address: '321 Oak Street, Cityville',
        hours: 'Mon-Sat 8am-8pm, Sun 10am-6pm',
        distance: '1.2 mi',
        phone: '(555) 234-5678',
        website: 'www.communityfoodcoop.org',
        description: 'Member-owned grocery store focused on local, organic, and sustainably produced foods. Members receive special discounts, but shopping is open to the public.',
        features: ['Bulk Section', 'Local Focus', 'Member Discounts'],
        products: ['Produce', 'Dairy', 'Meat', 'Bulk Foods', 'Household Items'],
      ),
      LocalFoodSource(
        name: 'Berry Patch Farms',
        type: 'Pick Your Own',
        address: '159 Berry Lane, Orchard Hills',
        hours: 'Seasonal: Jun-Aug, Thur-Sun 9am-4pm',
        distance: '12.4 mi',
        phone: '(555) 876-5432',
        website: 'www.berrypatchfarms.net',
        description: 'Family-friendly farm offering seasonal U-pick strawberries, blueberries, and raspberries. Also has a small farm store with pre-picked produce and homemade ice cream.',
        features: ['Family Friendly', 'Containers Provided', 'Picnic Area'],
        products: ['Strawberries', 'Blueberries', 'Raspberries', 'Ice Cream'],
      ),
      LocalFoodSource(
        name: 'Westside Farmers Market',
        type: 'Farmers Markets',
        address: '753 West Ave, Cityville',
        hours: 'Wednesdays 3pm-7pm',
        distance: '3.5 mi',
        phone: '(555) 765-4321',
        website: 'www.westsidefarmersmarket.org',
        description: 'Mid-week farmers market featuring 25+ vendors, live music, and food trucks. A great place to stock up on fresh produce for the rest of the week.',
        features: ['Live Music', 'Food Trucks', 'Craft Vendors'],
        products: ['Vegetables', 'Fruits', 'Meat', 'Prepared Foods', 'Crafts'],
      ),
    ];
  }
}

class LocalFoodSource {
  final String name;
  final String type;
  final String address;
  final String hours;
  final String distance;
  final String phone;
  final String website;
  final String description;
  final List<String> features;
  final List<String> products;

  LocalFoodSource({
    required this.name,
    required this.type,
    required this.address,
    required this.hours,
    required this.distance,
    required this.phone,
    required this.website,
    required this.description,
    required this.features,
    required this.products,
  });
}