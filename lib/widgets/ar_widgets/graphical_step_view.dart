import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Widget that displays a graphical, animated representation of a cooking step
class GraphicalStepView extends StatefulWidget {
  final String instruction;
  final int stepNumber;
  final String? tip;

  const GraphicalStepView({
    Key? key,
    required this.instruction,
    required this.stepNumber,
    this.tip,
  }) : super(key: key);

  @override
  State<GraphicalStepView> createState() => _GraphicalStepViewState();
}

class _GraphicalStepViewState extends State<GraphicalStepView>
    with TickerProviderStateMixin {
  late AnimationController _primaryController;
  late AnimationController _pulseController;
  late AnimationController _floatController;
  late Animation<double> _primaryAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _floatAnimation;

  @override
  void initState() {
    super.initState();
    
    _primaryController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _primaryAnimation = CurvedAnimation(
      parent: _primaryController,
      curve: Curves.easeInOut,
    );
    
    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
    
    _floatAnimation = CurvedAnimation(
      parent: _floatController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _primaryController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _primaryAnimation,
        _pulseAnimation,
        _floatAnimation,
      ]),
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.3),
                Colors.black.withOpacity(0.6),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Animated background particles
              ..._buildBackgroundParticles(),
              
              // Main content area
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Step number badge
                    _buildStepBadge(),
                    const SizedBox(height: 30),
                    
                    // Main action visualization
                    _buildMainVisualization(),
                    const SizedBox(height: 30),
                    
                    // Emoji and icon representation
                    _buildEmojiRepresentation(),
                    const SizedBox(height: 20),
                    
                    // Action verb
                    _buildActionVerb(),
                    
                    // Tip if available
                    if (widget.tip != null) ...[
                      const SizedBox(height: 20),
                      _buildTipBadge(),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepBadge() {
    return Transform.scale(
      scale: 1.0 + (_pulseAnimation.value * 0.1),
      child: Container(
        width: 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2EC4B6).withOpacity(0.5),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: Center(
          child: Text(
            '${widget.stepNumber}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainVisualization() {
    final actionType = _getActionType(widget.instruction);
    
    return Transform.translate(
      offset: Offset(0, _floatAnimation.value * 10),
      child: Container(
        width: 200,
        height: 200,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              _getActionColor(actionType).withOpacity(0.8),
              _getActionColor(actionType).withOpacity(0.3),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: _getActionColor(actionType).withOpacity(0.6),
              blurRadius: 30,
              spreadRadius: 10,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Rotating ring
            Transform.rotate(
              angle: _primaryAnimation.value * 2 * math.pi,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 3,
                  ),
                ),
              ),
            ),
            // Pulsing ring
            Container(
              width: 200 * (1 + _pulseAnimation.value * 0.2),
              height: 200 * (1 + _pulseAnimation.value * 0.2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withOpacity(0.2 * (1 - _pulseAnimation.value)),
                  width: 2,
                ),
              ),
            ),
            // Action icon
            _buildActionIcon(actionType),
          ],
        ),
      ),
    );
  }

  Widget _buildActionIcon(String actionType) {
    final icon = _getIconForAction(actionType);
    
    return CustomPaint(
      size: const Size(120, 120),
      painter: _getCustomPainter(actionType),
      child: icon != null
          ? Icon(icon, size: 80, color: Colors.white)
          : const SizedBox(),
    );
  }

  Widget _buildEmojiRepresentation() {
    final emojis = _getEmojisForAction(widget.instruction);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFF2EC4B6).withOpacity(0.5),
          width: 2,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: emojis.asMap().entries.map((entry) {
          final index = entry.key;
          final emoji = entry.value;
          final delay = index * 0.2;
          final animValue = (_primaryAnimation.value + delay) % 1.0;
          
          return Transform.scale(
            scale: 1.0 + (math.sin(animValue * 2 * math.pi) * 0.2),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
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

  Widget _buildActionVerb() {
    final verb = _getActionVerb(widget.instruction);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF6B35), Color(0xFFFF8C5A)],
        ),
        borderRadius: BorderRadius.circular(25),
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
          fontSize: 32,
          fontWeight: FontWeight.bold,
          letterSpacing: 3,
        ),
      ),
    );
  }

  Widget _buildTipBadge() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE66D).withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFE66D).withOpacity(0.4),
            blurRadius: 15,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lightbulb, color: Color(0xFF0D0D1A), size: 24),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              widget.tip!,
              style: const TextStyle(
                color: Color(0xFF0D0D1A),
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildBackgroundParticles() {
    return List.generate(15, (index) {
      final offset = (index / 15);
      final animValue = (_primaryAnimation.value + offset) % 1.0;
      final x = math.sin(offset * 2 * math.pi) * 150;
      final y = -100 + (animValue * 600);
      
      return Positioned(
        left: MediaQuery.of(context).size.width / 2 + x,
        top: y,
        child: Opacity(
          opacity: (1 - animValue) * 0.6,
          child: Icon(
            _getParticleIcon(index),
            color: const Color(0xFF2EC4B6),
            size: 20 + (index % 3) * 10,
          ),
        ),
      );
    });
  }

  String _getActionType(String instruction) {
    final lower = instruction.toLowerCase();
    
    if (lower.contains('chop') || lower.contains('dice') || lower.contains('cut')) {
      return 'chop';
    } else if (lower.contains('stir') || lower.contains('mix') || lower.contains('whisk')) {
      return 'stir';
    } else if (lower.contains('heat') || lower.contains('boil') || lower.contains('warm')) {
      return 'heat';
    } else if (lower.contains('pour') || lower.contains('add')) {
      return 'pour';
    } else if (lower.contains('season') || lower.contains('sprinkle')) {
      return 'season';
    } else if (lower.contains('fry') || lower.contains('sauté') || lower.contains('pan-fry')) {
      return 'fry';
    } else if (lower.contains('bake') || lower.contains('oven')) {
      return 'bake';
    } else if (lower.contains('serve') || lower.contains('plate')) {
      return 'serve';
    } else if (lower.contains('blend') || lower.contains('puree')) {
      return 'blend';
    } else if (lower.contains('grill') || lower.contains('barbecue')) {
      return 'grill';
    } else {
      return 'cook';
    }
  }

  Color _getActionColor(String actionType) {
    switch (actionType) {
      case 'chop':
        return const Color(0xFF2EC4B6);
      case 'stir':
        return const Color(0xFFFF6B35);
      case 'heat':
      case 'boil':
        return const Color(0xFFFF3B3B);
      case 'pour':
        return const Color(0xFF4ECDC4);
      case 'season':
        return const Color(0xFFFFE66D);
      case 'fry':
        return const Color(0xFFFF8C42);
      case 'bake':
        return const Color(0xFFE63946);
      case 'serve':
        return const Color(0xFF06FFA5);
      case 'blend':
        return const Color(0xFF9D4EDD);
      case 'grill':
        return const Color(0xFFD62828);
      default:
        return const Color(0xFF2EC4B6);
    }
  }

  String _getActionVerb(String instruction) {
    final lower = instruction.toLowerCase();
    
    if (lower.contains('chop')) return 'Chop';
    if (lower.contains('dice')) return 'Dice';
    if (lower.contains('cut') || lower.contains('slice')) return 'Cut';
    if (lower.contains('stir')) return 'Stir';
    if (lower.contains('mix')) return 'Mix';
    if (lower.contains('whisk')) return 'Whisk';
    if (lower.contains('heat')) return 'Heat';
    if (lower.contains('boil')) return 'Boil';
    if (lower.contains('warm')) return 'Warm';
    if (lower.contains('pour')) return 'Pour';
    if (lower.contains('add')) return 'Add';
    if (lower.contains('season')) return 'Season';
    if (lower.contains('sprinkle')) return 'Sprinkle';
    if (lower.contains('fry')) return 'Fry';
    if (lower.contains('sauté')) return 'Sauté';
    if (lower.contains('bake')) return 'Bake';
    if (lower.contains('serve')) return 'Serve';
    if (lower.contains('plate')) return 'Plate';
    if (lower.contains('blend')) return 'Blend';
    if (lower.contains('grill')) return 'Grill';
    if (lower.contains('prepare')) return 'Prepare';
    if (lower.contains('cook')) return 'Cook';
    
    return 'Process';
  }

  List<String> _getEmojisForAction(String instruction) {
    final lower = instruction.toLowerCase();
    
    if (lower.contains('chop') || lower.contains('dice') || lower.contains('cut')) {
      return ['🔪', '🥕', '✨'];
    } else if (lower.contains('stir') || lower.contains('mix')) {
      return ['🥄', '🌀', '💫'];
    } else if (lower.contains('heat') || lower.contains('boil')) {
      return ['🔥', '💧', '♨️'];
    } else if (lower.contains('pour') || lower.contains('add')) {
      return ['💧', '➡️', '🥘'];
    } else if (lower.contains('season') || lower.contains('sprinkle')) {
      return ['🧂', '✨', '🌿'];
    } else if (lower.contains('fry') || lower.contains('sauté')) {
      return ['🍳', '🔥', '✨'];
    } else if (lower.contains('bake') || lower.contains('oven')) {
      return ['🔥', '⏰', '🍞'];
    } else if (lower.contains('serve') || lower.contains('plate')) {
      return ['🍽️', '✨', '😋'];
    } else if (lower.contains('blend') || lower.contains('puree')) {
      return ['🌀', '💨', '🥤'];
    } else if (lower.contains('grill') || lower.contains('barbecue')) {
      return ['🔥', '🍖', '🌡️'];
    } else {
      return ['👨‍🍳', '🥘', '✨'];
    }
  }

  IconData? _getIconForAction(String actionType) {
    switch (actionType) {
      case 'serve':
        return Icons.restaurant_menu;
      case 'bake':
        return Icons.local_fire_department;
      case 'blend':
        return Icons.blender;
      default:
        return null; // Use custom painter
    }
  }

  CustomPainter? _getCustomPainter(String actionType) {
    switch (actionType) {
      case 'chop':
        return ChoppingAnimationPainter(animation: _primaryAnimation);
      case 'stir':
        return StirringAnimationPainter(animation: _primaryAnimation);
      case 'heat':
        return HeatAnimationPainter(animation: _primaryAnimation);
      case 'pour':
        return PouringAnimationPainter(animation: _primaryAnimation);
      case 'season':
        return SeasoningAnimationPainter(animation: _primaryAnimation);
      case 'fry':
        return FryingAnimationPainter(animation: _primaryAnimation);
      case 'grill':
        return GrillAnimationPainter(animation: _primaryAnimation);
      default:
        return null;
    }
  }

  IconData _getParticleIcon(int index) {
    final icons = [
      Icons.star,
      Icons.favorite,
      Icons.whatshot,
      Icons.water_drop,
      Icons.eco,
    ];
    return icons[index % icons.length];
  }
}

// Custom Painters for different actions

class ChoppingAnimationPainter extends CustomPainter {
  final Animation<double> animation;

  ChoppingAnimationPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Knife (animated up-down)
    final knifeY = size.height * 0.2 + (math.sin(animation.value * 2 * math.pi) * 15);
    final knifePath = Path();
    knifePath.moveTo(size.width * 0.4, knifeY);
    knifePath.lineTo(size.width * 0.5, knifeY + 30);
    knifePath.lineTo(size.width * 0.3, knifeY + 30);
    knifePath.close();
    canvas.drawPath(knifePath, fillPaint);

    // Cutting board
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.15, size.height * 0.6, size.width * 0.7, size.height * 0.25),
        const Radius.circular(8),
      ),
      paint,
    );

    // Food pieces
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(size.width * (0.3 + i * 0.2), size.height * 0.72),
        8,
        fillPaint,
      );
    }
  }

  @override
  bool shouldRepaint(ChoppingAnimationPainter oldDelegate) => true;
}

class StirringAnimationPainter extends CustomPainter {
  final Animation<double> animation;

  StirringAnimationPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Bowl
    final bowlPath = Path();
    bowlPath.moveTo(size.width * 0.2, size.height * 0.5);
    bowlPath.quadraticBezierTo(
      size.width * 0.2, size.height * 0.8,
      size.width * 0.5, size.height * 0.85,
    );
    bowlPath.quadraticBezierTo(
      size.width * 0.8, size.height * 0.8,
      size.width * 0.8, size.height * 0.5,
    );
    canvas.drawPath(bowlPath, paint);

    // Rotating spoon
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.6);
    canvas.rotate(animation.value * 2 * math.pi);
    
    final spoonPath = Path();
    spoonPath.moveTo(0, -size.height * 0.35);
    spoonPath.lineTo(0, 0);
    spoonPath.addOval(Rect.fromCenter(
      center: const Offset(0, 5),
      width: 20,
      height: 15,
    ));
    canvas.drawPath(spoonPath, paint);
    
    canvas.restore();
  }

  @override
  bool shouldRepaint(StirringAnimationPainter oldDelegate) => true;
}

class HeatAnimationPainter extends CustomPainter {
  final Animation<double> animation;

  HeatAnimationPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Animated flames
    for (var i = 0; i < 3; i++) {
      final offset = i * size.width * 0.25;
      final flameHeight = size.height * 0.5 * (1 + math.sin(animation.value * math.pi * 2 + i) * 0.3);
      
      final flamePath = Path();
      flamePath.moveTo(size.width * 0.25 + offset, size.height * 0.7);
      flamePath.quadraticBezierTo(
        size.width * 0.2 + offset, size.height * 0.7 - flameHeight * 0.5,
        size.width * 0.25 + offset, size.height * 0.7 - flameHeight,
      );
      flamePath.quadraticBezierTo(
        size.width * 0.3 + offset, size.height * 0.7 - flameHeight * 0.5,
        size.width * 0.25 + offset, size.height * 0.7,
      );
      
      canvas.drawPath(flamePath, paint..color = Colors.white.withOpacity(0.8));
    }
  }

  @override
  bool shouldRepaint(HeatAnimationPainter oldDelegate) => true;
}

class PouringAnimationPainter extends CustomPainter {
  final Animation<double> animation;

  PouringAnimationPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Container (tilted)
    canvas.save();
    canvas.translate(size.width * 0.3, size.height * 0.25);
    canvas.rotate(-0.4);
    
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width * 0.3, size.height * 0.4),
        const Radius.circular(8),
      ),
      paint,
    );
    canvas.restore();

    // Animated liquid stream
    final streamPaint = Paint()
      ..color = Colors.white.withOpacity(0.7 + animation.value * 0.3)
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final streamPath = Path();
    streamPath.moveTo(size.width * 0.48, size.height * 0.4);
    streamPath.quadraticBezierTo(
      size.width * 0.53, size.height * 0.6,
      size.width * 0.58, size.height * 0.75,
    );
    canvas.drawPath(streamPath, streamPaint);

    // Bowl
    final bowlPath = Path();
    bowlPath.moveTo(size.width * 0.5, size.height * 0.75);
    bowlPath.lineTo(size.width * 0.7, size.height * 0.75);
    bowlPath.lineTo(size.width * 0.65, size.height * 0.88);
    bowlPath.lineTo(size.width * 0.55, size.height * 0.88);
    bowlPath.close();
    canvas.drawPath(bowlPath, paint);
  }

  @override
  bool shouldRepaint(PouringAnimationPainter oldDelegate) => true;
}

class SeasoningAnimationPainter extends CustomPainter {
  final Animation<double> animation;

  SeasoningAnimationPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;

    // Salt shaker
    final shakerPath = Path();
    shakerPath.moveTo(size.width * 0.35, size.height * 0.25);
    shakerPath.lineTo(size.width * 0.65, size.height * 0.25);
    shakerPath.lineTo(size.width * 0.7, size.height * 0.55);
    shakerPath.lineTo(size.width * 0.3, size.height * 0.55);
    shakerPath.close();
    canvas.drawPath(shakerPath, paint);

    // Cap
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width * 0.32, size.height * 0.15, size.width * 0.36, size.height * 0.1),
        const Radius.circular(5),
      ),
      paint,
    );

    // Animated particles
    final particlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 8; i++) {
      final offset = (animation.value + i * 0.15) % 1.0;
      final x = size.width * 0.5 + (i - 4) * size.width * 0.04;
      final y = size.height * 0.55 + offset * size.height * 0.35;
      
      canvas.drawCircle(
        Offset(x, y),
        2.5,
        particlePaint..color = Colors.white.withOpacity(1 - offset),
      );
    }
  }

  @override
  bool shouldRepaint(SeasoningAnimationPainter oldDelegate) => true;
}

class FryingAnimationPainter extends CustomPainter {
  final Animation<double> animation;

  FryingAnimationPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Pan
    final panPath = Path();
    panPath.moveTo(size.width * 0.2, size.height * 0.5);
    panPath.lineTo(size.width * 0.15, size.height * 0.7);
    panPath.lineTo(size.width * 0.85, size.height * 0.7);
    panPath.lineTo(size.width * 0.8, size.height * 0.5);
    panPath.close();
    canvas.drawPath(panPath, paint);

    // Handle
    canvas.drawLine(
      Offset(size.width * 0.85, size.height * 0.6),
      Offset(size.width * 0.95, size.height * 0.65),
      paint,
    );

    // Animated sizzle lines
    for (var i = 0; i < 5; i++) {
      final x = size.width * (0.25 + i * 0.15);
      final yOffset = math.sin(animation.value * math.pi * 2 + i) * 8;
      final opacity = 0.5 + math.sin(animation.value * math.pi * 2 + i) * 0.5;
      
      canvas.drawLine(
        Offset(x, size.height * 0.3 + yOffset),
        Offset(x, size.height * 0.42 + yOffset),
        paint..color = Colors.white.withOpacity(opacity),
      );
    }
  }

  @override
  bool shouldRepaint(FryingAnimationPainter oldDelegate) => true;
}

class GrillAnimationPainter extends CustomPainter {
  final Animation<double> animation;

  GrillAnimationPainter({required this.animation}) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Grill grates
    for (var i = 0; i < 5; i++) {
      final y = size.height * (0.5 + i * 0.08);
      canvas.drawLine(
        Offset(size.width * 0.2, y),
        Offset(size.width * 0.8, y),
        paint,
      );
    }

    // Food item
    final foodPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.4),
        width: size.width * 0.3,
        height: size.height * 0.15,
      ),
      foodPaint,
    );

    // Smoke particles
    for (var i = 0; i < 4; i++) {
      final offset = (animation.value + i * 0.25) % 1.0;
      final x = size.width * (0.4 + i * 0.07) + math.sin(offset * math.pi) * 10;
      final y = size.height * 0.3 - offset * size.height * 0.25;
      
      canvas.drawCircle(
        Offset(x, y),
        5 * (1 - offset),
        Paint()
          ..color = Colors.white.withOpacity(0.6 * (1 - offset))
          ..style = PaintingStyle.fill,
      );
    }
  }

  @override
  bool shouldRepaint(GrillAnimationPainter oldDelegate) => true;
}
