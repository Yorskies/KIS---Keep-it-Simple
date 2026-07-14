import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/task_model.dart';

class TaskListCard extends StatelessWidget {
  const TaskListCard({
    super.key,
    required this.tasks,
    required this.onTaskTapped,
    required this.animation,
    required this.animationController,
  });

  final List<StretchTask> tasks;
  final Function(StretchTask task) onTaskTapped;
  final Animation<double> animation;
  final AnimationController animationController;

  // Map IconLabel enum to actual IconData
  static const Map<IconLabel, IconData> _iconMap = {
    IconLabel.fitnessCenter: Icons.fitness_center,
    IconLabel.selfImprovement: Icons.self_improvement,
    IconLabel.spa: Icons.spa,
  };

  // Different accent colors for each task row indicator
  static const List<Color> _indicatorColors = [
    Color(0xFF87A0E5), // Blue
    Color(0xFFF56E98), // Pink
    Color(0xFFF1B440), // Gold
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animationController,
      builder: (context, child) {
        return FadeTransition(
          opacity: animation,
          child: Transform(
            transform: Matrix4.translationValues(
              0.0,
              30 * (1.0 - animation.value),
              0.0,
            ),
            child: Padding(
              padding: const EdgeInsets.only(
                left: 24,
                right: 24,
                top: 8,
                bottom: 18,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      offset: const Offset(1.1, 1.1),
                      blurRadius: 10.0,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(
                          left: 16,
                          bottom: 8,
                          top: 4,
                        ),
                        child: Text(
                          'Today\'s Stretches',
                          style: AppTheme.title.copyWith(
                            color: AppTheme.textSecondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      ...List.generate(tasks.length, (index) {
                        final task = tasks[index];
                        final color = _indicatorColors[
                            index % _indicatorColors.length];
                        return _buildTaskRow(task, color);
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTaskRow(StretchTask task, Color indicatorColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          splashColor: AppTheme.accentSecondary.withValues(alpha: 0.1),
          onTap: () => onTaskTapped(task),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            child: Row(
              children: [
                // Vertical color indicator bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  height: 40,
                  width: 3,
                  decoration: BoxDecoration(
                    color: task.isCompleted
                        ? indicatorColor
                        : indicatorColor.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 12),
                // Exercise icon
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: task.isCompleted
                        ? indicatorColor.withValues(alpha: 0.2)
                        : AppTheme.cardBackgroundLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _iconMap[task.icon] ?? Icons.fitness_center,
                    color: task.isCompleted
                        ? indicatorColor
                        : AppTheme.textMuted,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 16),
                // Exercise name
                Expanded(
                  child: Text(
                    task.name,
                    style: TextStyle(
                      fontFamily: AppTheme.fontName,
                      fontWeight: FontWeight.w500,
                      fontSize: 16,
                      color: task.isCompleted
                          ? AppTheme.textPrimary
                          : AppTheme.textSecondary,
                      decoration: task.isCompleted
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: AppTheme.textMuted,
                    ),
                  ),
                ),
                // Custom checkbox
                _CustomCheckbox(
                  isChecked: task.isCompleted,
                  color: indicatorColor,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CustomCheckbox extends StatelessWidget {
  const _CustomCheckbox({
    required this.isChecked,
    required this.color,
  });

  final bool isChecked;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: isChecked ? color : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isChecked ? color : AppTheme.textMuted.withValues(alpha: 0.5),
          width: 2,
        ),
        boxShadow: isChecked
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : [],
      ),
      child: AnimatedScale(
        scale: isChecked ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: const Icon(
          Icons.check_rounded,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }
}
