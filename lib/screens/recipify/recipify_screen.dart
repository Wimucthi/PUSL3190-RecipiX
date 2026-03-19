import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../services/recipe_service.dart';
import '../../providers/recipe_provider.dart';

class RecipifyScreen extends StatefulWidget {
  static String routeName = "/recipify";

  const RecipifyScreen({Key? key}) : super(key: key);

  @override
  State<RecipifyScreen> createState() => _RecipifyScreenState();
}

class _RecipifyScreenState extends State<RecipifyScreen> {
  final RecipeService _recipeService = RecipeService();
  final Set<String> _ingredients = <String>{};  
  String _selectedCategory = 'All';
  final List<String> _categories = ['All', 'Asian', 'Italian', 'Japanese', 'European'];
  bool _isGenerating = false;
  final TextEditingController _ingredientController = TextEditingController();
  DateTime? _lastGenerationTime;
  static const Duration _minGenerationInterval = Duration(seconds: 20); // Match service rate limit (20s)
  Timer? _countdownTimer;
  int _secondsUntilNextRequest = 0;
  Map<String, dynamic>? _requestStats;
  
  @override
  void dispose() {
    _ingredientController.dispose();
    _countdownTimer?.cancel();
    super.dispose();
  }
  
  @override
  void initState() {
    super.initState();
    _updateCountdown();
    _loadRequestStats();
  }
  
  Future<void> _loadRequestStats() async {
    try {
      final stats = await _recipeService.getRequestStats();
      if (mounted) {
        setState(() {
          _requestStats = stats;
        });
      }
    } catch (e) {
      print('Error loading request stats: $e');
    }
  }
  
  void _updateCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        final timeUntilNext = _recipeService.getTimeUntilNextRequest();
        setState(() {
          _secondsUntilNextRequest = timeUntilNext.inSeconds;
        });
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Get ingredients passed from Ingrecog screen
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is List<String>) {
      setState(() {
        _ingredients.addAll(args);  // Set.addAll automatically handles duplicates
      });
    }
  }

  Future<void> generateRecipe() async {
    if (_ingredients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one ingredient')),
      );
      return;
    }
    
    // Debounce protection - prevent rapid consecutive requests
    if (_lastGenerationTime != null) {
      final timeSinceLastGeneration = DateTime.now().difference(_lastGenerationTime!);
      if (timeSinceLastGeneration < _minGenerationInterval) {
        final waitSeconds = (_minGenerationInterval - timeSinceLastGeneration).inSeconds;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '⏱️ Rate Limit Protection',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Please wait $waitSeconds more seconds before generating again'),
                const SizedBox(height: 4),
                const Text(
                  'This prevents API rate limit errors (429)',
                  style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                ),
              ],
            ),
            backgroundColor: Colors.orange.shade700,
            duration: const Duration(seconds: 5),
          ),
        );
        return;
      }
    }

    setState(() {
      _isGenerating = true;
    });
    
    _lastGenerationTime = DateTime.now();

    try {
      final recipe = await _recipeService.generateRecipe(
        _ingredients.toList(),
        _selectedCategory,
      );
      
      // Reload stats after successful generation
      await _loadRequestStats();
      
      // Save recipe to global provider for AR cooking access
      if (mounted) {
        context.read<RecipeProvider>().setLastGeneratedRecipe(recipe);
      }
      
      // Navigate to recipe details
      if (mounted) {
        Navigator.pushNamed(
          context,
          '/recipanl',
          arguments: recipe,
        );
      }
    } catch (e) {
      if (mounted) {
        final errorMessage = e.toString().replaceAll('Exception: ', '');
        
        // Determine if it's a rate limit error
        final isRateLimitError = errorMessage.contains('429') || 
                                  errorMessage.toLowerCase().contains('rate limit') ||
                                  errorMessage.toLowerCase().contains('too many requests');
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isRateLimitError ? '⚠️ Rate Limit Reached' : '❌ Error',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(errorMessage),
                if (isRateLimitError) ...[
                  const SizedBox(height: 8),
                  const Text(
                    '💡 Tip: Wait 1-2 minutes between requests',
                    style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
              ],
            ),
            backgroundColor: isRateLimitError ? Colors.orange.shade800 : Colors.red.shade800,
            duration: const Duration(seconds: 8),
            action: SnackBarAction(
              label: 'Dismiss',
              textColor: Colors.white,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
              },
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
        // Reload stats even on error
        await _loadRequestStats();
      }
    }
  }

  void _addIngredient(String ingredient) {
    if (ingredient.trim().isNotEmpty) {
      setState(() {
        _ingredients.add(ingredient.trim());
      });
      _ingredientController.clear();
    }
  }

  void _removeIngredient(String ingredient) {
    setState(() {
      _ingredients.remove(ingredient);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Generation'),
        actions: [
          // Test connection button - respects rate limiting
          IconButton(
            icon: const Icon(Icons.network_check),
            tooltip: _secondsUntilNextRequest > 0 
              ? 'Wait $_secondsUntilNextRequest seconds' 
              : 'Test API Connection',
            onPressed: (_isGenerating || _secondsUntilNextRequest > 0) ? null : () async {
              setState(() {
                _isGenerating = true;
              });

              try {
                final isConnected = await _recipeService.testGeminiConnection();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isConnected
                            ? 'Successfully connected to Gemini API!'
                            : 'Failed to connect to Gemini API',
                      ),
                      backgroundColor: isConnected ? Colors.green : Colors.red,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(e.toString()),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              } finally {
                if (mounted) {
                  setState(() {
                    _isGenerating = false;
                  });
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Cuisine Type',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        items: _categories.map((String category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            setState(() {
                              _selectedCategory = newValue;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Request Statistics Card
              if (_requestStats != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.shade50,
                        Colors.purple.shade50,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.analytics, color: Colors.blue.shade700, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'API Usage Today',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Requests: ${_requestStats!['requestsToday']}/${_requestStats!['maxRequestsPerDay']}',
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            'Remaining: ${_requestStats!['remainingToday']}',
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(
                        value: _requestStats!['requestsToday'] / _requestStats!['maxRequestsPerDay'],
                        backgroundColor: Colors.grey.shade300,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _requestStats!['requestsToday'] / _requestStats!['maxRequestsPerDay'] > 0.8
                            ? Colors.red
                            : Colors.blue,
                        ),
                      ),
                      if (_requestStats!['requestsToday'] / _requestStats!['maxRequestsPerDay'] > 0.8)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '⚠️ Approaching daily limit. Use wisely!',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Ingredients',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton.icon(
                            icon: const Icon(Icons.add),
                            label: const Text('Add'),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) {
                                  return AlertDialog(
                                    title: const Text('Add Ingredient'),
                                    content: TextField(
                                      controller: _ingredientController,
                                      autofocus: true,
                                      decoration: const InputDecoration(
                                        hintText: 'Enter ingredient name',
                                        border: OutlineInputBorder(),
                                      ),
                                      onSubmitted: (value) {
                                        if (value.trim().isNotEmpty) {
                                          _addIngredient(value);
                                          Navigator.pop(context);
                                        }
                                      },
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          _ingredientController.clear();
                                          Navigator.pop(context);
                                        },
                                        child: const Text('Cancel'),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          if (_ingredientController.text.trim().isNotEmpty) {
                                            _addIngredient(_ingredientController.text);
                                            Navigator.pop(context);
                                          }
                                        },
                                        child: const Text('Add'),
                                      ),
                                    ],
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_ingredients.isEmpty)
                        const Center(
                          child: Text(
                            'No ingredients added yet',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 16,
                            ),
                          ),
                        )
                      else
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _ingredients.map((ingredient) {
                            return Chip(
                              label: Text(ingredient),
                              deleteIcon: const Icon(Icons.close, size: 18),
                              onDeleted: () => _removeIngredient(ingredient),
                            );
                          }).toList(),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              // Countdown timer display
              if (_secondsUntilNextRequest > 0 && !_isGenerating)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.timer, color: Colors.orange.shade700),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Rate Limit Protection Active',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Next request available in $_secondsUntilNextRequest seconds',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.orange.shade700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Prevents 429 errors • 20s minimum between requests',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.orange.shade600,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.shade700,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$_secondsUntilNextRequest',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (_secondsUntilNextRequest > 0 && !_isGenerating)
                const SizedBox(height: 16),
              if (_isGenerating)
                const Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Generating your recipe...'),
                    ],
                  ),
                )
              else
                ElevatedButton.icon(
                  onPressed: _secondsUntilNextRequest > 0 ? null : generateRecipe,
                  icon: const Icon(Icons.restaurant_menu),
                  label: Text(_secondsUntilNextRequest > 0 
                    ? 'Wait $_secondsUntilNextRequest seconds...'
                    : 'Generate Recipe'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: _secondsUntilNextRequest > 0 
                      ? Colors.grey 
                      : Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade400,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
