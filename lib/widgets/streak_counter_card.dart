import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_theme.dart';

class StreakCounterCard extends StatelessWidget {
  const StreakCounterCard({
    super.key,
    required this.streak,
    required this.completedCount,
    required this.totalCount,
    required this.animation,
    required this.animationController,
  });

  final int streak;
  final int completedCount;
  final int totalCount;
  final Animation<double> animation;
  final AnimationController animationController;

  @override
  Widget build(BuildContext context) {
    final progress = totalCount > 0 ? completedCount / totalCount : 0.0;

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
                top: 16,
                bottom: 12,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.cardBackground,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(8.0),
                    bottomLeft: Radius.circular(8.0),
                    bottomRight: Radius.circular(8.0),
                    topRight: Radius.circular(68.0),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      offset: const Offset(1.1, 1.1),
                      blurRadius: 10.0,
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      // Left side: streak info
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Streak',
                              style: AppTheme.caption.copyWith(
                                color: AppTheme.textMuted,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  '🔥',
                                  style: TextStyle(
                                    fontSize: 28 * animation.value,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  '${(streak * animation.value).toInt()}',
                                  style: AppTheme.displayLarge.copyWith(
                                    fontSize: 40,
                                    color: AppTheme.streakFire,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Text(
                                    'days',
                                    style: AppTheme.subtitle.copyWith(
                                      color: AppTheme.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '$completedCount/$totalCount completed today',
                              style: AppTheme.caption.copyWith(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Right side: circular progress
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Background ring
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  width: 4,
                                  color: AppTheme.accentPrimary
                                      .withValues(alpha: 0.2),
                                ),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    '$completedCount',
                                    style: AppTheme.headline.copyWith(
                                      color: AppTheme.accentSecondary,
                                      fontSize: 28,
                                    ),
                                  ),
                                  Text(
                                    'of $totalCount',
                                    style: AppTheme.caption.copyWith(
                                      color: AppTheme.textMuted,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Animated arc
                            CustomPaint(
                              painter: _ProgressArcPainter(
                                progress: progress * animation.value,
                                colors: const [
                                  AppTheme.accentPrimary,
                                  AppTheme.accentSecondary,
                                  AppTheme.accentTertiary,
                                ],
                              ),
                              child: const SizedBox(
                                width: 108,
                                height: 108,
                              ),
                            ),
                          ],
                        ),
                      ),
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
}

/// Custom painter that draws an arc representing progress,
/// inspired by CurvePainter from the template.
class _ProgressArcPainter extends CustomPainter {
  final double progress; // 0.0 to 1.0
  final List<Color> colors;

  _ProgressArcPainter({required this.progress, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    final angle = 360 * progress;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2) - 7;

    // Shadow arc
    final shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _degToRad(270),
      _degToRad(angle),
      false,
      shadowPaint,
    );

    // Gradient arc
    final rect = Rect.fromLTWH(0.0, 0.0, size.width, size.height);
    final gradient = SweepGradient(
      startAngle: _degToRad(268),
      endAngle: _degToRad(270 + 360),
      tileMode: TileMode.repeated,
      colors: colors,
    );
    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      _degToRad(270),
      _degToRad(angle),
      false,
      paint,
    );

    // End dot
    if (progress > 0.01) {
      final dotPaint = Paint()..color = Colors.white;
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(_degToRad(angle - 90));
      canvas.translate(0, -radius);
      canvas.drawCircle(Offset.zero, 3, dotPaint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;

  double _degToRad(double degree) => (math.pi / 180) * degree;
}
