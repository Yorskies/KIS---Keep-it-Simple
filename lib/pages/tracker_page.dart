import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/task_model.dart';
import '../services/storage_service.dart';
import '../widgets/date_header_card.dart';
import '../widgets/streak_counter_card.dart';
import '../widgets/task_list_card.dart';
import '../widgets/exercise_info_dialog.dart';
import 'active_session_page.dart';

class TrackerPage extends StatefulWidget {
  const TrackerPage({super.key, this.animationController});

  final AnimationController? animationController;

  @override
  State<TrackerPage> createState() => _TrackerPageState();
}

class _TrackerPageState extends State<TrackerPage>
    with TickerProviderStateMixin {
  Animation<double>? topBarAnimation;
  final ScrollController _scrollController = ScrollController();
  double _topBarOpacity = 0.0;

  final StorageService _storage = StorageService();
  List<StretchTask> _tasks = [];
  int _streak = 0;
  bool _isLoaded = false;

  @override
  void initState() {
    super.initState();

    topBarAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: widget.animationController!,
        curve: const Interval(0, 0.5, curve: Curves.fastOutSlowIn),
      ),
    );

    _scrollController.addListener(_onScroll);
    _loadData();
  }

  Future<void> _loadData() async {
    await _storage.init();
    final taskStates = _storage.loadTasks();
    final defaultTasks = StretchTask.defaultTasks();

    for (final task in defaultTasks) {
      task.isCompleted = taskStates[task.id] ?? false;
    }

    setState(() {
      _tasks = defaultTasks;
      _streak = _storage.loadStreak();
      _isLoaded = true;
    });

    widget.animationController?.forward();
  }

  void _onScroll() {
    if (_scrollController.offset >= 24) {
      if (_topBarOpacity != 1.0) {
        setState(() => _topBarOpacity = 1.0);
      }
    } else if (_scrollController.offset >= 0) {
      if (_topBarOpacity != _scrollController.offset / 24) {
        setState(() => _topBarOpacity = _scrollController.offset / 24);
      }
    } else {
      if (_topBarOpacity != 0.0) {
        setState(() => _topBarOpacity = 0.0);
      }
    }
  }

  void _onTaskTapped(StretchTask task) {
    if (task.isCompleted) {
      // If already completed, just uncheck it directly
      _updateTaskState(task.id, false);
      return;
    }

    // Show popup
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.6),
      builder: (context) => ExerciseInfoDialog(
        task: task,
        onStart: () {
          // Navigate to session
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ActiveSessionPage(
                task: task,
                onCompleted: () => _updateTaskState(task.id, true),
              ),
            ),
          );
        },
      ),
    );
  }

  void _updateTaskState(String taskId, bool isCompleted) {
    setState(() {
      final task = _tasks.firstWhere((t) => t.id == taskId);
      task.isCompleted = isCompleted;
    });

    final taskMap = <String, bool>{};
    for (final t in _tasks) {
      taskMap[t.id] = t.isCompleted;
    }
    _storage.saveTasks(taskMap);
    setState(() {
      _streak = _storage.loadStreak();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoaded) {
      return const SizedBox();
    }

    final completedCount = _tasks.where((t) => t.isCompleted).length;
    const int widgetCount = 3;

    return Container(
      color: AppTheme.background,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            _buildMainContent(completedCount, widgetCount),
            _buildAppBar(),
            SizedBox(height: MediaQuery.of(context).padding.bottom),
          ],
        ),
      ),
    );
  }

  Widget _buildMainContent(int completedCount, int widgetCount) {
    return ListView(
      controller: _scrollController,
      padding: EdgeInsets.only(
        top: AppBar().preferredSize.height +
            MediaQuery.of(context).padding.top +
            24,
        bottom: 80 + MediaQuery.of(context).padding.bottom,
      ),
      children: [
        // Streak Counter Card
        StreakCounterCard(
          streak: _streak,
          completedCount: completedCount,
          totalCount: _tasks.length,
          animation: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: widget.animationController!,
              curve: const Interval(0.0, 0.6, curve: Curves.fastOutSlowIn),
            ),
          ),
          animationController: widget.animationController!,
        ),
        // Date Header Card
        DateHeaderCard(
          animation: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: widget.animationController!,
              curve: Interval(
                (1 / widgetCount) * 1,
                1.0,
                curve: Curves.fastOutSlowIn,
              ),
            ),
          ),
          animationController: widget.animationController!,
        ),
        // Task List Card
        TaskListCard(
          tasks: _tasks,
          onTaskTapped: _onTaskTapped,
          animation: Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(
              parent: widget.animationController!,
              curve: Interval(
                (1 / widgetCount) * 2,
                1.0,
                curve: Curves.fastOutSlowIn,
              ),
            ),
          ),
          animationController: widget.animationController!,
        ),
      ],
    );
  }

  Widget _buildAppBar() {
    return Column(
      children: [
        AnimatedBuilder(
          animation: widget.animationController!,
          builder: (context, child) {
            return FadeTransition(
              opacity: topBarAnimation!,
              child: Transform(
                transform: Matrix4.translationValues(
                  0.0,
                  30 * (1.0 - topBarAnimation!.value),
                  0.0,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardBackground
                        .withValues(alpha: _topBarOpacity),
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32.0),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withValues(alpha: 0.3 * _topBarOpacity),
                        offset: const Offset(1.1, 1.1),
                        blurRadius: 10.0,
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                          height: MediaQuery.of(context).padding.top),
                      Padding(
                        padding: EdgeInsets.only(
                          left: 16,
                          right: 16,
                          top: 16 - 8.0 * _topBarOpacity,
                          bottom: 12 - 8.0 * _topBarOpacity,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'KIS',
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    fontFamily: AppTheme.fontName,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 22 + 6 - 6 * _topBarOpacity,
                                    letterSpacing: 1.2,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 8,
                                right: 8,
                              ),
                              child: Row(
                                children: [
                                  Padding(
                                    padding:
                                        const EdgeInsets.only(right: 8),
                                    child: Icon(
                                      Icons.local_fire_department_rounded,
                                      color: AppTheme.streakFire,
                                      size: 18,
                                    ),
                                  ),
                                  Text(
                                    '$_streak day streak',
                                    textAlign: TextAlign.left,
                                    style: TextStyle(
                                      fontFamily: AppTheme.fontName,
                                      fontWeight: FontWeight.normal,
                                      fontSize: 14,
                                      letterSpacing: -0.2,
                                      color: AppTheme.textSecondary,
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
              ),
            );
          },
        ),
      ],
    );
  }
}
