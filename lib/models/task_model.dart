class StretchTask {
  final String id;
  final String name;
  final IconLabel icon;
  bool isCompleted;

  final String instruction;
  final int durationInSeconds;

  StretchTask({
    required this.id,
    required this.name,
    required this.icon,
    required this.instruction,
    required this.durationInSeconds,
    this.isCompleted = false,
  });

  static List<StretchTask> defaultTasks() {
    return [
      StretchTask(
        id: 'plank',
        name: 'Plank',
        icon: IconLabel.fitnessCenter,
        instruction: 'Jaga tubuh tetap lurus dari kepala hingga tumit. Kencangkan otot inti dan tahan.',
        durationInSeconds: 60,
      ),
      StretchTask(
        id: 'cobra_stretch',
        name: 'Cobra Stretch',
        icon: IconLabel.selfImprovement,
        instruction: 'Berbaring tengkurap, tangan di bawah bahu. Angkat dada dengan menjaga pinggul di lantai.',
        durationInSeconds: 45,
      ),
      StretchTask(
        id: 'childs_pose',
        name: "Child's Pose",
        icon: IconLabel.spa,
        instruction: 'Duduk berlutut di tumit, rentangkan tangan ke depan, dan sandarkan dahi ke lantai.',
        durationInSeconds: 60,
      ),
    ];
  }
}

/// Simple enum to avoid importing flutter/material in the model layer.
/// The actual IconData mapping is done in the widget layer.
enum IconLabel {
  fitnessCenter,
  selfImprovement,
  spa,
}
