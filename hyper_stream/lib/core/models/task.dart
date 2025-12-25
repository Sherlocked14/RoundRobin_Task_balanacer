enum TaskPriority { low, medium, high, critical }

class Task implements Comparable<Task> {
  final String _id;
  final int durationMs;
  final TaskPriority priority;
  DateTime createdAt;

  @override
  int compareTo(Task other) {
    // 1. Priority Check (Descending)
    if (this.priority.index != other.priority.index) {
      // IF I am Critical (3) and Other is Low (0):
      // 3 > 0 returns -1 (I come first)
      // 0 > 3 returns 1 (I come after)
      return this.priority.index > other.priority.index ? -1 : 1;
    }

    // 2. Time Check (Ascending - Oldest First)
    return this.createdAt.compareTo(other.createdAt);
  }

  Task({
    required String id,
    required this.durationMs,
    required this.priority,
    DateTime? createdAt,
  }) : _id = id,
       createdAt = createdAt ?? DateTime.now();

  String get id => _id;
}
