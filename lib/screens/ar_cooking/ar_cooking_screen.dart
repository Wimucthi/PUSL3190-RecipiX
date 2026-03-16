import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../services/ar_service.dart';
import '../../models/ar_models.dart';
import '../../widgets/ar_widgets/ar_step_camera_view.dart';

/// Redesigned AR Cooking Screen
/// Simple interface with step buttons that launch AR camera view with 3D model
class ARCookingScreen extends StatefulWidget {
  static String routeName = "/ar_cooking";
  
  const ARCookingScreen({Key? key}) : super(key: key);

  @override
  State<ARCookingScreen> createState() => _ARCookingScreenState();
}

class _ARCookingScreenState extends State<ARCookingScreen> 
    with SingleTickerProviderStateMixin {
  int? _selectedStepIndex;
  late AnimationController _fadeController;
  
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    
    // Initialize camera in background
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final arService = context.read<ARService>();
      if (!arService.isCameraInitialized) {
        await arService.initializeCamera();
      }
    });
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Consumer<ARService>(
        builder: (context, arService, child) {
          if (!arService.isARActive || arService.currentRecipe == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.white60, size: 60),
                  const SizedBox(height: 16),
                  const Text(
                    'No active AR session',
                    style: TextStyle(color: Colors.white60, fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2EC4B6),
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Go Back', style: TextStyle(fontSize: 16)),
                  ),
                ],
              ),
            );
          }

          final recipe = arService.currentRecipe!;

          // If a step is selected, show the AR camera view with 3D model
          if (_selectedStepIndex != null) {
            return ARStepCameraView(
              step: recipe.steps[_selectedStepIndex!],
              stepNumber: _selectedStepIndex! + 1,
              allSteps: recipe.steps,
              onClose: () {
                setState(() {
                  _selectedStepIndex = null;
                });
              },
            );
          }

          // Main screen: Show step buttons
          return Stack(
            children: [
              // Animated gradient background
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0D0D1A),
                      Color(0xFF1A1A2E),
                      Color(0xFF16162A),
                    ],
                  ),
                ),
              ),

              // Top Bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: SafeArea(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withOpacity(0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 28),
                          onPressed: () {
                            _showExitDialog(context, arService);
                          },
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                recipe.name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.restaurant_menu,
                                    size: 16,
                                    color: Colors.white.withOpacity(0.7),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '${recipe.steps.length} Cooking Steps',
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.7),
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2EC4B6).withOpacity(0.4),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Row(
                            children: const [
                              Icon(Icons.camera_alt, color: Colors.white, size: 18),
                              SizedBox(width: 6),
                              Text(
                                'AR Ready',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Step Buttons List
              Positioned.fill(
                top: 120,
                child: SafeArea(
                  top: false,
                  child: Column(
                    children: [
                      // Instructional Header
                      Container(
                        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF2EC4B6).withOpacity(0.4),
                              blurRadius: 20,
                              spreadRadius: 3,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.touch_app, color: Colors.white, size: 26),
                            const SizedBox(width: 12),
                            const Flexible(
                              child: Text(
                                'Tap any step to start AR cooking',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Recipe info chips
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildInfoChip(
                              Icons.timer,
                              '${recipe.totalTime} min',
                              const Color(0xFFFF6B35),
                            ),
                            const SizedBox(width: 12),
                            _buildInfoChip(
                              Icons.trending_up,
                              recipe.difficulty,
                              const Color(0xFFFFE66D),
                            ),
                            const SizedBox(width: 12),
                            _buildInfoChip(
                              Icons.people,
                              '${recipe.servings} servings',
                              const Color(0xFF2EC4B6),
                            ),
                          ],
                        ),
                      ),
                      
                      const SizedBox(height: 10),
                      
                      // Step Buttons
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          itemCount: recipe.steps.length,
                          itemBuilder: (context, index) {
                            final step = recipe.steps[index];
                            return _buildStepButton(step, index);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.6), width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepButton(RecipeStep step, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedStepIndex = index;
            });
            HapticFeedback.mediumImpact();
          },
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF1A1A2E),
                  const Color(0xFF16162A),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF2EC4B6).withOpacity(0.4),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                // Emoji Icon
                Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2EC4B6).withOpacity(0.5),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      _getEmojiForAction(step.instruction),
                      style: const TextStyle(fontSize: 40),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                
                // Step Description
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _getActionTitle(step.instruction),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _getShortDescription(step.instruction),
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 14,
                          height: 1.4,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (step.timerSeconds != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Icon(Icons.timer, size: 16, color: Color(0xFFFF6B35)),
                            const SizedBox(width: 5),
                            Text(
                              '${step.timerSeconds! ~/ 60} min',
                              style: const TextStyle(
                                color: Color(0xFFFF6B35),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Arrow Icon
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2EC4B6).withOpacity(0.2),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFF2EC4B6).withOpacity(0.5),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_ios,
                    color: Color(0xFF2EC4B6),
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showExitDialog(BuildContext context, ARService arService) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1A1A2E),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: const [
              Icon(Icons.exit_to_app, color: Color(0xFFFF6B35), size: 28),
              SizedBox(width: 12),
              Text(
                'Exit AR Cooking?',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: const Text(
            'Are you sure you want to exit AR cooking mode?',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF2EC4B6), fontSize: 16),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                arService.stopARMode();
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Close AR screen
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF6B35),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
              child: const Text(
                'Exit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  String _getEmojiForAction(String instruction) {
    final action = _getActionTitle(instruction).toLowerCase();
    
    // Return emoji based on detected action
    if (action.contains('julienne')) return '🔪';
    if (action.contains('mince')) return '🧄';
    if (action.contains('dice')) return '🧊';
    if (action.contains('chop')) return '🔪';
    if (action.contains('slice')) return '🔪';
    if (action.contains('cut')) return '✂️';
    if (action.contains('peel')) return '🥔';
    if (action.contains('grate')) return '🧀';
    if (action.contains('wash')) return '💧';
    
    if (action.contains('whisk')) return '🥚';
    if (action.contains('stir')) return '🥄';
    if (action.contains('mix')) return '🥄';
    if (action.contains('fold')) return '🎂';
    if (action.contains('blend')) return '🌀';
    if (action.contains('combine')) return '➕';
    
    if (action.contains('sauté')) return '🍳';
    if (action.contains('fry')) return '🍳';
    if (action.contains('boil')) return '♨️';
    if (action.contains('simmer')) return '♨️';
    if (action.contains('bake')) return '🔥';
    if (action.contains('roast')) return '🔥';
    if (action.contains('grill')) return '🔥';
    if (action.contains('steam')) return '♨️';
    if (action.contains('heat')) return '🔥';
    
    if (action.contains('pour')) return '💧';
    if (action.contains('add')) return '➕';
    if (action.contains('sprinkle')) return '🧂';
    if (action.contains('drizzle')) return '💧';
    if (action.contains('season')) return '🧂';
    
    if (action.contains('marinate')) return '🥣';
    if (action.contains('drain')) return '⬇️';
    if (action.contains('knead')) return '👐';
    if (action.contains('roll')) return '🤲';
    if (action.contains('toss')) return '🥗';
    
    if (action.contains('serve')) return '🍽️';
    if (action.contains('plate')) return '🍽️';
    if (action.contains('garnish')) return '🌿';
    
    return '👨‍🍳';
  }
  
  // Helper method to check if a word exists as a whole word (not part of another word)
  bool _containsWord(String text, String word) {
    final pattern = RegExp(r'\b' + word + r'\b');
    return pattern.hasMatch(text);
  }

  String _getActionTitle(String instruction) {
    final lower = instruction.toLowerCase();
    
    // Extract the first sentence or clause to focus on primary action
    final firstSentence = lower.split('.')[0].split(',')[0];
    
    // Check for specific action verbs in order of priority (most specific first)
    
    // Prep actions
    if (_containsWord(firstSentence, 'julienne')) return 'Julienne';
    if (_containsWord(firstSentence, 'mince')) return 'Mince';
    if (_containsWord(firstSentence, 'dice')) return 'Dice';
    if (_containsWord(firstSentence, 'chop')) return 'Chop';
    if (_containsWord(firstSentence, 'slice')) return 'Slice';
    if (_containsWord(firstSentence, 'cut')) return 'Cut';
    if (_containsWord(firstSentence, 'peel')) return 'Peel';
    if (_containsWord(firstSentence, 'wash') || _containsWord(firstSentence, 'rinse')) return 'Wash';
    if (_containsWord(firstSentence, 'grate') || _containsWord(firstSentence, 'shred')) return 'Grate';
    
    // Mixing actions (check 'mix' only if not part of 'mixing bowl')
    if (_containsWord(firstSentence, 'whisk')) return 'Whisk';
    if (_containsWord(firstSentence, 'stir')) return 'Stir';
    if (_containsWord(firstSentence, 'mix') && !lower.contains('mixing bowl')) return 'Mix';
    if (_containsWord(firstSentence, 'fold')) return 'Fold';
    if (_containsWord(firstSentence, 'blend')) return 'Blend';
    if (_containsWord(firstSentence, 'combine')) return 'Combine';
    
    // Cooking actions
    if (_containsWord(firstSentence, 'sauté') || _containsWord(firstSentence, 'saute')) return 'Sauté';
    if (_containsWord(firstSentence, 'fry')) return 'Fry';
    if (_containsWord(firstSentence, 'boil')) return 'Boil';
    if (_containsWord(firstSentence, 'simmer')) return 'Simmer';
    if (_containsWord(firstSentence, 'bake')) return 'Bake';
    if (_containsWord(firstSentence, 'roast')) return 'Roast';
    if (_containsWord(firstSentence, 'grill')) return 'Grill';
    if (_containsWord(firstSentence, 'broil')) return 'Broil';
    if (_containsWord(firstSentence, 'steam')) return 'Steam';
    if (_containsWord(firstSentence, 'heat')) return 'Heat';
    
    // Adding/pouring actions
    if (_containsWord(firstSentence, 'pour')) return 'Pour';
    if (_containsWord(firstSentence, 'add')) return 'Add';
    if (_containsWord(firstSentence, 'sprinkle')) return 'Sprinkle';
    if (_containsWord(firstSentence, 'drizzle')) return 'Drizzle';
    if (_containsWord(firstSentence, 'season')) return 'Season';
    
    // Other actions
    if (_containsWord(firstSentence, 'marinate')) return 'Marinate';
    if (_containsWord(firstSentence, 'drain')) return 'Drain';
    if (_containsWord(firstSentence, 'strain')) return 'Strain';
    if (_containsWord(firstSentence, 'knead')) return 'Knead';
    if (_containsWord(firstSentence, 'roll')) return 'Roll';
    if (_containsWord(firstSentence, 'shape')) return 'Shape';
    if (_containsWord(firstSentence, 'spread')) return 'Spread';
    if (_containsWord(firstSentence, 'coat')) return 'Coat';
    if (_containsWord(firstSentence, 'toss')) return 'Toss';
    
    // Final actions
    if (_containsWord(firstSentence, 'serve')) return 'Serve';
    if (_containsWord(firstSentence, 'plate')) return 'Plate';
    if (_containsWord(firstSentence, 'garnish')) return 'Garnish';
    
    // Fallbacks
    if (_containsWord(lower, 'prepare')) return 'Prepare';
    if (_containsWord(lower, 'cook')) return 'Cook';
    
    return 'Prepare';
  }

  String _getShortDescription(String instruction) {
    // Extract first meaningful part of instruction
    if (instruction.length <= 60) {
      return instruction;
    }
    
    // Try to cut at a natural break point
    final words = instruction.split(' ');
    String description = '';
    
    for (final word in words) {
      if (description.length + word.length > 60) break;
      description += '$word ';
    }
    
    return '${description.trim()}...';
  }
}
