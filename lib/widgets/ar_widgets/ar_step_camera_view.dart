import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../../models/ar_models.dart';
import '../../services/ar_service.dart';
import 'dart:math' as math;
import 'dart:async';

/// AR Step Camera View with 3D Industrial Kitchen Model
/// Shows camera preview with 3D model overlay and step-by-step graphical animations
class ARStepCameraView extends StatefulWidget {
  final RecipeStep step;
  final int stepNumber;
  final VoidCallback onClose;
  final List<RecipeStep> allSteps;

  const ARStepCameraView({
    Key? key,
    required this.step,
    required this.stepNumber,
    required this.onClose,
    required this.allSteps,
  }) : super(key: key);

  @override
  State<ARStepCameraView> createState() => _ARStepCameraViewState();
}

class _ARStepCameraViewState extends State<ARStepCameraView>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late AnimationController _rotateController;
  late AnimationController _slideshowController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _floatAnimation;
  bool _showInstructions = true;
  CameraController? _cameraController;
  bool _isCameraInitialized = false;
  
  // Device orientation tracking
  StreamSubscription<GyroscopeEvent>? _gyroscopeSubscription;
  StreamSubscription<AccelerometerEvent>? _accelerometerSubscription;
  double _deviceRotationX = 0.0;
  double _deviceRotationY = 0.0;
  double _deviceRotationZ = 0.0;
  WebViewController? _webViewController;
  
  // Slideshow state for dynamic instructions
  int _currentSlideshowIndex = 0;
  late PageController _slideshowPageController;
  Timer? _slideshowTimer;
  bool _allStepsCompleted = false;
  Timer? _completionTimer;
  bool _modelLoaded = false;
  
  // Get current step from slideshow
  RecipeStep get _currentDisplayStep => widget.allSteps[_currentSlideshowIndex];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _slideshowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 30),
    )..repeat();

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    _floatAnimation = CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    );
    
    // Always start slideshow from the first step (index 0)
    // This ensures all steps are shown in sequence
    _currentSlideshowIndex = 0;
    _slideshowPageController = PageController(
      initialPage: 0,
      viewportFraction: 0.25,
    );

    _initializeCamera();
    _initializeOrientationTracking();
    
    // Start slideshow after 2-3 seconds as fallback
    // This ensures steps appear even if 3D model takes longer to load
    final loadingTimeout = 2 + math.Random().nextInt(2); // 2 or 3 seconds
    Future.delayed(Duration(seconds: loadingTimeout), () {
      if (mounted && !_modelLoaded) {
        print('Timeout reached ($loadingTimeout seconds) - starting slideshow');
        _onModelLoaded();
      }
    });
  }

  Future<void> _initializeCamera() async {
    try {
      final arService = context.read<ARService>();
      if (!arService.isCameraInitialized) {
        await arService.initializeCamera();
      }
      setState(() {
        _cameraController = arService.cameraController;
        _isCameraInitialized = arService.isCameraInitialized;
      });
    } catch (e) {
      print('Error initializing camera: $e');
    }
  }
  
  void _initializeOrientationTracking() {
    // Listen to gyroscope for device rotation
    _gyroscopeSubscription = gyroscopeEventStream().listen((GyroscopeEvent event) {
      setState(() {
        _deviceRotationX += event.x * 0.1;
        _deviceRotationY += event.y * 0.1;
        _deviceRotationZ += event.z * 0.1;
        
        // Clamp values to prevent extreme rotations
        _deviceRotationX = _deviceRotationX.clamp(-math.pi, math.pi);
        _deviceRotationY = _deviceRotationY.clamp(-math.pi, math.pi);
        _deviceRotationZ = _deviceRotationZ.clamp(-math.pi * 2, math.pi * 2);
      });
      
      // Update 3D model camera based on device rotation
      _updateModelCamera();
    });
    
    // Listen to accelerometer for additional orientation data
    _accelerometerSubscription = accelerometerEventStream().listen((AccelerometerEvent event) {
      // Use accelerometer data to stabilize orientation if needed
    });
  }
  
  void _updateModelCamera() {
    if (_webViewController != null) {
      // Enhanced camera position calculation for better AR experience
      // Use spherical coordinates for smooth 3D rotation
      final radius = 3.0;
      final cameraX = radius * math.cos(_deviceRotationZ) * math.cos(_deviceRotationX);
      final cameraY = 1.5 + radius * math.sin(_deviceRotationX) * 0.4;
      final cameraZ = radius * math.sin(_deviceRotationZ) * math.cos(_deviceRotationX);
      
      // Update Sketchfab camera with AR-like movement
      _webViewController!.runJavaScript(
        '''
        if (window.sketchfabAPI) {
          window.sketchfabAPI.setCameraLookAt(
            [$cameraX, $cameraY, $cameraZ],
            [0, 0.7, 0],
            0.3,
            function() {
              // Camera updated successfully
            }
          );
        }
        '''
      );
    }
  }
  
  void _onModelLoaded() {
    print('3D Model loaded! Starting slideshow animation...');
    setState(() {
      _modelLoaded = true;
    });
    
    // Wait a moment for UI to update, then start slideshow
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        _startSlideshowAnimation();
      }
    });
  }
  
  void _startSlideshowAnimation() {
    // Schedule next slide transition with variable duration (5-6 seconds)
    _scheduleNextSlide();
  }
  
  void _scheduleNextSlide() {
    // Cancel any existing timer to prevent duplicates
    _slideshowTimer?.cancel();
    
    // Random duration between 5-6 seconds for better viewing time
    final randomSeconds = 5 + math.Random().nextInt(2); // 5 or 6 seconds
    
    _slideshowTimer = Timer(Duration(seconds: randomSeconds), () {
      if (!mounted) return;
      
      // Check if we've completed all steps
      if (_currentSlideshowIndex >= widget.allSteps.length - 1) {
        // All steps completed!
        print('All steps completed! Showing success message.');
        setState(() {
          _allStepsCompleted = true;
        });
        
        // Show completion message for 3 seconds, then auto-close
        _completionTimer = Timer(const Duration(seconds: 3), () {
          if (mounted) {
            widget.onClose();
          }
        });
      } else {
        // Move to next step
        final nextIndex = _currentSlideshowIndex + 1;
        print('Advancing from step ${_currentSlideshowIndex + 1} to step ${nextIndex + 1}');
        
        setState(() {
          _currentSlideshowIndex = nextIndex;
        });
        
        // Safely animate to next page with error handling
        try {
          if (_slideshowPageController.hasClients) {
            _slideshowPageController.animateToPage(
              _currentSlideshowIndex,
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeInOutCubic,
            );
          }
        } catch (e) {
          print('Error animating page: $e');
        }
        
        // Schedule the next slide - CRITICAL: must be called to continue
        _scheduleNextSlide();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _floatController.dispose();
    _rotateController.dispose();
    _slideshowController.dispose();
    _gyroscopeSubscription?.cancel();
    _accelerometerSubscription?.cancel();
    _slideshowPageController.dispose();
    _slideshowTimer?.cancel();
    _completionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera Preview Background
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Container(
              color: const Color(0xFF0D0D1A),
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFF2EC4B6)),
              ),
            ),

          // Dark overlay for better visibility
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.5),
                    Colors.black.withOpacity(0.3),
                    Colors.black.withOpacity(0.6),
                  ],
                ),
              ),
            ),
          ),

          // 3D Industrial Kitchen Model using Sketchfab Viewer API with AR support
          Positioned.fill(
            child: Opacity(
              opacity: 0.5, // Make model semi-transparent for better visibility
              child: IgnorePointer(
                child: WebViewWidget(
                  controller: _webViewController ?? (_webViewController = WebViewController()
                    ..setJavaScriptMode(JavaScriptMode.unrestricted)
                    ..setBackgroundColor(Colors.transparent)
                    ..loadHtmlString(_getSketchfabHtml())
                    ..addJavaScriptChannel(
                      'SketchfabChannel',
                      onMessageReceived: (JavaScriptMessage message) {
                        print('Sketchfab AR message: ${message.message}');
                        if (message.message == 'Model loaded successfully' && !_modelLoaded) {
                          _onModelLoaded();
                        }
                      },
                    )),
                ),
              ),
            ),
          ),
          
          // Compact Recipe Steps Slideshow at bottom - only show after model loads
          if (_modelLoaded)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                bottom: true,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 4),
                  child: _buildCompactStepsSlideshow(),
                ),
              ),
            ),

          // Animated Step Instructions Overlay or Completion Message
          if (_showInstructions && _modelLoaded)
            Positioned(
              top: 80,
              left: 0,
              right: 0,
              bottom: 80,
              child: _allStepsCompleted
                  ? _buildCompletionMessage()
                  : AnimatedBuilder(
                animation: Listenable.merge([
                  _pulseAnimation,
                  _floatAnimation,
                  _rotateController,
                ]),
                builder: (context, child) {
                  return SafeArea(
                    top: false,
                    bottom: false,
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Animated emoji representation (dynamic based on slideshow)
                          _buildAnimatedEmojis(),
                          const SizedBox(height: 16),

                          // Action verb display (dynamic based on slideshow)
                          _buildActionDisplay(),

                          const SizedBox(height: 12),

                          // Instruction text (dynamic based on slideshow)
                          _buildInstructionText(),

                          // Tip if available for current display step
                          if (_currentDisplayStep.tip != null) ...[
                            const SizedBox(height: 12),
                            _buildTipCard(),
                          ],

                          // Timer if available for current display step
                          if (_currentDisplayStep.timerSeconds != null) ...[
                            const SizedBox(height: 12),
                            _buildTimerDisplay(),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          // Top Bar Controls
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Close button
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.onClose,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFFFF6B35).withOpacity(0.8),
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),

                    // AR Live indicator
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.red.withOpacity(0.5),
                            blurRadius: 10,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.fiber_manual_record, color: Colors.white, size: 12),
                          SizedBox(width: 6),
                          Text(
                            'AR LIVE',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Toggle instructions button
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _showInstructions = !_showInstructions;
                          });
                          HapticFeedback.lightImpact();
                        },
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.6),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: const Color(0xFF2EC4B6).withOpacity(0.8),
                              width: 2,
                            ),
                          ),
                          child: Icon(
                            _showInstructions ? Icons.visibility_off : Icons.visibility,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Loading indicator while 3D model loads
          if (!_modelLoaded)
            Center(
              child: Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF2EC4B6).withOpacity(0.6),
                    width: 2,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 50,
                      height: 50,
                      child: CircularProgressIndicator(
                        color: Color(0xFF2EC4B6),
                        strokeWidth: 4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Loading 3D Kitchen...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please wait while we prepare your AR experience',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.7),
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // Removed _buildStepBadge() - no longer showing step number circle

  Widget _buildAnimatedEmojis() {
    // Use current slideshow step for dynamic emojis
    final emojis = _getEmojisForAction(_currentDisplayStep.instruction);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: const Color(0xFF2EC4B6).withOpacity(0.6),
          width: 2.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2EC4B6).withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: emojis.asMap().entries.map((entry) {
          final index = entry.key;
          final emoji = entry.value;
          final delay = index * 0.2;
          final animValue = (_rotateController.value + delay) % 1.0;

          return Transform.scale(
            scale: 1.0 + (math.sin(animValue * 2 * math.pi) * 0.15),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 48),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildActionDisplay() {
    // Use current slideshow step for dynamic action verb
    final verb = _getActionVerb(_currentDisplayStep.instruction);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withOpacity(0.5),
            blurRadius: 15,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Text(
        verb.toUpperCase(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
          letterSpacing: 2.5,
          shadows: [
            Shadow(
              color: Colors.black45,
              offset: Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionText() {
    // Use current slideshow step for dynamic instructions
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Colors.white.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          // Step indicator
          Text(
            'Step ${_currentSlideshowIndex + 1} of ${widget.allSteps.length}',
            style: const TextStyle(
              color: Color(0xFF2EC4B6),
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          // Instruction text
          Text(
            _currentDisplayStep.instruction,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    // Use current slideshow step for dynamic tip
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE66D).withOpacity(0.95),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFE66D).withOpacity(0.4),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb, color: Color(0xFF0D0D1A), size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _currentDisplayStep.tip!,
              style: const TextStyle(
                color: Color(0xFF0D0D1A),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerDisplay() {
    // Use current slideshow step for dynamic timer
    final minutes = _currentDisplayStep.timerSeconds! ~/ 60;
    final seconds = _currentDisplayStep.timerSeconds! % 60;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFF6B35).withOpacity(0.4),
            blurRadius: 12,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            seconds > 0 ? '$minutes min $seconds sec' : '$minutes min',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompletionMessage() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 30),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2EC4B6).withOpacity(0.6),
              blurRadius: 30,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Success icon with animation
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                color: Colors.white,
                size: 80,
              ),
            ),
            const SizedBox(height: 20),
            // Completion message
            const Text(
              '🎉 Recipe Generated Successfully! 🎉',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                height: 1.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 15),
            const Text(
              'All cooking steps completed!',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            const Text(
              'Returning to menu...',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  String _getActionVerb(String instruction) {
    final lower = instruction.toLowerCase();
    
    // Extract the first sentence or clause to focus on primary action
    final firstSentence = lower.split('.')[0].split(',')[0];
    
    // Check for specific action verbs in order of priority
    // Start with most specific actions first
    
    // Prep actions (very specific)
    if (_containsWord(firstSentence, 'julienne')) return 'Julienne';
    if (_containsWord(firstSentence, 'mince')) return 'Mince';
    if (_containsWord(firstSentence, 'dice')) return 'Dice';
    if (_containsWord(firstSentence, 'chop')) return 'Chop';
    if (_containsWord(firstSentence, 'slice')) return 'Slice';
    if (_containsWord(firstSentence, 'cut')) return 'Cut';
    if (_containsWord(firstSentence, 'peel')) return 'Peel';
    if (_containsWord(firstSentence, 'wash') || _containsWord(firstSentence, 'rinse')) return 'Wash';
    if (_containsWord(firstSentence, 'grate') || _containsWord(firstSentence, 'shred')) return 'Grate';
    
    // Mixing actions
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
    
    // Generic fallbacks
    if (_containsWord(lower, 'prepare')) return 'Prepare';
    if (_containsWord(lower, 'cook')) return 'Cook';

    return 'Prepare';
  }
  
  // Helper method to check if a word exists as a whole word (not part of another word)
  bool _containsWord(String text, String word) {
    // Use word boundary regex to match whole words only
    final pattern = RegExp(r'\b' + word + r'\b');
    return pattern.hasMatch(text);
  }

  List<String> _getEmojisForAction(String instruction) {
    // Get the action verb to ensure emojis match the detected action
    final action = _getActionVerb(instruction).toLowerCase();
    final lower = instruction.toLowerCase();
    
    // Return emojis that accurately represent the action
    switch (action) {
      // Cutting/Prep actions
      case 'julienne':
        return ['🔪', '🥕', '📏']; // Knife, carrot, ruler (precision cutting)
      case 'mince':
        return ['🔪', '🧄', '⚡']; // Knife, garlic, fast
      case 'dice':
        return ['🔪', '🧊', '✨']; // Knife, cube, sparkle
      case 'chop':
        return ['🔪', '🥬', '💪']; // Knife, vegetable, strong
      case 'slice':
        return ['🔪', '🍅', '📐']; // Knife, tomato, angle
      case 'cut':
        return ['🔪', '🥕', '✂️']; // Knife, carrot, scissors
      case 'peel':
        return ['🥔', '🔪', '⬇️']; // Potato, knife, down
      case 'grate':
        return ['🧀', '📋', '✨']; // Cheese, grater, sparkle
      
      // Washing actions
      case 'wash':
        return ['💧', '🚿', '✨']; // Water, shower, clean
      
      // Mixing actions
      case 'whisk':
        return ['🥚', '🌪️', '💨']; // Egg, whirlwind, air
      case 'stir':
        return ['🥄', '🔄', '🥘']; // Spoon, circular, pot
      case 'mix':
        return ['🥄', '🌀', '🥣']; // Spoon, swirl, bowl
      case 'fold':
        return ['🥄', '📋', '🎂']; // Spoon, fold, cake
      case 'blend':
        return ['🌀', '💨', '🥤']; // Swirl, wind, smoothie
      case 'combine':
        return ['➕', '🥣', '🔄']; // Plus, bowl, combine
      
      // Cooking actions
      case 'sauté':
        return ['🍳', '🔥', '🧈']; // Pan, fire, butter
      case 'fry':
        return ['🍳', '🔥', '💧']; // Pan, fire, oil
      case 'boil':
        return ['💧', '🔥', '♨️']; // Water, fire, steam
      case 'simmer':
        return ['🥘', '🔥', '♨️']; // Pot, low fire, steam
      case 'bake':
        return ['🔥', '⏰', '🍞']; // Fire, timer, bread
      case 'roast':
        return ['🔥', '🍖', '🌡️']; // Fire, meat, temp
      case 'grill':
        return ['🔥', '🥩', '🌡️']; // Fire, steak, temp
      case 'steam':
        return ['♨️', '🥦', '💧']; // Steam, broccoli, water
      case 'heat':
        return ['🔥', '🍳', '🌡️']; // Fire, pan, temp
      
      // Adding actions
      case 'pour':
        return ['💧', '➡️', '🥘']; // Water, arrow, pot
      case 'add':
        return ['➕', '🥘', '✨']; // Plus, pot, sparkle
      case 'sprinkle':
        return ['🧂', '✨', '⬇️']; // Salt, sparkle, down
      case 'drizzle':
        return ['💧', '🌿', '✨']; // Oil drop, herb, sparkle
      case 'season':
        return ['🧂', '🌶️', '✨']; // Salt, pepper, sparkle
      
      // Other actions
      case 'marinate':
        return ['🥣', '🧂', '⏰']; // Bowl, seasoning, time
      case 'drain':
        return ['💧', '⬇️', '🍝']; // Water, down, pasta
      case 'strain':
        return ['🥘', '⬇️', '💧']; // Pot, down, water
      case 'knead':
        return ['👐', '🍞', '💪']; // Hands, dough, strong
      case 'roll':
        return ['🤲', '🍪', '📏']; // Rolling hands, cookie, ruler
      case 'shape':
        return ['👐', '🎨', '✨']; // Hands, art, sparkle
      case 'spread':
        return ['🔪', '🧈', '➡️']; // Knife, butter, spread
      case 'coat':
        return ['🥚', '🍞', '✨']; // Egg, breadcrumb, cover
      case 'toss':
        return ['🥗', '🔄', '💨']; // Salad, toss, air
      
      // Final actions
      case 'serve':
        return ['🍽️', '✨', '😋']; // Plate, sparkle, yum
      case 'plate':
        return ['🍽️', '🎨', '✨']; // Plate, art, pretty
      case 'garnish':
        return ['🌿', '✨', '🍽️']; // Herb, sparkle, plate
      
      // Fallback
      default:
        return ['👨‍🍳', '🥘', '✨']; // Chef, cooking, sparkle
    }
  }

  Widget _buildCompactStepsSlideshow() {
    // Improved bottom slideshow with very small text and unique step names
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: widget.allSteps.length,
        itemBuilder: (context, index) {
          final step = widget.allSteps[index];
          final isCurrent = index == _currentSlideshowIndex;
          final emojis = _getEmojisForAction(step.instruction);
          final action = _getActionVerb(step.instruction);
          
          return AnimatedContainer(
            duration: const Duration(milliseconds: 400),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
            padding: EdgeInsets.symmetric(
              horizontal: isCurrent ? 9 : 6,
              vertical: isCurrent ? 5 : 3,
            ),
            decoration: BoxDecoration(
              gradient: isCurrent
                  ? const LinearGradient(
                      colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : LinearGradient(
                      colors: [
                        Colors.black.withOpacity(0.75),
                        Colors.black.withOpacity(0.6),
                      ],
                    ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isCurrent
                    ? Colors.white.withOpacity(0.9)
                    : Colors.white.withOpacity(0.25),
                width: isCurrent ? 2.5 : 1,
              ),
              boxShadow: isCurrent
                  ? [
                      BoxShadow(
                        color: const Color(0xFF2EC4B6).withOpacity(0.6),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                    ]
                  : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Emoji only
                Text(
                  emojis.isNotEmpty ? emojis[0] : '👨‍🍳',
                  style: TextStyle(fontSize: isCurrent ? 18 : 14),
                ),
                const SizedBox(height: 2),
                // Unique action name with very small text
                Text(
                  action,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: isCurrent ? 8 : 6,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                    letterSpacing: 0.2,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _getSketchfabHtml() {
    // Using Sketchfab Viewer API for proper 3D model loading with orientation support
    // Model UID: 731111649e2e4fb38d823726fd9108a3 (Industrial Kitchen)
    return '''
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>AR Kitchen Model</title>
    <script type="text/javascript" src="https://static.sketchfab.com/api/sketchfab-viewer-1.12.1.js"></script>
    <style>
        body { 
            margin: 0; 
            padding: 0; 
            overflow: hidden; 
            background: transparent;
        }
        iframe { 
            border: none; 
            width: 100vw; 
            height: 100vh;
            background: transparent;
        }
    </style>
</head>
<body>
    <!-- Sketchfab viewer iframe -->
    <iframe 
        src="" 
        id="api-frame" 
        sandbox="allow-scripts allow-same-origin allow-popups allow-forms"
        allow="autoplay; fullscreen; xr-spatial-tracking; gyroscope; accelerometer" 
        xr-spatial-tracking 
        execution-while-out-of-viewport 
        execution-while-not-rendered 
        web-share 
        allowfullscreen 
        mozallowfullscreen="true" 
        webkitallowfullscreen="true">
    </iframe>

    <script type="text/javascript">
        var iframe = document.getElementById('api-frame');
        var uid = '731111649e2e4fb38d823726fd9108a3'; // Industrial Kitchen model UID
        
        // Store API globally for Flutter to access
        window.sketchfabAPI = null;
        
        // Initialize Sketchfab viewer
        var client = new Sketchfab(iframe);
        
        client.init(uid, {
            success: function onSuccess(api) {
                window.sketchfabAPI = api;
                api.start();
                api.addEventListener('viewerready', function() {
                    console.log('Sketchfab viewer is ready');
                    
                    // Configure initial camera position for AR-like view
                    api.setCameraLookAt(
                        [3, 1.8, 3],    // camera position (further back for full view)
                        [0, 0.7, 0],    // target position (center of kitchen)
                        1.5             // duration in seconds
                    );
                    
                    // Disable auto-rotate as we'll control via device sensors for AR
                    api.setEnableAutorotate(false);
                    
                    // Set wider field of view for immersive AR experience
                    api.setFov(50, function() {
                        console.log('FOV set to 50 degrees for AR view');
                    });
                    
                    // Enable better lighting
                    api.setEnableShadows(1, function() {
                        console.log('Shadows enabled');
                    });
                    
                    SketchfabChannel.postMessage('Model loaded successfully');
                });
            },
            error: function onError() {
                console.error('Sketchfab viewer error');
                SketchfabChannel.postMessage('Model loading error');
            },
            autostart: 1,
            transparent: 1,
            ui_controls: 0,
            ui_infos: 0,
            ui_stop: 0,
            ui_inspector: 0,
            ui_hint: 0,
            ui_watermark: 0,
            camera: 0  // Disable default camera controls for manual control
        });
    </script>
</body>
</html>
    ''';
  }
}
