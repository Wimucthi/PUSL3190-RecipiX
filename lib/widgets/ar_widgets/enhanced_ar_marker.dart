import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Enhanced AR marker widget with ingredient-specific graphics
class EnhancedARMarker extends StatefulWidget {
  final String ingredientName;
  final Offset position;
  final Color color;
  final String emoji;

  const EnhancedARMarker({
    Key? key,
    required this.ingredientName,
    required this.position,
    this.color = const Color(0xFF2EC4B6),
    this.emoji = '🥘',
  }) : super(key: key);

  @override
  State<EnhancedARMarker> createState() => _EnhancedARMarkerState();
}

class _EnhancedARMarkerState extends State<EnhancedARMarker>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ),
    );

    _rotationAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      _controller,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: widget.position.dx - 50,
      top: widget.position.dy - 50,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment: Alignment.center,
            children: [
              // Outer pulsing ring
              Container(
                width: 100 * _pulseAnimation.value,
                height: 100 * _pulseAnimation.value,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.color.withOpacity(0.3 * (1 - (_pulseAnimation.value - 0.9) * 5)),
                    width: 3,
                  ),
                ),
              ),
              
              // Middle ring
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.color.withOpacity(0.5),
                    width: 2,
                  ),
                ),
              ),
              
              // Corner markers (rotating)
              Transform.rotate(
                angle: _rotationAnimation.value,
                child: CustomPaint(
                  size: const Size(80, 80),
                  painter: CornerMarkersPainter(color: widget.color),
                ),
              ),
              
              // Center content
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: widget.color.withOpacity(0.9),
                  boxShadow: [
                    BoxShadow(
                      color: widget.color.withOpacity(0.6),
                      blurRadius: 15,
                      spreadRadius: 3,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    widget.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
              
              // Label below
              Positioned(
                top: 90,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: widget.color.withOpacity(0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    widget.ingredientName,
                    style: TextStyle(
                      color: widget.color,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Custom painter for corner markers
class CornerMarkersPainter extends CustomPainter {
  final Color color;

  CornerMarkersPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final cornerLength = 15.0;
    final offset = 10.0;

    // Top-left
    canvas.drawLine(
      Offset(offset, offset),
      Offset(offset + cornerLength, offset),
      paint,
    );
    canvas.drawLine(
      Offset(offset, offset),
      Offset(offset, offset + cornerLength),
      paint,
    );

    // Top-right
    canvas.drawLine(
      Offset(size.width - offset, offset),
      Offset(size.width - offset - cornerLength, offset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset, offset),
      Offset(size.width - offset, offset + cornerLength),
      paint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(offset, size.height - offset),
      Offset(offset + cornerLength, size.height - offset),
      paint,
    );
    canvas.drawLine(
      Offset(offset, size.height - offset),
      Offset(offset, size.height - offset - cornerLength),
      paint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(size.width - offset, size.height - offset),
      Offset(size.width - offset - cornerLength, size.height - offset),
      paint,
    );
    canvas.drawLine(
      Offset(size.width - offset, size.height - offset),
      Offset(size.width - offset, size.height - offset - cornerLength),
      paint,
    );
  }

  @override
  bool shouldRepaint(CornerMarkersPainter oldDelegate) => false;
}

/// 3D Scan effect overlay
class ScanEffectOverlay extends StatefulWidget {
  const ScanEffectOverlay({Key? key}) : super(key: key);

  @override
  State<ScanEffectOverlay> createState() => _ScanEffectOverlayState();
}

class _ScanEffectOverlayState extends State<ScanEffectOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    _animation = CurvedAnimation(parent: _controller, curve: Curves.linear);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return CustomPaint(
          painter: ScanEffectPainter(
            animation: _animation,
            color: const Color(0xFF2EC4B6),
          ),
          child: Container(),
        );
      },
    );
  }
}

class ScanEffectPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  ScanEffectPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withOpacity(0),
          color.withOpacity(0.5),
          color.withOpacity(0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, 100));

    final y = size.height * animation.value;
    canvas.drawRect(
      Rect.fromLTWH(0, y - 50, size.width, 100),
      paint,
    );

    // Grid lines
    final gridPaint = Paint()
      ..color = color.withOpacity(0.1)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const spacing = 30.0;
    for (var i = 0; i < size.width / spacing; i++) {
      canvas.drawLine(
        Offset(i * spacing, 0),
        Offset(i * spacing, size.height),
        gridPaint,
      );
    }
    for (var i = 0; i < size.height / spacing; i++) {
      canvas.drawLine(
        Offset(0, i * spacing),
        Offset(size.width, i * spacing),
        gridPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ScanEffectPainter oldDelegate) => true;
}
