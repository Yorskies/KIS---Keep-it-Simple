import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/task_model.dart';

class ActiveSessionPage extends StatefulWidget {
  final StretchTask task;
  final VoidCallback onCompleted;

  const ActiveSessionPage({
    super.key,
    required this.task,
    required this.onCompleted,
  });

  @override
  State<ActiveSessionPage> createState() => _ActiveSessionPageState();
}

class _ActiveSessionPageState extends State<ActiveSessionPage>
    with TickerProviderStateMixin {
  late Timer _timer;
  late int _timeLeft;
  bool _isFinished = false;

  late AnimationController _progressController;
  late AnimationController _successController;
  late Animation<double> _successScale;

  static const Map<IconLabel, IconData> _iconMap = {
    IconLabel.fitnessCenter: Icons.fitness_center,
    IconLabel.selfImprovement: Icons.self_improvement,
    IconLabel.spa: Icons.spa,
  };

  @override
  void initState() {
    super.initState();
    _timeLeft = widget.task.durationInSeconds;

    _progressController = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.task.durationInSeconds),
    )..forward();

    _successController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _successScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _successController, curve: Curves.elasticOut),
    );

    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        _timer.cancel();
        _finishSession();
      }
    });
  }

  void _finishSession() async {
    setState(() {
      _isFinished = true;
    });
    _successController.forward();
    
    // Wait for success animation and a brief pause
    await Future.delayed(const Duration(milliseconds: 1500));
    
    if (mounted) {
      widget.onCompleted();
      Navigator.of(context).pop();
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    _progressController.dispose();
    _successController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () {
                      if (!_isFinished) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),
                  const Spacer(),
                ],
              ),
            ),
            
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Title
                  Text(
                    widget.task.name,
                    style: AppTheme.headline.copyWith(
                      fontSize: 32,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Stay focused',
                    style: AppTheme.subtitle.copyWith(
                      color: AppTheme.accentTertiary,
                    ),
                  ),
                  const SizedBox(height: 64),
                  
                  // Circular Timer
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      // Animated Arc
                      AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, child) {
                          return CustomPaint(
                            painter: _TimerPainter(
                              progress: 1.0 - _progressController.value,
                              color: AppTheme.accentSecondary,
                            ),
                            size: const Size(240, 240),
                          );
                        },
                      ),
                      
                      // Timer Text / Success Icon
                      if (!_isFinished)
                        Text(
                          '$_timeLeft',
                          style: AppTheme.displayLarge.copyWith(
                            fontSize: 72,
                            color: AppTheme.textPrimary,
                          ),
                        )
                      else
                        ScaleTransition(
                          scale: _successScale,
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.success,
                            size: 96,
                          ),
                        ),
                    ],
                  ),
                  
                  const SizedBox(height: 64),
                  
                  // Task Icon & Instruction reminder
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    margin: const EdgeInsets.symmetric(horizontal: 40),
                    decoration: BoxDecoration(
                      color: AppTheme.cardBackground,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _iconMap[widget.task.icon] ?? Icons.fitness_center,
                          color: AppTheme.accentTertiary,
                          size: 28,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            widget.task.instruction,
                            style: AppTheme.caption.copyWith(
                              color: AppTheme.textSecondary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;

  _TimerPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width / 2, size.height / 2);

    // Background track
    final trackPaint = Paint()
      ..color = AppTheme.cardBackgroundLight
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    // Active progress arc
    final progressPaint = Paint()
      ..color = color
      ..strokeWidth = 16
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final sweepAngle = 2 * math.pi * progress;
    // Start from top (-pi / 2)
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
