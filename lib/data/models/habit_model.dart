class Habit {
  String title;
  int streak;
  DateTime? lastCompletedDate;
  int targetCount;
  int currentCount;
  DateTime? lastInteractionDate;

  Habit({
    required this.title,
    this.streak = 0,
    this.lastCompletedDate,
    this.targetCount = 1,
    this.currentCount = 0,
    this.lastInteractionDate,
  });

  bool get isCompletedToday {
    if (lastCompletedDate == null) return false;
    final now = DateTime.now();
    return lastCompletedDate!.year == now.year &&
        lastCompletedDate!.month == now.month &&
        lastCompletedDate!.day == now.day &&
        currentCount >= targetCount;
  }

  void checkReset() {
    final now = DateTime.now();
    if (lastInteractionDate == null) {
      currentCount = 0;
      return;
    }
    bool isToday = lastInteractionDate!.year == now.year &&
        lastInteractionDate!.month == now.month &&
        lastInteractionDate!.day == now.day;

    if (!isToday) {
      currentCount = 0;
    }
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'streak': streak,
        'lastCompletedDate': lastCompletedDate?.toIso8601String(),
        'targetCount': targetCount,
        'currentCount': currentCount,
        'lastInteractionDate': lastInteractionDate?.toIso8601String(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    return Habit(
      title: json['title'],
      streak: json['streak'] ?? 0,
      lastCompletedDate: json['lastCompletedDate'] != null
          ? DateTime.parse(json['lastCompletedDate'])
          : null,
      targetCount: json['targetCount'] ?? 1,
      currentCount: json['currentCount'] ?? 0,
      lastInteractionDate: json['lastInteractionDate'] != null
          ? DateTime.parse(json['lastInteractionDate'])
          : null,
    );
  }
}