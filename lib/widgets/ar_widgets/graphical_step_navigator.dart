import 'package:flutter/material.dart';
import '../../models/ar_models.dart';

/// Graphical step navigator showing all steps with icons
class GraphicalStepNavigator extends StatelessWidget {
  final List<RecipeStep> steps;
  final int currentStepIndex;
  final List<bool> completionStatus;
  final Function(int) onStepTap;

  const GraphicalStepNavigator({
    Key? key,
    required this.steps,
    required this.currentStepIndex,
    required this.completionStatus,
    required this.onStepTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: steps.length,
        itemBuilder: (context, index) {
          final isCompleted = completionStatus[index];
          final isCurrent = index == currentStepIndex;
          
          return GestureDetector(
            onTap: () => onStepTap(index),
            child: Container(
              width: 80,
              margin: const EdgeInsets.only(right: 12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Step icon
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: isCurrent
                            ? [const Color(0xFF2EC4B6), const Color(0xFF1A9B8F)]
                            : isCompleted
                                ? [const Color(0xFF4CAF50), const Color(0xFF388E3C)]
                                : [Colors.grey.shade700, Colors.grey.shade800],
                      ),
                      border: Border.all(
                        color: isCurrent ? Colors.white : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: isCurrent
                          ? [
                              BoxShadow(
                                color: const Color(0xFF2EC4B6).withOpacity(0.5),
                                blurRadius: 15,
                                spreadRadius: 3,
                              ),
                            ]
                          : [],
                    ),
                    child: Center(
                      child: isCompleted
                          ? const Icon(
                              Icons.check_circle,
                              color: Colors.white,
                              size: 32,
                            )
                          : Text(
                              '${index + 1}',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: isCurrent ? 24 : 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Step number label
                  Text(
                    'Step ${index + 1}',
                    style: TextStyle(
                      color: isCurrent
                          ? const Color(0xFF2EC4B6)
                          : isCompleted
                              ? Colors.green
                              : Colors.white60,
                      fontSize: 11,
                      fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Mini step preview card
class MiniStepPreview extends StatelessWidget {
  final RecipeStep step;
  final bool isCompleted;
  final bool isCurrent;

  const MiniStepPreview({
    Key? key,
    required this.step,
    required this.isCompleted,
    required this.isCurrent,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isCurrent
            ? const Color(0xFF2EC4B6).withOpacity(0.2)
            : Colors.black.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isCurrent
              ? const Color(0xFF2EC4B6)
              : isCompleted
                  ? Colors.green
                  : Colors.white24,
          width: 2,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isCompleted
                ? Icons.check_circle
                : isCurrent
                    ? Icons.play_circle_filled
                    : Icons.radio_button_unchecked,
            color: isCurrent
                ? const Color(0xFF2EC4B6)
                : isCompleted
                    ? Colors.green
                    : Colors.white60,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              step.instruction,
              style: TextStyle(
                color: isCurrent ? Colors.white : Colors.white70,
                fontSize: 14,
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// AR Step Progress Bar
class ARStepProgressBar extends StatelessWidget {
  final int totalSteps;
  final int completedSteps;
  final int currentStep;

  const ARStepProgressBar({
    Key? key,
    required this.totalSteps,
    required this.completedSteps,
    required this.currentStep,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final progress = completedSteps / totalSteps;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '$completedSteps / $totalSteps',
                style: TextStyle(
                  color: const Color(0xFF2EC4B6),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: progress,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF2EC4B6), Color(0xFF1A9B8F)],
                    ),
                    borderRadius: BorderRadius.circular(4),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2EC4B6).withOpacity(0.5),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            '${(progress * 100).toInt()}% Complete',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
