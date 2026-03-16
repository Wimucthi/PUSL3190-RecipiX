import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:camera/camera.dart';
import '../../services/ingredient_detection_service.dart';
import '../../services/ar_service.dart';
import 'dart:math' as math;

class IngredientScannerScreen extends StatefulWidget {
  static String routeName = "/ingredient_scanner";
  
  const IngredientScannerScreen({Key? key}) : super(key: key);

  @override
  State<IngredientScannerScreen> createState() => _IngredientScannerScreenState();
}

class _IngredientScannerScreenState extends State<IngredientScannerScreen> with TickerProviderStateMixin {
  late AnimationController _radarController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    
    _radarController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    // Initialize camera if not already initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ARService>().initializeCamera();
    });
  }

  @override
  void dispose() {
    _radarController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0D1A),
      body: Consumer2<ARService, IngredientDetectionService>(
        builder: (context, arService, detectionService, child) {
          return Stack(
            children: [
              // Camera Preview
              if (arService.isCameraInitialized && arService.cameraController != null)
                Positioned.fill(
                  child: CameraPreview(arService.cameraController!),
                )
              else
                Container(
                  color: const Color(0xFF1A1A2E),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF2EC4B6),
                    ),
                  ),
                ),
              
              // AR Overlay
              Positioned.fill(
                child: CustomPaint(
                  painter: ARScannerOverlay(
                    animation: _radarController,
                    isScanning: detectionService.isScanning,
                  ),
                ),
              ),
              
              // Hexagonal Grid
              if (detectionService.isScanning)
                Positioned.fill(
                  child: CustomPaint(
                    painter: HexagonalGridPainter(
                      animation: _pulseController,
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
                          Colors.black.withOpacity(0.7),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => Navigator.pop(context),
                        ),
                        const Text(
                          'AR Ingredient Scanner',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        if (detectionService.isScanning)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Row(
                              children: [
                                Icon(Icons.fiber_manual_record, color: Colors.white, size: 12),
                                SizedBox(width: 6),
                                Text(
                                  'SCANNING',
                                  style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              
              // Detected Ingredients List
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 350),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                        Colors.black.withOpacity(0.95),
                      ],
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Control Buttons
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  if (detectionService.isScanning) {
                                    detectionService.pauseScanning();
                                  } else {
                                    detectionService.startScanning();
                                  }
                                },
                                icon: Icon(
                                  detectionService.isScanning ? Icons.pause : Icons.play_arrow,
                                ),
                                label: Text(
                                  detectionService.isScanning ? 'Pause' : 'Start',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: detectionService.isScanning
                                      ? const Color(0xFFFF6B35)
                                      : const Color(0xFF2EC4B6),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            ElevatedButton.icon(
                              onPressed: detectionService.clearDetections,
                              icon: const Icon(Icons.clear_all),
                              label: const Text('Clear'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A1A2E),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      // Detected Ingredients
                      if (detectionService.detectedIngredients.isNotEmpty)
                        Flexible(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 16),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1A1A2E),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.shopping_basket, color: Color(0xFF2EC4B6), size: 20),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Detected Ingredients (${detectionService.detectedIngredients.length})',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Flexible(
                                  child: ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: detectionService.detectedIngredients.length,
                                    itemBuilder: (context, index) {
                                      final ingredient = detectionService.detectedIngredients[index];
                                      return Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF0D0D1A),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(
                                            color: const Color(0xFF2EC4B6).withOpacity(0.3),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Text(
                                              ingredient.emoji,
                                              style: const TextStyle(fontSize: 24),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    ingredient.name,
                                                    style: const TextStyle(
                                                      color: Colors.white,
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  LinearProgressIndicator(
                                                    value: ingredient.confidence,
                                                    backgroundColor: Colors.white12,
                                                    valueColor: AlwaysStoppedAnimation<Color>(
                                                      _getConfidenceColor(ingredient.confidence),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Text(
                                              '${(ingredient.confidence * 100).toInt()}%',
                                              style: TextStyle(
                                                color: _getConfidenceColor(ingredient.confidence),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                          child: Center(
                            child: Text(
                              detectionService.isScanning
                                  ? 'Scanning for ingredients...'
                                  : 'Press Start to begin scanning',
                              style: const TextStyle(
                                color: Colors.white60,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 20),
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

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.8) return const Color(0xFF2EC4B6);
    if (confidence >= 0.6) return const Color(0xFFFFE66D);
    return const Color(0xFFFF6B35);
  }
}

class ARScannerOverlay extends CustomPainter {
  final Animation<double> animation;
  final bool isScanning;

  ARScannerOverlay({required this.animation, required this.isScanning}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (!isScanning) return;

    final paint = Paint()
      ..color = const Color(0xFF2EC4B6).withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw scanning line
    final scanY = size.height * animation.value;
    canvas.drawLine(
      Offset(0, scanY),
      Offset(size.width, scanY),
      Paint()
        ..color = const Color(0xFF2EC4B6)
        ..strokeWidth = 3
        ..shader = LinearGradient(
          colors: [
            Colors.transparent,
            const Color(0xFF2EC4B6),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, scanY - 20, size.width, 40)),
    );

    // Draw corner brackets
    final bracketLength = 40.0;
    final bracketPaint = Paint()
      ..color = const Color(0xFF2EC4B6)
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    // Top-left
    canvas.drawLine(Offset(40, 100), Offset(40, 100 + bracketLength), bracketPaint);
    canvas.drawLine(Offset(40, 100), Offset(40 + bracketLength, 100), bracketPaint);

    // Top-right
    canvas.drawLine(Offset(size.width - 40, 100), Offset(size.width - 40, 100 + bracketLength), bracketPaint);
    canvas.drawLine(Offset(size.width - 40, 100), Offset(size.width - 40 - bracketLength, 100), bracketPaint);

    // Bottom-left
    canvas.drawLine(Offset(40, size.height - 400), Offset(40, size.height - 400 - bracketLength), bracketPaint);
    canvas.drawLine(Offset(40, size.height - 400), Offset(40 + bracketLength, size.height - 400), bracketPaint);

    // Bottom-right
    canvas.drawLine(Offset(size.width - 40, size.height - 400), Offset(size.width - 40, size.height - 400 - bracketLength), bracketPaint);
    canvas.drawLine(Offset(size.width - 40, size.height - 400), Offset(size.width - 40 - bracketLength, size.height - 400), bracketPaint);
  }

  @override
  bool shouldRepaint(ARScannerOverlay oldDelegate) => true;
}

class HexagonalGridPainter extends CustomPainter {
  final Animation<double> animation;

  HexagonalGridPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF2EC4B6).withOpacity(0.1 + animation.value * 0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const hexSize = 40.0;
    final rows = (size.height / (hexSize * math.sqrt(3))).ceil();
    final cols = (size.width / (hexSize * 1.5)).ceil();

    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < cols; col++) {
        final x = col * hexSize * 1.5;
        final y = row * hexSize * math.sqrt(3) + (col.isOdd ? hexSize * math.sqrt(3) / 2 : 0);

        _drawHexagon(canvas, paint, Offset(x, y), hexSize);
      }
    }
  }

  void _drawHexagon(Canvas canvas, Paint paint, Offset center, double size) {
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = (math.pi / 3) * i;
      final x = center.dx + size * math.cos(angle);
      final y = center.dy + size * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(HexagonalGridPainter oldDelegate) => true;
}
