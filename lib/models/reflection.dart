// Reflection model - stores daily mood check-ins
// No analytics, no tracking - just a simple personal record

import 'package:hive/hive.dart';
import 'mood_type.dart';

part 'reflection.g.dart';

@HiveType(typeId: 1)
class Reflection extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final MoodType mood;

  Reflection({
    required this.id,
    required this.date,
    required this.mood,
  });

  // Check if this reflection is for today
  bool get isFromToday {
    final now = DateTime.now();
    return date.year == now.year &&
           date.month == now.month &&
           date.day == now.day;
  }

  // Date string for grouping (YYYY-MM-DD format)
  String get dateKey {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
