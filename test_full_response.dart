import 'dart:convert';
import 'dart:io';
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
      "responseMimeType": "application/json", // Force JSON response
    }
  };
  
  print('Testing with responseMimeType: application/json...\n');
  
  try {
    final response = await http.post(
      Uri.parse(url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    
    print('Status Code: ${response.statusCode}\n');
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      
      // Save full response to file
      await File('response_full.json').writeAsString(jsonEncode(data));
      print('✅ Full API response saved to response_full.json\n');
      
      // Extract text from response
      final candidates = data['candidates'];
      if (candidates != null && candidates.isNotEmpty) {
        final content = candidates[0]['content'];
        final parts = content['parts'];
        final text = parts[0]['text'];
        
        print('Response length: ${text.toString().length} characters\n');
        
        // Save raw text to file
        await File('response_raw.txt').writeAsString(text.toString());
        print('✅ Raw response text saved to response_raw.txt\n');
        
        // Try to parse as JSON directly (since we used responseMimeType)
        print('=== ATTEMPTING DIRECT JSON PARSE ===');
        try {
          final recipeJson = jsonDecode(text.toString());
          print('\n✅ JSON PARSED SUCCESSFULLY!');
          print('Recipe Name: ${recipeJson['name']}');
          print('Cuisine: ${recipeJson['cuisine']}');
          print('Ingredients count: ${recipeJson['ingredients']?.length}');
          print('Instructions count: ${recipeJson['instructions']?.length}');
          
        } catch (e) {
          print('❌ Direct parse failed: $e');
          
          // Try cleaning markdown
          print('\n=== ATTEMPTING WITH MARKDOWN CLEANUP ===');
          String cleanText = text.toString().trim();
          
          if (cleanText.startsWith('```json')) {
            cleanText = cleanText.substring(7);
          } else if (cleanText.startsWith('```')) {
            cleanText = cleanText.substring(3);
          }
          
          if (cleanText.endsWith('```')) {
            cleanText = cleanText.substring(0, cleanText.length - 3);
          }
          
          cleanText = cleanText.trim();
          
          try {
            final recipeJson = jsonDecode(cleanText);
            print('✅ JSON PARSED AFTER CLEANUP!');
            print('Recipe Name: ${recipeJson['name']}');
            
          } catch (e2) {
            print('❌ Still failed: $e2');
            print('\nFirst 500 chars of cleaned text:');
            print(cleanText.substring(0, cleanText.length > 500 ? 500 : cleanText.length));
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
