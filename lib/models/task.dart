// Task model - the core data structure of Today Only
// Tasks exist ONLY for today. No backlogs, no pressure.

import 'package:hive/hive.dart';

part 'task.g.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String text;

  @HiveField(2)
  bool isImportant;

  @HiveField(3)
  bool isCompleted;

  @HiveField(4)
  DateTime? reminderTime;

  @HiveField(5)
  final DateTime createdAt;

  Task({
    required this.id,
    required this.text,
    this.isImportant = false,
    this.isCompleted = false,
    this.reminderTime,
    required this.createdAt,
  });

  // Check if task was created today
  bool get isFromToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
           createdAt.month == now.month &&
           createdAt.day == now.day;
  }

  // Create a copy with updated fields
  Task copyWith({
    String? text,
    bool? isImportant,
    bool? isCompleted,
    DateTime? reminderTime,
  }) {
    return Task(
      id: id,
      text: text ?? this.text,
      isImportant: isImportant ?? this.isImportant,
      isCompleted: isCompleted ?? this.isCompleted,
      reminderTime: reminderTime ?? this.reminderTime,
      createdAt: createdAt,
    );
  }
}
