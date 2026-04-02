import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConfig {
  // Google Cloud Vision API
  static String get googleCloudVisionApiKey => dotenv.env['GOOGLE_CLOUD_VISION_API_KEY'] ?? '';
  static const String googleCloudVisionEndpoint = 
      'https://vision.googleapis.com/v1/images:annotate';

  // Gemini API
  static String get geminiApiKey => dotenv.env['GEMINI_API_KEY'] ?? '';
  static const String geminiModel = 'gemini-pro';
  
  // Updated URL to match the correct Gemini API endpoint structure from Google AI Studio
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com';
  
  // Get the complete Gemini generateContent endpoint
  // Using v1beta which is the production endpoint for Gemini API
  // Using gemini-2.5-flash which is the latest fast model available in 2026
  // Note: gemini-1.5-flash was deprecated, use 2.5-flash or gemini-flash-latest
  static String get geminiGenerateContentUrl => 
      '$geminiBaseUrl/v1beta/models/gemini-2.5-flash:generateContent?key=$geminiApiKey';

  // Get the full Vision API URL with key
  static String get visionApiUrl => '$googleCloudVisionEndpoint?key=$googleCloudVisionApiKey';

  // Validate API keys are present
  static bool get isGeminiKeyConfigured => geminiApiKey.isNotEmpty;
}