import 'package:flutter/material.dart';

/// Swipeable instruction card with gesture support
class SwipeableInstructionCard extends StatefulWidget {
  final String instruction;
  final String? tip;
  final int stepNumber;
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;
  final bool canSwipeLeft;
  final bool canSwipeRight;

  const SwipeableInstructionCard({
    Key? key,
    required this.instruction,
    this.tip,
    required this.stepNumber,
    required this.onSwipeLeft,
    required this.onSwipeRight,
    this.canSwipeLeft = true,
    this.canSwipeRight = true,
  }) : super(key: key);

  @override
  State<SwipeableInstructionCard> createState() => _SwipeableInstructionCardState();
}

class _SwipeableInstructionCardState extends State<SwipeableInstructionCard>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  void _handleDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dx;
      _dragOffset = _dragOffset.clamp(-150.0, 150.0);
    });
  }

  void _handleDragEnd(DragEndDetails details) {
    if (_dragOffset > 100 && widget.canSwipeRight) {
      widget.onSwipeRight();
      _resetDrag();
    } else if (_dragOffset < -100 && widget.canSwipeLeft) {
      widget.onSwipeLeft();
      _resetDrag();
    } else {
      _resetDrag();
    }
  }

  void _resetDrag() {
    setState(() {
      _dragOffset = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    return GestureDetector(
      onHorizontalDragUpdate: _handleDragUpdate,
      onHorizontalDragEnd: _handleDragEnd,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Left swipe indicator
          if (_dragOffset < -50)
            Positioned(
              left: 20,
              child: Icon(
                Icons.arrow_back,
                color: const Color(0xFF2EC4B6).withOpacity((_dragOffset.abs() - 50) / 50),
                size: 40,
              ),
            ),
          
          // Right swipe indicator
          if (_dragOffset > 50)
            Positioned(
              right: 20,
              child: Icon(
                Icons.arrow_forward,
                color: const Color(0xFF2EC4B6).withOpacity((_dragOffset.abs() - 50) / 50),
                size: 40,
              ),
            ),
          
          // Main card
          Transform.translate(
            offset: Offset(_dragOffset, 0),
            child: Transform.rotate(
              angle: _dragOffset / screenWidth * 0.1,
              child: Container(
                width: screenWidth - 40,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF1A1A2E),
                      const Color(0xFF16213E),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF2EC4B6).withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2EC4B6).withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF2EC4B6).withOpacity(0.5),
                                blurRadius: 10,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                          child: Center(
                            child: Text(
                              '${widget.stepNumber}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 24,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Step ${widget.stepNumber}',
                            style: const TextStyle(
                              color: Color(0xFFFFE66D),
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        // Swipe hint
                        Row(
                          children: [
                            Icon(
                              Icons.swipe,
                              color: Colors.white.withOpacity(0.3),
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Swipe',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.3),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.instruction,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        height: 1.5,
                      ),
                    ),
                    if (widget.tip != null) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE66D).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFFFFE66D).withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.lightbulb,
                              color: Color(0xFFFFE66D),
                              size: 24,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                widget.tip!,
                                style: const TextStyle(
                                  color: Color(0xFFFFE66D),
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated action hint overlay
class ActionHintOverlay extends StatefulWidget {
  final String action;
  final IconData icon;
  final Color color;

  const ActionHintOverlay({
    Key? key,
    required this.action,
    required this.icon,
    this.color = const Color(0xFF2EC4B6),
  }) : super(key: key);

  @override
  State<ActionHintOverlay> createState() => _ActionHintOverlayState();
}

class _ActionHintOverlayState extends State<ActionHintOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                color: widget.color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: widget.color,
                  width: 2,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(widget.icon, color: widget.color, size: 28),
                  const SizedBox(width: 12),
                  Text(
                    widget.action,
                    style: TextStyle(
                      color: widget.color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
