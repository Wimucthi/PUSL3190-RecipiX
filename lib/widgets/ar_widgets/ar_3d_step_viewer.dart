import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'dart:math' as math;

/// Enhanced AR Step Viewer with 3D Model Background
/// Displays a 3D industrial kitchen model with graphical step instructions overlaid
class AR3DStepViewer extends StatefulWidget {
  final String instruction;
  final int stepNumber;
  final String? tip;
  final VoidCallback? onClose;

  const AR3DStepViewer({
    Key? key,
    required this.instruction,
    required this.stepNumber,
    this.tip,
    this.onClose,
  }) : super(key: key);

  @override
  State<AR3DStepViewer> createState() => _AR3DStepViewerState();
}

class _AR3DStepViewerState extends State<AR3DStepViewer>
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
    // HTML for Sketchfab 3D model embed
    final sketchfabHtml = '''
    <!DOCTYPE html>
    <html>
      <head>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
          body { margin: 0; padding: 0; overflow: hidden; }
          iframe { border: none; width: 100vw; height: 100vh; }
        </style>
      </head>
      <body>
        <iframe 
          title="Industrial Kitchen" 
          frameborder="0" 
          allowfullscreen 
          mozallowfullscreen="true" 
          webkitallowfullscreen="true" 
          allow="autoplay; fullscreen; xr-spatial-tracking" 
          xr-spatial-tracking 
          execution-while-out-of-viewport 
          execution-while-not-rendered 
          web-share 
          src="https://sketchfab.com/models/731111649e2e4fb38d823726fd9108a3/embed?autostart=1&transparent=1&ui_controls=1&ui_infos=0&ui_stop=0&ui_inspector=0&ui_hint=0">
        </iframe>
      </body>
    </html>
    ''';

    return Stack(
      children: [
        // 3D Model Background (Industrial Kitchen from Sketchfab)
        Positioned.fill(
          child: WebViewWidget(
            controller: WebViewController()
              ..setJavaScriptMode(JavaScriptMode.unrestricted)
              ..setBackgroundColor(Colors.transparent)
              ..loadHtmlString(sketchfabHtml),
          ),
        ),

        // Dark overlay for better text visibility
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.4),
                  Colors.black.withOpacity(0.6),
                ],
              ),
            ),
          ),
        ),

        // Graphical Step Content
        Positioned.fill(
          child: AnimatedBuilder(
            animation: Listenable.merge([
              _primaryAnimation,
              _pulseAnimation,
              _floatAnimation,
            ]),
            builder: (context, child) {
              return SafeArea(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Step number badge
                    _buildStepBadge(),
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
              );
            },
          ),
        ),

        // Close button
        if (widget.onClose != null)
          Positioned(
            top: 16,
            right: 16,
            child: SafeArea(
              child: ElevatedButton.icon(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close, size: 18),
                label: const Text('Close'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ),
      ],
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
              color: const Color(0xFF2EC4B6).withOpacity(0.6),
              blurRadius: 25,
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

  Widget _buildEmojiRepresentation() {
    final emojis = _getEmojisForAction(widget.instruction);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: const Color(0xFF2EC4B6).withOpacity(0.6),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2EC4B6).withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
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
                style: const TextStyle(fontSize: 56),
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
            color: const Color(0xFFFF6B35).withOpacity(0.6),
            blurRadius: 20,
            spreadRadius: 5,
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
        color: const Color(0xFFFFE66D).withOpacity(0.95),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFE66D).withOpacity(0.5),
            blurRadius: 20,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.lightbulb, color: Color(0xFF0D0D1A), size: 26),
          const SizedBox(width: 10),
          Flexible(
            child: Text(
              widget.tip!,
              style: const TextStyle(
                color: Color(0xFF0D0D1A),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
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
    } else if (lower.contains('peel')) {
      return ['🥔', '🔪', '✨'];
    } else if (lower.contains('wash') || lower.contains('rinse')) {
      return ['💧', '🌊', '✨'];
    } else if (lower.contains('marinate')) {
      return ['🥣', '🧂', '⏰'];
    } else if (lower.contains('drain')) {
      return ['💧', '⬇️', '🍝'];
    } else if (lower.contains('simmer')) {
      return ['🔥', '♨️', '🥘'];
    } else if (lower.contains('garnish')) {
      return ['🌿', '✨', '🍽️'];
    } else if (lower.contains('knead')) {
      return ['👐', '🍞', '💪'];
    } else if (lower.contains('roll')) {
      return ['🤲', '🍪', '✨'];
    } else {
      return ['👨‍🍳', '🥘', '✨'];
    }
  }
}
