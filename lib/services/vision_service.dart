import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class VisionService {
  Future<List<String>> analyzeImage(File imageFile) async {
    try {
      // Check internet connectivity
      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        throw Exception('No internet connection available');
      }

      // Validate image file
      if (!await imageFile.exists()) {
        throw Exception('Image file does not exist');
      }

      // Check file size
      final fileSize = await imageFile.length();
      if (fileSize > 4 * 1024 * 1024) { // 4MB limit
        throw Exception('Image file too large. Please use an image under 4MB');
      }

      // Read image file as bytes and convert to base64
      final List<int> imageBytes = await imageFile.readAsBytes();
      final String base64Image = base64Encode(imageBytes);

      // Prepare the request body
      final Map<String, dynamic> requestBody = {
        'requests': [
          {
            'image': {
              'content': base64Image,
            },
            'features': [
              {
                'type': 'LABEL_DETECTION',
                'maxResults': 20,
              }
            ]
          }
        ]
      };

      // Make API request
      final response = await http.post(
        Uri.parse(ApiConfig.visionApiUrl),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () => throw Exception('Request timed out'),
      );

      if (response.statusCode != 200) {
        print('Vision API Error: ${response.body}'); // For debugging
        throw Exception('Failed to analyze image: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);
      
      if (data['responses']?.isEmpty ?? true) {
        throw Exception('No response from Vision API');
      }

      final List<String> ingredients = [];
      final annotations = data['responses'][0]['labelAnnotations'];
      
      if (annotations == null || annotations.isEmpty) {
        return ingredients;
      }

      for (var label in annotations) {
        if (label['description'] != null && 
            label['score'] != null &&
            label['score'] > 0.6 && // Slightly lower threshold for more results
            _isLikelyFoodItem(label['description']) &&
            !ingredients.contains(label['description'])) {
          ingredients.add(label['description'].toString().toLowerCase());
        }
      }

      return ingredients;
    } catch (e) {
      print('Error in analyzeImage: $e'); // For debugging
      throw Exception('Error analyzing image: $e');
    }
  }

  bool _isLikelyFoodItem(String item) {
    // Common food-related keywords
    final foodKeywords = [
      'food', 'ingredient', 'vegetable', 'fruit', 'meat', 'dish', 'cuisine',
      'spice', 'herb', 'grain', 'meal', 'snack', 'dessert', 'beverage',
      'produce', 'dairy', 'protein', 'bread', 'sauce', 'soup'
    ];
    
    item = item.toLowerCase();
    return foodKeywords.any((keyword) => item.contains(keyword)) ||
           !item.contains(' '); // Single words are likely ingredients
  }
}
