import 'package:uuid/uuid.dart';

class TodoModel {
  final String id;
  final String title;
  final DateTime? reminderTime;
  final bool isCompleted;
  final DateTime createdAt;

  TodoModel({
    String? id,
    required this.title,
    this.reminderTime,
    this.isCompleted = false,
    DateTime? createdAt,
  }) : id = id ?? const Uuid().v4(),
       createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'reminderTime': reminderTime?.toIso8601String(),
    'isCompleted': isCompleted ? 1 : 0,
    'createdAt': createdAt.toIso8601String(),
  };

  factory TodoModel.fromMap(Map<String, dynamic> map) => TodoModel(
    id: map['id'] as String,
    title: map['title'] as String,
    reminderTime: map['reminderTime'] != null ? DateTime.parse(map['reminderTime'] as String) : null,
    isCompleted: (map['isCompleted'] as int?) == 1,
    createdAt: DateTime.parse(map['createdAt'] as String? ?? DateTime.now().toIso8601String()),
  );

  TodoModel copyWith({
    String? title,
    DateTime? reminderTime,
    bool? isCompleted,
  }) => TodoModel(
    id: id,
    title: title ?? this.title,
    reminderTime: reminderTime ?? this.reminderTime,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt,
  );
}