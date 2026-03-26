import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  final apiKey = 'AIzaSyAW4KuqlUnYkJ6jpssDuM0-I_UmHG2TPoI';
  final url = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey';
  
  final prompt = '''
You are a professional chef. Create a detailed recipe using the following ingredients: rice, carrot, beans.
The recipe should be in Asian cuisine style.

Respond with a JSON object in the following format:
{
  "name": "Recipe Name",
  "cuisine": "Asian",
  "ingredients": [
    {
      "item": "ingredient name",
      "amount": "specific amount with unit"
    }
  ],
  "instructions": [
    "Step 1 description",
    "Step 2 description"
  ],
  "cookingTime": "XX minutes",
  "difficulty": "easy/medium/hard",
  "nutritionalInfo": {
    "calories": "XXX kcal",
    "protein": "XX g",
    "carbs": "XX g",
    "fat": "XX g",
    "servings": "X servings"
  }
}

Guidelines:
1. Use ONLY the provided ingredients, adding basic seasonings (salt, pepper, etc.) as needed
2. Make steps clear, detailed, and numbered
3. Provide realistic nutritional values based on ingredients
4. Give an appealing and descriptive recipe name
5. Ensure cooking time and difficulty are appropriate for the recipe
6. Include exact measurements for all ingredients
7. ONLY respond with valid JSON, no additional text
''';
  
  // NEW CONFIG - Fixed
  final payload = {
    "contents": [
      {
        "parts": [
          {"text": prompt}
        ]
      }
    ],
    "generationConfig": {
      "temperature": 0.7,
      "topK": 40,
      "topP": 0.95,
      "maxOutputTokens": 8192, // INCREASED from 2048
      "responseMimeType": "application/json", // FORCE JSON
    }
  };
  
  print('=== Testing FIXED Configuration ===\n');
  print('Model: gemini-2.5-flash');
  print('maxOutputTokens: 8192');
  print('responseMimeType: application/json\n');
  
  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    
    print('Status Code: ${response.statusCode}\n');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      
      // Check finish reason
      final finishReason = data['candidates'][0]['finishReason'];
      final usage = data['usageMetadata'];
      
      print('Finish Reason: $finishReason');
      print('Token Usage:');
      print('  - Prompt tokens: ${usage['promptTokenCount']}');
      print('  - Output tokens: ${usage['candidatesTokenCount']}');
      print('  - Thinking tokens: ${usage['thoughtsTokenCount']}');
      print('  - Total: ${usage['totalTokenCount']}\n');
      
      // Extract and parse JSON
      final text = data['candidates'][0]['content']['parts'][0]['text'];
      print('Response length: ${text.toString().length} characters\n');
      
      try {
        final recipeJson = jsonDecode(text.toString());
        
        print('✅✅✅ JSON PARSED SUCCESSFULLY! ✅✅✅\n');
        print('Recipe Details:');
        print('  - Name: ${recipeJson['name']}');
        print('  - Cuisine: ${recipeJson['cuisine']}');
        print('  - Cooking Time: ${recipeJson['cookingTime']}');
        print('  - Difficulty: ${recipeJson['difficulty']}');
        print('  - Ingredients: ${recipeJson['ingredients']?.length} items');
        print('  - Instructions: ${recipeJson['instructions']?.length} steps');
        
        if (finishReason == 'STOP') {
          print('\n✅ Response completed naturally (not truncated)');
        } else if (finishReason == 'MAX_TOKENS') {
          print('\n⚠️  Response truncated (hit token limit) - consider increasing further');
        }
        
        print('\n=== FIX VERIFIED - READY FOR PRODUCTION ===');
        
      } catch (e) {
        print('❌ JSON Parse Error: $e');
        print('\nFirst 500 chars of response:');
        print(text.toString().substring(0, text.toString().length > 500 ? 500 : text.toString().length));
      }
    } else {
      print('❌ API Error: ${response.statusCode}');
      print('Response: ${response.body}');
    }
  } catch (e) {
    print('❌ Error: $e');
  }
}
