import 'package:hive_flutter/hive_flutter.dart';

class StorageService {
  static const String _boxName = 'kis_data';
  static const String _tasksKey = 'tasks'; // Map<String, bool>
  static const String _streakKey = 'streak'; // int
  static const String _lastDateKey = 'last_date'; // String (yyyy-MM-dd)
  static const String _lastAllCompletedDateKey = 'last_all_completed_date';

  late Box _box;

  /// Initialize Hive and open the main box.
  Future<void> init() async {
    await Hive.initFlutter();
    _box = await Hive.openBox(_boxName);
  }

  /// Returns today's date as a string key.
  String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  /// Load task completion states. If the day has changed, reset them.
  Map<String, bool> loadTasks() {
    final storedDate = _box.get(_lastDateKey, defaultValue: '');
    final today = _todayKey();

    if (storedDate != today) {
      // Day has changed — handle streak logic before resetting
      _handleDayChange(storedDate);
      // Reset tasks for the new day
      final resetTasks = <String, bool>{
        'plank': false,
        'cobra_stretch': false,
        'childs_pose': false,
      };
      _box.put(_tasksKey, resetTasks);
      _box.put(_lastDateKey, today);
      return resetTasks;
    }

    final stored = _box.get(_tasksKey);
    if (stored == null) {
      return <String, bool>{
        'plank': false,
        'cobra_stretch': false,
        'childs_pose': false,
      };
    }
    return Map<String, bool>.from(stored);
  }

  /// Save task completion states for today.
  void saveTasks(Map<String, bool> tasks) {
    _box.put(_tasksKey, tasks);
    _box.put(_lastDateKey, _todayKey());

    // Check if all tasks completed today
    final allDone = tasks.values.every((v) => v);
    if (allDone) {
      _box.put(_lastAllCompletedDateKey, _todayKey());
    }
  }

  /// Handle streak counting when the day changes.
  void _handleDayChange(String lastDate) {
    if (lastDate.isEmpty) return;

    final lastAllCompleted =
        _box.get(_lastAllCompletedDateKey, defaultValue: '');

    if (lastAllCompleted == lastDate) {
      // Yesterday (the last recorded date) had all tasks completed — increment streak
      final currentStreak = _box.get(_streakKey, defaultValue: 0) as int;
      _box.put(_streakKey, currentStreak + 1);
    } else {
      // Streak broken
      _box.put(_streakKey, 0);
    }
  }

  /// Load current streak count.
  int loadStreak() {
    return _box.get(_streakKey, defaultValue: 0) as int;
  }

  /// Returns the number of completed tasks for today.
  int completedCount(Map<String, bool> tasks) {
    return tasks.values.where((v) => v).length;
  }
}
