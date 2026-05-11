import 'package:flutter/material.dart';
import 'dart:io';
import '../../services/vision_service.dart';

class IngrecogScreen extends StatefulWidget {
  static String routeName = "/ingrecog";

  const IngrecogScreen({Key? key}) : super(key: key);

  @override
  State<IngrecogScreen> createState() => _IngrecogScreenState();
}

class _IngrecogScreenState extends State<IngrecogScreen> {
  final VisionService _visionService = VisionService();
  List<String> _recognizedIngredients = [];
  Set<String> _savedIngredients = {};  // Track saved ingredients
  bool _isAnalyzing = false;
  List<File> _images = [];
  int _currentImageIndex = 0;
  bool _allImagesAnalyzed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is List<File>) {
      setState(() {
        _images = args;
      });
      if (_images.isNotEmpty) {
        _analyzeCurrentImage();
      }
    }
  }

  Future<void> _analyzeCurrentImage() async {
    if (_currentImageIndex >= _images.length) {
      setState(() {
        _allImagesAnalyzed = true;
      });
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _recognizedIngredients = []; // Clear previous ingredients for new image
    });

    try {
      final ingredients = await _visionService.analyzeImage(_images[_currentImageIndex]);
      setState(() {
        _recognizedIngredients = ingredients;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error analyzing image: $e')),
      );
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  void _nextImage() {
    if (_currentImageIndex < _images.length - 1) {
      setState(() {
        _currentImageIndex++;
      });
      _analyzeCurrentImage();
    }
  }

  void _saveIngredient(String ingredient) {
    setState(() {
      _savedIngredients.add(ingredient);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$ingredient saved'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _removeIngredient(String ingredient) {
    setState(() {
      _recognizedIngredients.remove(ingredient);
      _savedIngredients.remove(ingredient);
    });
  }

  void _goToRecipeGeneration() {
    Navigator.pushNamed(
      context,
      '/recipify',
      arguments: _savedIngredients.toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ingredient Recognition'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_images.isNotEmpty)
              Container(
                height: 200,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        _images[_currentImageIndex],
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Image ${_currentImageIndex + 1}/${_images.length}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            if (_isAnalyzing)
              const Column(
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Analyzing image...'),
                ],
              )
            else if (_recognizedIngredients.isNotEmpty)
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Recognized Ingredients (${_recognizedIngredients.length}):',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (_savedIngredients.isNotEmpty)
                          Text(
                            'Saved: ${_savedIngredients.length}',
                            style: TextStyle(
                              fontSize: 16,
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: _recognizedIngredients.length,
                        itemBuilder: (context, index) {
                          final ingredient = _recognizedIngredients[index];
                          final isSaved = _savedIngredients.contains(ingredient);
                          
                          return Card(
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Theme.of(context).primaryColor,
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(color: Colors.white),
                                ),
                              ),
                              title: Text(ingredient),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: Icon(
                                      isSaved ? Icons.check_circle : Icons.save_outlined,
                                      color: isSaved ? Colors.green : null,
                                    ),
                                    onPressed: () {
                                      if (!isSaved) {
                                        _saveIngredient(ingredient);
                                      }
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _removeIngredient(ingredient),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              )
            else
              const Expanded(
                child: Center(
                  child: Text(
                    'No ingredients recognized yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            if (!_isAnalyzing)
              Container(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    if (!_allImagesAnalyzed)
                      ElevatedButton(
                        onPressed: _nextImage,
                        child: const Text('Analyze Next Image'),
                      ),
                    if (_savedIngredients.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: ElevatedButton.icon(
                          onPressed: _goToRecipeGeneration,
                          icon: const Icon(Icons.restaurant_menu),
                          label: const Text('Generate Recipes'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
                            backgroundColor: Theme.of(context).primaryColor,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
