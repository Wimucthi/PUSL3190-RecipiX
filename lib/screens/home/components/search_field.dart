import 'package:flutter/material.dart';
import '../../../constants.dart';
import '../../../screens/categories/category_recipes_screen.dart';
import '../../../screens/ingresnap/ingresnap_screen.dart';
import '../../../screens/ingrecog/ingrecog_screen.dart';
import '../../../screens/recipify/recipify_screen.dart';
import '../../../screens/recipanl/recipanl_screen.dart';
import '../../../screens/nutrifacts/nutrifacts_screen.dart';
import '../../../screens/seasonalicious/seasonalicious_screen.dart';
import '../../../screens/localize/localize_screen.dart';
import '../../../screens/food_saving/food_saving_screen.dart';

class SearchField extends StatefulWidget {
  const SearchField({
    Key? key,
    this.onSearch,
  }) : super(key: key);

  final Function(String)? onSearch;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<SearchSuggestion> _suggestions = [];
  bool _showSuggestions = false;

  // Categories and brands from your application
  final List<String> _categories = [
    // Main Features
    "IngreSnap", "Ingrecog", "Recipify", "Recipanl", "Nutrifacts",
    // Additional Features
    "Food Saving", "Seasonalicious", "Localize",
    // Profile Features
    "Dietary Restrictions", "Favorite Cuisine", "Allergy Information",
    "Save favorite Recipes", "Track Cooking History", "Log Out"
  ];
  
  final List<String> _brands = [
    // Recipe Categories
    "Asian", "Italian", "Japanese", "European", "American", "Australian"
  ];

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _showSuggestions = _focusNode.hasFocus && _searchController.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _updateSuggestions(String query) {
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    List<SearchSuggestion> newSuggestions = [];
    
  

    // Category suggestions
    for (var category in _categories) {
      if (category.toLowerCase().contains(query.toLowerCase())) {
        newSuggestions.add(SearchSuggestion(
          text: category,
          type: SuggestionType.category,
        ));
      }
    }
    
    // Brand suggestions
    for (var brand in _brands) {
      if (brand.toLowerCase().contains(query.toLowerCase())) {
        newSuggestions.add(SearchSuggestion(
          text: brand,
          type: SuggestionType.brand,
        ));
      }
    }

    setState(() {
      _suggestions = newSuggestions;
      _showSuggestions = _focusNode.hasFocus && _suggestions.isNotEmpty;
    });
  }

  void _onSuggestionSelected(BuildContext context, SearchSuggestion suggestion) {
    _searchController.text = suggestion.text;
    setState(() {
      _showSuggestions = false;
    });
    
    if (widget.onSearch != null) {
      widget.onSearch!(suggestion.text);
    }
    
    // Navigate based on suggestion type
    switch (suggestion.type) {

        
      case SuggestionType.category:
        // Navigate based on category
        switch (suggestion.text.toLowerCase()) {
          // Main Features
          case "ingresnap":
            Navigator.pushNamed(context, IngreSnapScreen.routeName);
            break;
          case "ingrecog":
            Navigator.pushNamed(context, IngrecogScreen.routeName);
            break;
          case "recipify":
            Navigator.pushNamed(context, RecipifyScreen.routeName);
            break;
          case "recipanl":
            Navigator.pushNamed(context, RecipanlScreen.routeName);
            break;
          case "nutrifacts":
            Navigator.pushNamed(context, NutrifactsScreen.routeName);
            break;

          // Additional Features
          case "food saving":
            Navigator.pushNamed(context, FoodSavingScreen.routeName);
            break;
          case "seasonalicious":
            Navigator.pushNamed(context, SeasonaliciousScreen.routeName);
            break;
          case "localize":
            Navigator.pushNamed(context, LocalizeScreen.routeName);
            break;

          // Profile Features
          case "dietary restrictions":
          case "favorite cuisine":
          case "allergy information":
          case "save favorite recipes":
          case "track cooking history":
          case "log out":
            Navigator.pushNamed(context, '/profile', arguments: {'section': suggestion.text});
            break;

          case "photo capture":
            Navigator.pushNamed(context, IngreSnapScreen.routeName);
            break;
          case "ingrecog":
          case "ingredient recognition":
            Navigator.pushNamed(context, IngrecogScreen.routeName);
            break;
          case "recipify":
          case "recipe generation":
            Navigator.pushNamed(context, RecipifyScreen.routeName);
            break;
          case "recipanl":
          case "cooking instructions":
            Navigator.pushNamed(context, RecipanlScreen.routeName);
            break;
          case "nutrifacts":
          case "nutritional info":
            Navigator.pushNamed(context, NutrifactsScreen.routeName);
            break;
          default:
            // For other categories like "My Recipes", "Favorites", etc.
            Navigator.pushNamed(context, CategoryRecipesScreen.routeName, arguments: suggestion.text);
        }
        break;
        
      case SuggestionType.brand:
        // Navigate to category recipes screen for cuisine types
        Navigator.pushNamed(
          context,
          CategoryRecipesScreen.routeName,
          arguments: suggestion.text,
        );
        break;
      default:
        // Handle any future suggestion types
        Navigator.pushNamed(context, CategoryRecipesScreen.routeName, arguments: suggestion.text);
        break;
    }
    
    // Hide keyboard
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Form(
          child: TextFormField(
            controller: _searchController,
            focusNode: _focusNode,
            onChanged: (value) {
              _updateSuggestions(value);
              if (widget.onSearch != null) {
                widget.onSearch!(value);
              }
            },
            onFieldSubmitted: (value) {
              if (value.isNotEmpty) {
                // Navigate to category recipes screen when user submits search
                Navigator.pushNamed(context, CategoryRecipesScreen.routeName, arguments: value);
              }
            },
            decoration: InputDecoration(
              filled: true,
              fillColor: kSecondaryColor.withOpacity(0.1),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              border: searchOutlineInputBorder,
              focusedBorder: searchOutlineInputBorder,
              enabledBorder: searchOutlineInputBorder,
              hintText: "Search Recipe",
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        _updateSuggestions('');
                        if (widget.onSearch != null) {
                          widget.onSearch!('');
                        }
                      },
                    )
                  : null,
            ),
          ),
        ),
        if (_showSuggestions) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  spreadRadius: 1,
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return ListTile(
                    title: Text(suggestion.text),
                    dense: true,
                    leading: Icon(_getIconForSuggestionType(suggestion.type)),
                    onTap: () => _onSuggestionSelected(context, suggestion),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
  
  IconData _getIconForSuggestionType(SuggestionType type) {
    switch (type) {
      case SuggestionType.category:
        return Icons.menu_book; // Cookbook/recipe book for categories
      case SuggestionType.brand:
        return Icons.brunch_dining; // Food-related icon for cuisines/brands
      default:
        return Icons.search; // Default icon if type is not handled
    }
  }
}

// Suggestion data model
enum SuggestionType {
  category,
  brand,
}

class SearchSuggestion {
  final String text;
  final SuggestionType type;
  
  SearchSuggestion({
    required this.text,
    required this.type,
  });
}

const searchOutlineInputBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(12)),
  borderSide: BorderSide.none,
);