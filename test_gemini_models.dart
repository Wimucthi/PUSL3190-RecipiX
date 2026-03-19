import 'dart:convert';
import 'package:http/http.dart' as http;

void main() async {
  // Your Gemini API key
  final apiKey = 'AIzaSyAW4KuqlUnYkJ6jpssDuM0-I_UmHG2TPoI';
  
  print('=== Testing Gemini API Key ===\n');
  
  // Test 1: List all available models
  print('1. Listing available models...');
  final listUrl = 'https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey';
  
  try {
    final listResponse = await http.get(Uri.parse(listUrl));
    print('Status Code: ${listResponse.statusCode}');
    
    if (listResponse.statusCode == 200) {
      final data = jsonDecode(listResponse.body);
      print('\n✅ Available Models:');
      if (data['models'] != null) {
        for (var model in data['models']) {
          final name = model['name'];
          final supportedMethods = model['supportedGenerationMethods'];
          print('  - $name');
          print('    Methods: $supportedMethods');
        }
      }
    } else {
      print('❌ Error listing models: ${listResponse.statusCode}');
      print('Response: ${listResponse.body}');
    }
  } catch (e) {
    print('❌ Error: $e');
  }
  
  print('\n2. Testing generateContent with gemini-2.5-flash...');
  
  // Test 2: Try the current model (updated to 2.5-flash)
  final generateUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey';
  
  final payload = {
    "contents": [
      {
        "parts": [
          {"text": "Say 'Hello'"}
        ]
      }
    ]
  };
  
  try {
    final response = await http.post(
      Uri.parse(generateUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    
    print('Status Code: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      print('✅ Success! Model works correctly.');
      print('Response: ${response.body}');
    } else {
      print('❌ Error: ${response.statusCode}');
      print('Response: ${response.body}');
    }
  } catch (e) {
    print('❌ Error: $e');
  }
  
  print('\n3. Testing with v1 endpoint...');
  
  // Test 3: Try v1 endpoint with 2.5-flash
  final v1Url = 'https://generativelanguage.googleapis.com/v1/models/gemini-2.5-flash:generateContent?key=$apiKey';
  
  try {
    final response = await http.post(
      Uri.parse(v1Url),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(payload),
    );
    
    print('Status Code: ${response.statusCode}');
    
    if (response.statusCode == 200) {
      print('✅ Success! v1 endpoint works.');
    } else {
      print('❌ Error: ${response.statusCode}');
      print('Response: ${response.body}');
    }
  } catch (e) {
    print('❌ Error: $e');
  }
  
  print('\n=== Test Complete ===');
}
