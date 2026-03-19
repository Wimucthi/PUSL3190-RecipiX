import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/recipe_model.dart';

class RecipeService {
  RecipeService() {
    _initializeRateLimiting();
  }
  
  // Initialize rate limiting from persistent storage
  Future<void> _initializeRateLimiting() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Load last request time
      final lastRequestMillis = prefs.getInt(_lastRequestKey);
      if (lastRequestMillis != null) {
        _lastRequestTime = DateTime.fromMillisecondsSinceEpoch(lastRequestMillis);
        print('Loaded last request time: $_lastRequestTime');
      }
      
      // Check if we need to reset daily counter
      final lastResetDate = prefs.getString(_lastResetDateKey);
      final today = DateTime.now().toIso8601String().split('T')[0];
      
      if (lastResetDate == today) {
        _requestCountToday = prefs.getInt(_requestCountKey) ?? 0;
      } else {
        // New day, reset counter
        _requestCountToday = 0;
        await prefs.setInt(_requestCountKey, 0);
        await prefs.setString(_lastResetDateKey, today);
      }
      
      print('Request count today: $_requestCountToday/$_maxRequestsPerDay');
    } catch (e) {
      print('Error initializing rate limiting: $e');
    }
  }
  
  // Save request timestamp to persistent storage
  Future<void> _saveRequestTime(DateTime time) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_lastRequestKey, time.millisecondsSinceEpoch);
      
      // Increment daily counter
      _requestCountToday++;
      await prefs.setInt(_requestCountKey, _requestCountToday);
      
      // Update last reset date
      final today = DateTime.now().toIso8601String().split('T')[0];
      await prefs.setString(_lastResetDateKey, today);
      
      print('Saved request time: $time (Count: $_requestCountToday/$_maxRequestsPerDay)');
    } catch (e) {
      print('Error saving request time: $e');
    }
  }
  
  // Enhanced rate limiting protection with persistent storage
  static DateTime? _lastRequestTime;
  static const Duration _minRequestInterval = Duration(seconds: 20); // Increased to 20 seconds for Gemini free tier safety
  static int _consecutiveErrors = 0;
  static const int _maxRetries = 1; // Single retry to avoid rapid attempts
  static const String _lastRequestKey = 'gemini_last_request_time';
  static const String _requestCountKey = 'gemini_request_count_today';
  static const String _lastResetDateKey = 'gemini_last_reset_date';
  static const int _maxRequestsPerDay = 1400; // Conservative limit (free tier is 1500/day)
  static int _requestCountToday = 0;
  
  // Recipe cache to avoid repeated API calls
  static final Map<String, Recipe> _recipeCache = {};
  static const Duration _cacheExpiration = Duration(hours: 1);
  static final Map<String, DateTime> _cacheTimestamps = {};

  // Test function to verify Gemini API
  Future<bool> testGeminiConnection() async {
    try {
      if (!ApiConfig.isGeminiKeyConfigured) {
        throw Exception('Gemini API key is not configured. Please check your .env file and ensure GEMINI_API_KEY is set.');
      }

      // Initialize rate limiting if not done yet
      await _initializeRateLimiting();
      
      // CRITICAL FIX: Apply rate limiting before test connection
      // This prevents users from spamming the test button and causing 429 errors
      await _applyRateLimit();

      print('Testing Gemini connection...');
      final response = await _sendRequest('Respond with the word "connected" if you can read this message.');
      
      final responseText = _extractTextFromResponse(response);
      print('Gemini response: $responseText');

      if (responseText.isEmpty) {
        throw Exception('Empty response from Gemini API');
      }

      if (!responseText.toLowerCase().contains('connected')) {
        throw Exception('Unexpected response from Gemini API');
      }

      print('Gemini API connection test successful!');
      return true;
    } catch (e) {
      print('Connection Test Error: $e');
      throw Exception('Failed to connect to Gemini API: $e');
    }
  }

  Future<Recipe> generateRecipe(List<String> ingredients, String cuisine) async {
    try {
      // Initialize if not done yet
      await _initializeRateLimiting();
      
      // Check daily request limit
      if (_requestCountToday >= _maxRequestsPerDay) {
        throw Exception(
          'Daily request limit reached ($_maxRequestsPerDay requests). '
          'Please try again tomorrow. This protects your free tier quota.'
        );
      }
      
      // Check cache first to avoid unnecessary API calls
      final cacheKey = _getCacheKey(ingredients, cuisine);
      if (_recipeCache.containsKey(cacheKey)) {
        final cacheTime = _cacheTimestamps[cacheKey];
        if (cacheTime != null && DateTime.now().difference(cacheTime) < _cacheExpiration) {
          print('Returning cached recipe for: $cacheKey');
          return _recipeCache[cacheKey]!;
        } else {
          // Cache expired, remove it
          _recipeCache.remove(cacheKey);
          _cacheTimestamps.remove(cacheKey);
        }
      }
      
      // Apply rate limiting - wait if requests are too frequent
      await _applyRateLimit();

      final prompt = _buildPrompt(ingredients, cuisine);
      
      print('Generating recipe with prompt: $prompt');
      final response = await _sendRequest(prompt);

      final responseText = _extractTextFromResponse(response);
      print('Gemini response: $responseText');

      if (responseText.isEmpty) {
        throw Exception('Failed to generate recipe: Empty response from Gemini');
      }

      try {
        final recipeData = jsonDecode(responseText);
        final recipe = Recipe.fromJson(recipeData);
        
        // Cache the recipe
        _recipeCache[cacheKey] = recipe;
        _cacheTimestamps[cacheKey] = DateTime.now();
        print('Recipe cached for: $cacheKey');
        
        return recipe;
      } catch (e) {
        // If JSON parsing fails, try to extract JSON from the text
        final jsonMatch = RegExp(r'{[\s\S]*}').firstMatch(responseText);
        if (jsonMatch != null) {
          final jsonStr = jsonMatch.group(0);
          if (jsonStr != null) {
            final recipeData = jsonDecode(jsonStr);
            final recipe = Recipe.fromJson(recipeData);
            
            // Cache the recipe
            _recipeCache[cacheKey] = recipe;
            _cacheTimestamps[cacheKey] = DateTime.now();
            print('Recipe cached for: $cacheKey');
            
            return recipe;
          }
        }
        throw Exception('Error parsing recipe data. Response was not in JSON format.');
      }
    } catch (e) {
      print('Error generating recipe: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _sendRequest(String prompt, {int retryCount = 0}) async {
    // Using the correct URL from Google AI Studio example
    final url = ApiConfig.geminiGenerateContentUrl;
    
    // Debug output to verify URL
    print('Requesting Gemini API at URL: $url (Attempt ${retryCount + 1}/$_maxRetries)');
    
    final payload = {
      "contents": [
        {
          "parts": [
            {
              "text": prompt
            }
          ]
        }
      ],
      "generationConfig": {
        "temperature": 0.7,
        "topK": 40,
        "topP": 0.95,
        "maxOutputTokens": 8192, // Increased for Gemini 2.5 which uses extended thinking
        "responseMimeType": "application/json", // Force JSON output without markdown wrapping
      }
    };

    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(payload),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Request timed out after 30 seconds');
        },
      );

      if (response.statusCode == 200) {
        // Success - reset error counter and save timestamp
        _consecutiveErrors = 0;
        _lastRequestTime = DateTime.now();
        await _saveRequestTime(_lastRequestTime!);
        return jsonDecode(response.body);
      } else if (response.statusCode == 429) {
        // Rate limit error - DO NOT retry immediately
        _consecutiveErrors++;
        
        // Save the failed request time to enforce cooling period
        _lastRequestTime = DateTime.now();
        await _saveRequestTime(_lastRequestTime!);
        
        // Parse retry-after header if available
        final retryAfter = response.headers['retry-after'];
        final waitTime = retryAfter != null ? int.tryParse(retryAfter) ?? 60 : 60;
        
        throw Exception(
          'Rate Limit Exceeded: Too many requests to Gemini API.\n'
          'Please wait at least $waitTime seconds before trying again.\n'
          'The free tier has strict limits: 15 requests/minute, 1500/day.\n'
          'Tip: Wait 2-3 minutes between requests for safety.'
        );
      } else if (response.statusCode == 503 || response.statusCode == 500) {
        // Server error - retry with backoff
        if (retryCount < _maxRetries) {
          final waitSeconds = _calculateBackoffDelay(retryCount);
          print('Server error (${response.statusCode}). Retrying in $waitSeconds seconds...');
          
          await Future.delayed(Duration(seconds: waitSeconds));
          return await _sendRequest(prompt, retryCount: retryCount + 1);
        } else {
          throw Exception('Gemini API server error: ${response.statusCode} - ${response.reasonPhrase}');
        }
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        throw Exception('API Error: ${response.statusCode} - ${response.reasonPhrase}');
      }
    } on TimeoutException catch (e) {
      if (retryCount < _maxRetries) {
        print('Request timeout. Retrying...');
        await Future.delayed(Duration(seconds: 2));
        return await _sendRequest(prompt, retryCount: retryCount + 1);
      }
      throw Exception('Request timeout: ${e.message}');
    } catch (e) {
      print('HTTP Request Error: $e');
      rethrow;
    }
  }
  
  // Calculate exponential backoff delay
  int _calculateBackoffDelay(int retryCount) {
    // Exponential backoff: 15, 30, 60 seconds (very conservative for free tier)
    return (15 * (retryCount + 1)).clamp(15, 60);
  }
  
  // Get request count statistics
  Future<Map<String, dynamic>> getRequestStats() async {
    await _initializeRateLimiting();
    return {
      'requestsToday': _requestCountToday,
      'maxRequestsPerDay': _maxRequestsPerDay,
      'remainingToday': _maxRequestsPerDay - _requestCountToday,
      'lastRequestTime': _lastRequestTime?.toIso8601String(),
    };
  }
  
  // Generate cache key from ingredients and cuisine
  String _getCacheKey(List<String> ingredients, String cuisine) {
    final sortedIngredients = List<String>.from(ingredients)..sort();
    return '${cuisine}_${sortedIngredients.join('_')}'.toLowerCase();
  }
  
  // Get time until next request is allowed
  Duration getTimeUntilNextRequest() {
    if (_lastRequestTime == null) {
      return Duration.zero;
    }
    final timeSinceLastRequest = DateTime.now().difference(_lastRequestTime!);
    if (timeSinceLastRequest >= _minRequestInterval) {
      return Duration.zero;
    }
    return _minRequestInterval - timeSinceLastRequest;
  }
  
  // Clear recipe cache
  void clearCache() {
    _recipeCache.clear();
    _cacheTimestamps.clear();
    print('Recipe cache cleared');
  }
  
  // Apply rate limiting between requests
  Future<void> _applyRateLimit() async {
    if (_lastRequestTime != null) {
      final timeSinceLastRequest = DateTime.now().difference(_lastRequestTime!);
      
      if (timeSinceLastRequest < _minRequestInterval) {
        final waitTime = _minRequestInterval - timeSinceLastRequest;
        print('Rate limiting: Waiting ${waitTime.inSeconds}s before next request...');
        
        // Throw an error instead of silently waiting to give user feedback
        throw Exception(
          'Please wait ${waitTime.inSeconds} more seconds before making another request. '
          'This prevents hitting the API rate limit.'
        );
      }
    }
    
    // Add extra delay if there were recent errors (more aggressive)
    if (_consecutiveErrors > 0) {
      final penaltySeconds = _consecutiveErrors * 10; // Increased from 5 to 10
      throw Exception(
        'Recent errors detected. Please wait $penaltySeconds seconds before trying again. '
        'This helps prevent further rate limit issues.'
      );
    }
  }

  String _extractTextFromResponse(Map<String, dynamic> response) {
    try {
      // Extract the text from the Gemini API response
      // Debug the response structure
      print('Response structure: ${jsonEncode(response)}');
      
      final candidates = response['candidates'];
      if (candidates == null || candidates.isEmpty) {
        throw Exception('No response candidates from API');
      }
      
      final content = candidates[0]['content'];
      if (content == null) {
        throw Exception('No content in response');
      }
      
      final parts = content['parts'];
      if (parts == null || parts.isEmpty) {
        throw Exception('No parts in content');
      }
      
      if (parts[0]['text'] is String) {
        return parts[0]['text'];
      } else if (parts[0]['text'] is Map) {
        // If text is a Map, convert it to a JSON string
        return jsonEncode(parts[0]['text']);
      } else {
        throw Exception('Unexpected type for text in response');
      }
    } catch (e) {
      print('Error extracting text from response: $e');
      print('Response structure: $response');
      return '';
    }
  }

  String _buildPrompt(List<String> ingredients, String cuisine) {
    final basePrompt = '''
You are a professional chef. Create a detailed recipe using the following ingredients: ${ingredients.join(', ')}.
${cuisine != 'All' ? 'The recipe should be in $cuisine cuisine style.' : ''}

Respond with a JSON object in the following format:
{
  "name": "Recipe Name",
  "cuisine": "${cuisine != 'All' ? cuisine : 'International'}",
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

    return basePrompt;
  }
}