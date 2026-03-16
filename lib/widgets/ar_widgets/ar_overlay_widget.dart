import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../models/ar_models.dart';

class AROverlayWidget extends StatefulWidget {
  final AROverlay overlay;

  const AROverlayWidget({
    Key? key,
    required this.overlay,
  }) : super(key: key);

  @override
  State<AROverlayWidget> createState() => _AROverlayWidgetState();
}

class _AROverlayWidgetState extends State<AROverlayWidget> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rotationController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat();
    
    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Overlay based on type
        Positioned(
          top: MediaQuery.of(context).size.height * 0.35,
          left: 20,
          right: 20,
          child: ScaleTransition(
            scale: _pulseAnimation,
            child: _buildOverlayContent(),
          ),
        ),
        
        // Animated particles
        Positioned.fill(
          child: CustomPaint(
            painter: ParticlePainter(
              animation: _rotationController,
              color: widget.overlay.color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOverlayContent() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: widget.overlay.color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: widget.overlay.color,
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: widget.overlay.color.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: widget.overlay.color,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: widget.overlay.color.withOpacity(0.5),
                  blurRadius: 15,
                  spreadRadius: 3,
                ),
              ],
            ),
            child: Icon(
              widget.overlay.icon,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          // Title
          Text(
            widget.overlay.title,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: widget.overlay.color,
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          // Description
          Text(
            widget.overlay.description,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          // Type-specific content
          _buildTypeSpecificContent(),
        ],
      ),
    );
  }

  Widget _buildTypeSpecificContent() {
    switch (widget.overlay.type) {
      case AROverlayType.temperature:
        return _buildTemperatureIndicator();
      case AROverlayType.timer:
        return _buildTimerIndicator();
      case AROverlayType.measurement:
        return _buildMeasurementIndicator();
      case AROverlayType.technique:
        return _buildTechniqueIndicator();
      case AROverlayType.plating:
        return _buildPlatingIndicator();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTemperatureIndicator() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.thermostat, color: widget.overlay.color, size: 24),
          const SizedBox(width: 8),
          Text(
            widget.overlay.description,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimerIndicator() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.timer, color: widget.overlay.color, size: 24),
          const SizedBox(width: 8),
          Text(
            'Timer Active',
            style: TextStyle(
              color: widget.overlay.color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementIndicator() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.straighten, color: widget.overlay.color, size: 24),
          const SizedBox(width: 8),
          Text(
            'Precise Measurement',
            style: TextStyle(
              color: widget.overlay.color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechniqueIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        'Follow the technique carefully',
        style: TextStyle(
          color: widget.overlay.color,
          fontSize: 14,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildPlatingIndicator() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant, color: widget.overlay.color, size: 24),
          const SizedBox(width: 8),
          Text(
            'Perfect Presentation',
            style: TextStyle(
              color: widget.overlay.color,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  ParticlePainter({required this.animation, required this.color}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final random = math.Random(42); // Fixed seed for consistency
    for (var i = 0; i < 15; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final offset = math.sin(animation.value * 2 * math.pi + i) * 10;
      
      canvas.drawCircle(
        Offset(x, y + offset),
        2 + random.nextDouble() * 2,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(ParticlePainter oldDelegate) => true;
}
