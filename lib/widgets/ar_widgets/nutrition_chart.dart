import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../../models/ar_models.dart';

class NutritionChart extends StatelessWidget {
  final NutritionInfo nutrition;

  const NutritionChart({
    Key? key,
    required this.nutrition,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Calorie Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xFF2EC4B6),
                Color(0xFF1A9B8F),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2EC4B6).withOpacity(0.3),
                blurRadius: 15,
                spreadRadius: 2,
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'Total Calories',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${nutrition.calories}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'kcal',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Macros Title
        const Align(
          alignment: Alignment.centerLeft,
          child: Text(
            'Macronutrients',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Pie Chart and Legend
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Pie Chart
            SizedBox(
              width: 150,
              height: 150,
              child: CustomPaint(
                painter: PieChartPainter(
                  protein: nutrition.protein,
                  carbs: nutrition.carbs,
                  fat: nutrition.fat,
                ),
              ),
            ),
            
            const SizedBox(width: 24),
            
            // Legend
            Expanded(
              child: Column(
                children: [
                  _buildMacroItem(
                    'Protein',
                    nutrition.protein,
                    nutrition.totalMacros,
                    const Color(0xFF2EC4B6),
                  ),
                  const SizedBox(height: 12),
                  _buildMacroItem(
                    'Carbs',
                    nutrition.carbs,
                    nutrition.totalMacros,
                    const Color(0xFFFF6B35),
                  ),
                  const SizedBox(height: 12),
                  _buildMacroItem(
                    'Fat',
                    nutrition.fat,
                    nutrition.totalMacros,
                    const Color(0xFFFFE66D),
                  ),
                ],
              ),
            ),
          ],
        ),
        
        const SizedBox(height: 24),
        
        // Fiber Card
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A2E),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: const Color(0xFF2EC4B6).withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: const Color(0xFF2EC4B6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.eco,
                  color: Color(0xFF2EC4B6),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Dietary Fiber',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${nutrition.fiber}g',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMacroItem(String name, double value, double total, Color color) {
    final percentage = (value / total * 100).toInt();
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),
            Text(
              '${value.toInt()}g',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: value / total,
            backgroundColor: Colors.white12,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$percentage%',
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class PieChartPainter extends CustomPainter {
  final double protein;
  final double carbs;
  final double fat;

  PieChartPainter({
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2;
    final total = protein + carbs + fat;

    double startAngle = -math.pi / 2; // Start from top

    // Draw Protein
    final proteinSweep = (protein / total) * 2 * math.pi;
    final proteinPaint = Paint()
      ..color = const Color(0xFF2EC4B6)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      proteinSweep,
      true,
      proteinPaint,
    );
    startAngle += proteinSweep;

    // Draw Carbs
    final carbsSweep = (carbs / total) * 2 * math.pi;
    final carbsPaint = Paint()
      ..color = const Color(0xFFFF6B35)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      carbsSweep,
      true,
      carbsPaint,
    );
    startAngle += carbsSweep;

    // Draw Fat
    final fatSweep = (fat / total) * 2 * math.pi;
    final fatPaint = Paint()
      ..color = const Color(0xFFFFE66D)
      ..style = PaintingStyle.fill;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      fatSweep,
      true,
      fatPaint,
    );

    // Draw center circle for donut effect
    final centerCirclePaint = Paint()
      ..color = const Color(0xFF0D0D1A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius * 0.5, centerCirclePaint);
  }

  @override
  bool shouldRepaint(PieChartPainter oldDelegate) {
    return oldDelegate.protein != protein ||
        oldDelegate.carbs != carbs ||
        oldDelegate.fat != fat;
  }
}
