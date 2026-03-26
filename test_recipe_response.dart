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
      "maxOutputTokens": 2048,
    }
  };
  
  print('Testing recipe generation with gemini-2.5-flash...\n');
  
  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    
    print('Status Code: ${response.statusCode}\n');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      
      // Extract text from response
      final candidates = data['candidates'];
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates[0]['content'];
        final parts = content['parts'];
        final text = parts[0]['text'];
        
        print('=== RAW RESPONSE TEXT ===');
        print(text);
        print('\n=== END RAW RESPONSE ===\n');
        
        // Try to parse as JSON
        print('=== ATTEMPTING JSON PARSE ===');
        try {
          // Check if response is wrapped in markdown code blocks
          String cleanText = text.toString().trim();
          
          if (cleanText.startsWith('```json')) {
            print('⚠️  Response wrapped in markdown code block!');
            cleanText = cleanText.substring(7); // Remove ```json
          } else if (cleanText.startsWith('```')) {
            print('⚠️  Response wrapped in code block!');
            cleanText = cleanText.substring(3); // Remove ```
          }
          
          if (cleanText.endsWith('```')) {
            cleanText = cleanText.substring(0, cleanText.length - 3); // Remove ```
          }
          
          cleanText = cleanText.trim();
          
          print('Cleaned text (first 200 chars):');
          print(cleanText.substring(0, cleanText.length > 200 ? 200 : cleanText.length));
          
          final recipeJson = jsonDecode(cleanText);
          print('\n✅ JSON PARSED SUCCESSFULLY!');
          print('Recipe Name: ${recipeJson['name']}');
          print('Cuisine: ${recipeJson['cuisine']}');
          print('Ingredients count: ${recipeJson['ingredients']?.length}');
          
        } catch (e) {
          print('❌ JSON PARSE ERROR: $e');
          print('\nShowing raw text character by character (first 100 chars):');
          final rawChars = text.toString().substring(0, text.toString().length > 100 ? 100 : text.toString().length);
          for (int i = 0; i < rawChars.length; i++) {
            print('[$i]: "${rawChars[i]}" (${rawChars.codeUnitAt(i)})');
          }
        }
      }
    } else {
      print('❌ Error: ${response.statusCode}');
      print('Response: ${response.body}');
    }
  } catch (e) {
    print('❌ Error: $e');
  }
}
