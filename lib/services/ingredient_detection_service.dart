import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:google_mlkit_image_labeling/google_mlkit_image_labeling.dart';
import '../models/ar_models.dart';

class IngredientDetectionService extends ChangeNotifier {
  bool _isScanning = false;
  List<DetectedIngredient> _detectedIngredients = [];
  Timer? _simulationTimer;
  ImageLabeler? _imageLabeler;
  bool _isProcessingFrame = false;
  DateTime? _lastProcessTime;
  static const Duration _frameProcessInterval = Duration(milliseconds: 500);
  
  bool get isScanning => _isScanning;
  List<DetectedIngredient> get detectedIngredients => _detectedIngredients;
  bool get isMLKitAvailable => _imageLabeler != null;
  
  // Simulated ingredient database with emojis
  final List<Map<String, String>> _ingredientDatabase = [
    {'name': 'Tomato', 'emoji': '🍅'},
    {'name': 'Onion', 'emoji': '🧅'},
    {'name': 'Garlic', 'emoji': '🧄'},
    {'name': 'Carrot', 'emoji': '🥕'},
    {'name': 'Potato', 'emoji': '🥔'},
    {'name': 'Broccoli', 'emoji': '🥦'},
    {'name': 'Chicken', 'emoji': '🍗'},
    {'name': 'Egg', 'emoji': '🥚'},
    {'name': 'Cheese', 'emoji': '🧀'},
    {'name': 'Milk', 'emoji': '🥛'},
    {'name': 'Bread', 'emoji': '🍞'},
    {'name': 'Rice', 'emoji': '🍚'},
    {'name': 'Pasta', 'emoji': '🍝'},
    {'name': 'Mushroom', 'emoji': '🍄'},
    {'name': 'Bell Pepper', 'emoji': '🫑'},
    {'name': 'Avocado', 'emoji': '🥑'},
    {'name': 'Lemon', 'emoji': '🍋'},
    {'name': 'Apple', 'emoji': '🍎'},
    {'name': 'Banana', 'emoji': '🍌'},
    {'name': 'Spinach', 'emoji': '🥬'},
  ];
  
  Future<void> startScanning({bool useMLKit = true}) async {
    _isScanning = true;
    
    if (useMLKit) {
      await _initializeMLKit();
    }
    
    // Fallback to simulation if ML Kit fails to initialize
    if (_imageLabeler == null) {
      print('ML Kit not available, using simulation');
      _startSimulation();
    }
    
    notifyListeners();
  }
  
  Future<void> _initializeMLKit() async {
    try {
      final options = ImageLabelerOptions(
        confidenceThreshold: 0.5, // 50% confidence threshold
      );
      _imageLabeler = ImageLabeler(options: options);
      print('ML Kit Image Labeler initialized successfully');
    } catch (e) {
      print('Error initializing ML Kit: $e');
      _imageLabeler = null;
    }
  }
  
  void pauseScanning() {
    _isScanning = false;
    _simulationTimer?.cancel();
    notifyListeners();
  }
  
  void clearDetections() {
    _detectedIngredients.clear();
    notifyListeners();
  }
  
  void _startSimulation() {
    // Simulate ingredient detection every 2-3 seconds
    _simulationTimer?.cancel();
    _simulationTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (_isScanning && _detectedIngredients.length < 10) {
        _simulateDetection();
      }
    });
  }
  
  void _simulateDetection() {
    final random = Random();
    
    // Pick a random ingredient that hasn't been detected yet
    final availableIngredients = _ingredientDatabase.where((ingredient) {
      return !_detectedIngredients.any((detected) => detected.name == ingredient['name']);
    }).toList();
    
    if (availableIngredients.isEmpty) return;
    
    final selectedIngredient = availableIngredients[random.nextInt(availableIngredients.length)];
    final confidence = 0.6 + random.nextDouble() * 0.35; // 60-95% confidence
    
    _detectedIngredients.add(DetectedIngredient(
      name: selectedIngredient['name']!,
      confidence: confidence,
      emoji: selectedIngredient['emoji']!,
    ));
    
    // Sort by confidence (highest first)
    _detectedIngredients.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    notifyListeners();
  }
  
  // Process camera frame for real-time ingredient detection
  Future<void> processFrame(CameraImage image) async {
    if (!_isScanning || _isProcessingFrame || _imageLabeler == null) {
      return;
    }
    
    // Throttle frame processing to avoid overwhelming the device
    if (_lastProcessTime != null) {
      final timeSinceLastProcess = DateTime.now().difference(_lastProcessTime!);
      if (timeSinceLastProcess < _frameProcessInterval) {
        return;
      }
    }
    
    _isProcessingFrame = true;
    _lastProcessTime = DateTime.now();
    
    try {
      final inputImage = _convertCameraImage(image);
      if (inputImage != null) {
        final labels = await _imageLabeler!.processImage(inputImage);
        _processLabels(labels);
      }
    } catch (e) {
      print('Error processing frame: $e');
    } finally {
      _isProcessingFrame = false;
    }
  }
  
  // Convert CameraImage to InputImage for ML Kit
  InputImage? _convertCameraImage(CameraImage image) {
    try {
      final WriteBuffer allBytes = WriteBuffer();
      for (final Plane plane in image.planes) {
        allBytes.putUint8List(plane.bytes);
      }
      final bytes = allBytes.done().buffer.asUint8List();
      
      final imageRotation = InputImageRotation.rotation0deg;
      final inputImageFormat = InputImageFormat.nv21;
      
      final inputImageData = InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: imageRotation,
        format: inputImageFormat,
        bytesPerRow: image.planes[0].bytesPerRow,
      );
      
      return InputImage.fromBytes(
        bytes: bytes,
        metadata: inputImageData,
      );
    } catch (e) {
      print('Error converting camera image: $e');
      return null;
    }
  }
  
  // Process ML Kit labels and map to ingredients
  void _processLabels(List<ImageLabel> labels) {
    for (final label in labels) {
      final ingredientName = _mapLabelToIngredient(label.label);
      if (ingredientName != null) {
        // Check if ingredient already detected
        final existingIndex = _detectedIngredients.indexWhere(
          (d) => d.name.toLowerCase() == ingredientName.toLowerCase(),
        );
        
        if (existingIndex == -1) {
          // New ingredient detected
          _detectedIngredients.add(
            DetectedIngredient(
              name: ingredientName,
              confidence: label.confidence,
              emoji: _getEmojiForIngredient(ingredientName),
            ),
          );
        } else {
          // Update confidence if higher
          if (label.confidence > _detectedIngredients[existingIndex].confidence) {
            _detectedIngredients[existingIndex] = DetectedIngredient(
              name: ingredientName,
              confidence: label.confidence,
              emoji: _getEmojiForIngredient(ingredientName),
            );
          }
        }
      }
    }
    
    // Sort by confidence (highest first)
    _detectedIngredients.sort((a, b) => b.confidence.compareTo(a.confidence));
    
    // Limit to top 15 ingredients
    if (_detectedIngredients.length > 15) {
      _detectedIngredients = _detectedIngredients.take(15).toList();
    }
    
    notifyListeners();
  }
  
  // Map ML Kit label to ingredient name
  String? _mapLabelToIngredient(String label) {
    final labelLower = label.toLowerCase();
    
    // Direct ingredient matches
    final ingredientMap = {
      'tomato': 'Tomato',
      'onion': 'Onion',
      'garlic': 'Garlic',
      'carrot': 'Carrot',
      'potato': 'Potato',
      'broccoli': 'Broccoli',
      'chicken': 'Chicken',
      'egg': 'Egg',
      'cheese': 'Cheese',
      'milk': 'Milk',
      'bread': 'Bread',
      'rice': 'Rice',
      'pasta': 'Pasta',
      'mushroom': 'Mushroom',
      'pepper': 'Bell Pepper',
      'bell pepper': 'Bell Pepper',
      'avocado': 'Avocado',
      'lemon': 'Lemon',
      'lime': 'Lime',
      'apple': 'Apple',
      'banana': 'Banana',
      'spinach': 'Spinach',
      'lettuce': 'Lettuce',
      'cucumber': 'Cucumber',
      'meat': 'Meat',
      'beef': 'Beef',
      'pork': 'Pork',
      'fish': 'Fish',
      'salmon': 'Salmon',
      'shrimp': 'Shrimp',
      'corn': 'Corn',
      'peas': 'Peas',
      'beans': 'Beans',
      'eggplant': 'Eggplant',
      'zucchini': 'Zucchini',
      'cabbage': 'Cabbage',
      'cauliflower': 'Cauliflower',
      'celery': 'Celery',
      'ginger': 'Ginger',
      'chili': 'Chili',
      'basil': 'Basil',
      'parsley': 'Parsley',
      'cilantro': 'Cilantro',
      'mint': 'Mint',
    };
    
    // Check for direct match
    for (final entry in ingredientMap.entries) {
      if (labelLower.contains(entry.key)) {
        return entry.value;
      }
    }
    
    // Check for food-related categories that might indicate ingredients
    final foodCategories = ['vegetable', 'fruit', 'produce', 'food', 'ingredient'];
    for (final category in foodCategories) {
      if (labelLower == category) {
        return null; // Too generic, skip
      }
    }
    
    return null;
  }
  
  // Get emoji for ingredient
  String _getEmojiForIngredient(String ingredient) {
    final emojiMap = {
      'Tomato': '🍅',
      'Onion': '🧅',
      'Garlic': '🧄',
      'Carrot': '🥕',
      'Potato': '🥔',
      'Broccoli': '🥦',
      'Chicken': '🍗',
      'Egg': '🥚',
      'Cheese': '🧀',
      'Milk': '🥛',
      'Bread': '🍞',
      'Rice': '🍚',
      'Pasta': '🍝',
      'Mushroom': '🍄',
      'Bell Pepper': '🫑',
      'Avocado': '🥑',
      'Lemon': '🍋',
      'Lime': '🍋',
      'Apple': '🍎',
      'Banana': '🍌',
      'Spinach': '🥬',
      'Lettuce': '🥬',
      'Cucumber': '🥒',
      'Meat': '🥩',
      'Beef': '🥩',
      'Pork': '🥓',
      'Fish': '🐟',
      'Salmon': '🐟',
      'Shrimp': '🦐',
      'Corn': '🌽',
      'Peas': '🫛',
      'Beans': '🫘',
      'Eggplant': '🍆',
      'Zucchini': '🥒',
      'Cabbage': '🥬',
      'Cauliflower': '🥦',
      'Celery': '🥬',
      'Ginger': '🫚',
      'Chili': '🌶️',
      'Basil': '🌿',
      'Parsley': '🌿',
      'Cilantro': '🌿',
      'Mint': '🌿',
    };
    
    return emojiMap[ingredient] ?? '🍽️';
  }
  
  @override
  void dispose() {
    _simulationTimer?.cancel();
    _imageLabeler?.close();
    super.dispose();
  }
  
  // Method for real ML Kit integration (currently simulated)
  // To integrate real ML Kit, replace _simulateDetection with actual ML processing
  /* 
  Future<void> processFrame(CameraImage image) async {
    // Real ML Kit implementation would go here
    // Example:
    // final inputImage = InputImage.fromBytes(...);
    // final labels = await _imageLabeler.processImage(inputImage);
    // Process labels and update _detectedIngredients
  }
  */
}
