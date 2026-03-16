import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Widget that displays graphical action icons for cooking steps
class ActionIconWidget extends StatefulWidget {
  final String action;
  final Color color;
  final double size;

  const ActionIconWidget({
    Key? key,
    required this.action,
    this.color = const Color(0xFF2EC4B6),
    this.size = 80.0,
  }) : super(key: key);

  @override
  State<ActionIconWidget> createState() => _ActionIconWidgetState();
}

class _ActionIconWidgetState extends State<ActionIconWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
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
        return Container(
          width: widget.size,
          height: widget.size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                widget.color.withOpacity(0.8),
                widget.color.withOpacity(0.4),
              ],
            ),
            boxShadow: [
              BoxShadow(
                color: widget.color.withOpacity(0.5),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Pulsing ring
              Container(
                width: widget.size * (1 + _animation.value * 0.2),
                height: widget.size * (1 + _animation.value * 0.2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: widget.color.withOpacity(0.3 * (1 - _animation.value)),
                    width: 3,
                  ),
                ),
              ),
              // Main icon
              _getActionIcon(),
            ],
          ),
        );
      },
    );
  }

  Widget _getActionIcon() {
    final actionLower = widget.action.toLowerCase();

    if (actionLower.contains('chop') || actionLower.contains('cut') || actionLower.contains('dice')) {
      return _buildChoppingIcon();
    } else if (actionLower.contains('stir') || actionLower.contains('mix')) {
      return _buildStirringIcon();
    } else if (actionLower.contains('heat') || actionLower.contains('boil')) {
      return _buildHeatIcon();
    } else if (actionLower.contains('pour') || actionLower.contains('add')) {
      return _buildPouringIcon();
    } else if (actionLower.contains('season') || actionLower.contains('sprinkle')) {
      return _buildSeasoningIcon();
    } else if (actionLower.contains('fry') || actionLower.contains('sauté')) {
      return _buildFryingIcon();
    } else if (actionLower.contains('bake') || actionLower.contains('oven')) {
      return Icon(Icons.local_fire_department, size: widget.size * 0.5, color: Colors.white);
    } else if (actionLower.contains('serve') || actionLower.contains('plate')) {
      return Icon(Icons.restaurant_menu, size: widget.size * 0.5, color: Colors.white);
    } else {
      return Icon(Icons.touch_app, size: widget.size * 0.5, color: Colors.white);
    }
  }

  Widget _buildChoppingIcon() {
    return CustomPaint(
      size: Size(widget.size * 0.6, widget.size * 0.6),
      painter: ChoppingIconPainter(
        animation: _animation,
        color: Colors.white,
      ),
    );
  }

  Widget _buildStirringIcon() {
    return CustomPaint(
      size: Size(widget.size * 0.6, widget.size * 0.6),
      painter: StirringIconPainter(
        animation: _animation,
        color: Colors.white,
      ),
    );
  }

  Widget _buildHeatIcon() {
    return CustomPaint(
      size: Size(widget.size * 0.6, widget.size * 0.6),
      painter: HeatIconPainter(
        animation: _animation,
        color: Colors.white,
      ),
    );
  }

  Widget _buildPouringIcon() {
    return CustomPaint(
      size: Size(widget.size * 0.6, widget.size * 0.6),
      painter: PouringIconPainter(
        animation: _animation,
        color: Colors.white,
      ),
    );
  }

  Widget _buildSeasoningIcon() {
    return CustomPaint(
      size: Size(widget.size * 0.6, widget.size * 0.6),
      painter: SeasoningIconPainter(
        animation: _animation,
        color: Colors.white,
      ),
    );
  }

  Widget _buildFryingIcon() {
    return CustomPaint(
      size: Size(widget.size * 0.6, widget.size * 0.6),
      painter: FryingIconPainter(
        animation: _animation,
        color: Colors.white,
      ),
    );
  }
}

// Custom Painter for Chopping Icon
class ChoppingIconPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  ChoppingIconPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Cutting board
    final boardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.1, size.height * 0.6, size.width * 0.8, size.height * 0.3),
      const Radius.circular(5),
    );
    canvas.drawRRect(boardRect, paint);

    // Knife
    final knifeOffset = animation.value * 10;
    final knifePath = Path();
    knifePath.moveTo(size.width * 0.4, size.height * 0.2 - knifeOffset);
    knifePath.lineTo(size.width * 0.5, size.height * 0.5 - knifeOffset);
    knifePath.lineTo(size.width * 0.3, size.height * 0.5 - knifeOffset);
    knifePath.close();
    canvas.drawPath(knifePath, fillPaint);

    // Food item
    canvas.drawCircle(
      Offset(size.width * 0.6, size.height * 0.7),
      size.width * 0.1,
      paint,
    );
  }

  @override
  bool shouldRepaint(ChoppingIconPainter oldDelegate) => true;
}

// Custom Painter for Stirring Icon
class StirringIconPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  StirringIconPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Bowl
    final bowlPath = Path();
    bowlPath.moveTo(size.width * 0.2, size.height * 0.5);
    bowlPath.quadraticBezierTo(
      size.width * 0.2, size.height * 0.8,
      size.width * 0.5, size.height * 0.9,
    );
    bowlPath.quadraticBezierTo(
      size.width * 0.8, size.height * 0.8,
      size.width * 0.8, size.height * 0.5,
    );
    canvas.drawPath(bowlPath, paint);

    // Spoon (rotating)
    final angle = animation.value * math.pi * 2;
    canvas.save();
    canvas.translate(size.width * 0.5, size.height * 0.6);
    canvas.rotate(angle);
    
    final spoonPath = Path();
    spoonPath.moveTo(0, -size.height * 0.3);
    spoonPath.lineTo(0, size.height * 0.1);
    spoonPath.addOval(Rect.fromCenter(
      center: Offset(0, size.height * 0.15),
      width: size.width * 0.15,
      height: size.height * 0.1,
    ));
    canvas.drawPath(spoonPath, paint);
    
    canvas.restore();

    // Circular motion indicator
    final circlePaint = Paint()
      ..color = color.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.6),
      size.width * 0.25,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(StirringIconPainter oldDelegate) => true;
}

// Custom Painter for Heat Icon
class HeatIconPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  HeatIconPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // Draw flames
    for (var i = 0; i < 3; i++) {
      final offset = i * size.width * 0.3;
      final flameHeight = size.height * 0.7 * (1 + math.sin(animation.value * math.pi * 2 + i) * 0.2);
      
      final flamePath = Path();
      flamePath.moveTo(size.width * 0.2 + offset, size.height * 0.8);
      flamePath.quadraticBezierTo(
        size.width * 0.15 + offset, size.height * 0.8 - flameHeight * 0.5,
        size.width * 0.2 + offset, size.height * 0.8 - flameHeight,
      );
      flamePath.quadraticBezierTo(
        size.width * 0.25 + offset, size.height * 0.8 - flameHeight * 0.5,
        size.width * 0.2 + offset, size.height * 0.8,
      );
      
      canvas.drawPath(flamePath, paint);
    }
  }

  @override
  bool shouldRepaint(HeatIconPainter oldDelegate) => true;
}

// Custom Painter for Pouring Icon
class PouringIconPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  PouringIconPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Container (tilted)
    canvas.save();
    canvas.translate(size.width * 0.3, size.height * 0.3);
    canvas.rotate(-0.3);
    
    final containerRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width * 0.3, size.height * 0.4),
      const Radius.circular(5),
    );
    canvas.drawRRect(containerRect, paint);
    canvas.restore();

    // Liquid stream
    final streamPaint = Paint()
      ..color = color
      ..strokeWidth = 4 + animation.value * 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final streamPath = Path();
    streamPath.moveTo(size.width * 0.5, size.height * 0.4);
    streamPath.quadraticBezierTo(
      size.width * 0.55, size.height * 0.6,
      size.width * 0.6, size.height * 0.8,
    );
    canvas.drawPath(streamPath, streamPaint);

    // Receiving bowl
    final bowlPath = Path();
    bowlPath.moveTo(size.width * 0.5, size.height * 0.8);
    bowlPath.lineTo(size.width * 0.7, size.height * 0.8);
    bowlPath.lineTo(size.width * 0.65, size.height * 0.95);
    bowlPath.lineTo(size.width * 0.55, size.height * 0.95);
    bowlPath.close();
    canvas.drawPath(bowlPath, paint);
  }

  @override
  bool shouldRepaint(PouringIconPainter oldDelegate) => true;
}

// Custom Painter for Seasoning Icon
class SeasoningIconPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  SeasoningIconPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Salt shaker
    final shakerPath = Path();
    shakerPath.moveTo(size.width * 0.4, size.height * 0.3);
    shakerPath.lineTo(size.width * 0.6, size.height * 0.3);
    shakerPath.lineTo(size.width * 0.65, size.height * 0.6);
    shakerPath.lineTo(size.width * 0.35, size.height * 0.6);
    shakerPath.close();
    canvas.drawPath(shakerPath, paint);

    // Cap
    final capRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(size.width * 0.38, size.height * 0.2, size.width * 0.24, size.height * 0.1),
      const Radius.circular(3),
    );
    canvas.drawRRect(capRect, paint);

    // Falling particles
    final particlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    for (var i = 0; i < 5; i++) {
      final offset = (animation.value + i * 0.2) % 1.0;
      canvas.drawCircle(
        Offset(
          size.width * 0.5 + (i - 2) * size.width * 0.05,
          size.height * 0.6 + offset * size.height * 0.3,
        ),
        2,
        particlePaint,
      );
    }
  }

  @override
  bool shouldRepaint(SeasoningIconPainter oldDelegate) => true;
}

// Custom Painter for Frying Icon
class FryingIconPainter extends CustomPainter {
  final Animation<double> animation;
  final Color color;

  FryingIconPainter({required this.animation, required this.color})
      : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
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

    // Sizzle lines
    final sizzlePaint = Paint()
      ..color = color.withOpacity(0.6 + animation.value * 0.4)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < 4; i++) {
      final x = size.width * (0.3 + i * 0.15);
      final yOffset = math.sin(animation.value * math.pi * 2 + i) * 5;
      canvas.drawLine(
        Offset(x, size.height * 0.35 + yOffset),
        Offset(x, size.height * 0.45 + yOffset),
        sizzlePaint,
      );
    }
  }

  @override
  bool shouldRepaint(FryingIconPainter oldDelegate) => true;
}
