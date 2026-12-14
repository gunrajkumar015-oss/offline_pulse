enum ItemPriority { low, medium, high }

enum RepeatRule { none, daily, weekly, monthly }

enum AlertMode { none, reminder, alarm }

class SubTask {
  final String id;
  final String title;
  final bool isDone;

  const SubTask({
    required this.id,
    required this.title,
    this.isDone = false,
  });

  SubTask copyWith({
    String? id,
    String? title,
    bool? isDone
  }) {
    return SubTask(
      id: id ?? this.id,
      title: title ?? this.title,
      isDone: isDone ?? this.isDone,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'isDone': isDone,
  };

  factory SubTask.fromJson(Map<String, dynamic> json) => SubTask(
    id: json['id'] as String,
    title: json['title'] as String,
    isDone: json['isDone'] as bool? ?? false,
  );
}

class TodoItem {
  final String id;
  final int notificationId;
  final String title;
  final String notes;
  final DateTime? dueDateTime;
  final ItemPriority priority;
  final String category;
  final RepeatRule repeatRule;
  final AlertMode alertMode;
  final List<SubTask> subtasks;
  final bool isCompleted;
  final DateTime createdAt;

  const TodoItem({
    required this.id,
    required this.notificationId,
    required this.title,
    this.notes = '',
    this.dueDateTime,
    this.priority = ItemPriority.medium,
    this.category = 'General',
    this.repeatRule = RepeatRule.none,
    this.alertMode = AlertMode.reminder,
    this.subtasks = const [],
    this.isCompleted = false,
    required this.createdAt,
  });

  TodoItem copywith({
    String? id,
    int? notificationId,
    String? title,
    String? notes,
    DateTime? dueDateTime,
    bool clearDueDate = false,
    ItemPriority? priority,
    String? category,
    RepeatRule? repeatRule,
    AlertMode? alertMode,
    List<SubTask>? subtasks,
    bool? isCompleted,
    DateTime? createdAt,
  }) {
    return TodoItem(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      dueDateTime: clearDueDate ? null : (dueDateTime ?? this.dueDateTime),
      priority: priority ?? this.priority,
      category: category ?? this.category,
      repeatRule: repeatRule ?? this.repeatRule,
      alertMode: alertMode ?? this.alertMode,
      subtasks: subtasks ?? this.subtasks,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
    );
  }

}
