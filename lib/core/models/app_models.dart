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

  SubTask copyWith({String? id, String? title, bool? isDone}) {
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

  TodoItem copyWith({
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

  Map<String, dynamic> toJson() => {
    'id': id,
    'notificationId': notificationId,
    'title': title,
    'notes': notes,
    'dueDateTime': dueDateTime?.toIso8601String(),
    'priority': priority.name,
    'category': category,
    'repeatRule': repeatRule.name,
    'alertMode': alertMode.name,
    'subtasks': subtasks.map((e) => e.toJson()).toList(),
    'isCompleted': isCompleted,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TodoItem.fromJson(Map<String, dynamic> json) => TodoItem(
    id: json['id'] as String,
    notificationId: json['notificationId'] as int,
    title: json['title'] as String,
    notes: json['notes'] as String? ?? '',
    dueDateTime: json['dueDateTime'] != null
        ? DateTime.parse(json['dueDateTime'] as String)
        : null,
    priority: ItemPriority.values.byName(
      json['priority'] as String? ?? 'medium',
    ),
    category: json['category'] as String? ?? 'General',
    repeatRule: RepeatRule.values.byName(
      json['repeatRule'] as String? ?? 'none',
    ),
    alertMode: AlertMode.values.byName(
      json['alertMode'] as String? ?? 'reminder',
    ),
    subtasks: (json['subtasks'] as List<dynamic>? ?? [])
        .map((e) => SubTask.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    isCompleted: json['isCompleted'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

class CalendarEventItem {
  final String id;
  final int notificationId;
  final String title;
  final String description;
  final DateTime dateTime;
  final bool isBirthday;
  final int remindBeforeMinutes;
  final AlertMode alertMode;

  const CalendarEventItem({
    required this.id,
    required this.notificationId,
    required this.title,
    this.description = '',
    required this.dateTime,
    this.isBirthday = false,
    this.remindBeforeMinutes = 15,
    this.alertMode = AlertMode.reminder,
  });

  CalendarEventItem copyWith({
    String? id,
    int? notificationId,
    String? title,
    String? description,
    DateTime? dateTime,
    bool? isBirthday,
    int? remindBeforeMinutes,
    AlertMode? alertMode,
  }) {
    return CalendarEventItem(
      id: id ?? this.id,
      notificationId: notificationId ?? this.notificationId,
      title: title ?? this.title,
      description: description ?? this.description,
      dateTime: dateTime ?? this.dateTime,
      isBirthday: isBirthday ?? this.isBirthday,
      remindBeforeMinutes: remindBeforeMinutes ?? this.remindBeforeMinutes,
      alertMode: alertMode ?? this.alertMode,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'notificationId': notificationId,
    'title': title,
    'description': description,
    'dateTime': dateTime.toIso8601String(),
    'isBirthday': isBirthday,
    'remindBeforeMinutes': remindBeforeMinutes,
    'alertMode': alertMode.name,
  };

  factory CalendarEventItem.fromJson(Map<String, dynamic> json) =>
      CalendarEventItem(
        id: json['id'] as String,
        notificationId: json['notificationId'] as int,
        title: json['title'] as String,
        description: json['description'] as String? ?? '',
        dateTime: DateTime.parse(json['dateTime'] as String),
        isBirthday: json['isBirthday'] as bool? ?? false,
        remindBeforeMinutes: json['remindBeforeMinutes'] as int? ?? 15,
        alertMode: AlertMode.values.byName(
          json['alertMode'] as String? ?? 'reminder',
        ),
      );
}

class NoteItem {
  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  const NoteItem({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  NoteItem copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? updatedAt,
  }) {
    return NoteItem(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'updatedAt': updatedAt.toIso8601String(),
  };

  factory NoteItem.fromJson(Map<String, dynamic> json) => NoteItem(
    id: json['id'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    updatedAt: DateTime.parse(json['updatedAt'] as String),
  );
}

class AppSettings {
  final bool darkMode;
  final String soundPreset;
  final int defaultReminderMinutes;

  const AppSettings({
    this.darkMode = false,
    this.soundPreset = 'chime_soft',
    this.defaultReminderMinutes = 15,
  });

  AppSettings copyWith({
    bool? darkMode,
    String? soundPreset,
    int? defaultReminderMinutes,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      soundPreset: soundPreset ?? this.soundPreset,
      defaultReminderMinutes:
      defaultReminderMinutes ?? this.defaultReminderMinutes,
    );
  }

  Map<String, dynamic> toJson() => {
    'darkMode': darkMode,
    'soundPreset': soundPreset,
    'defaultReminderMinutes': defaultReminderMinutes,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    darkMode: json['darkMode'] as bool? ?? false,
    soundPreset: json['soundPreset'] as String? ?? 'chime_soft',
    defaultReminderMinutes: json['defaultReminderMinutes'] as int? ?? 15,
  );
}
