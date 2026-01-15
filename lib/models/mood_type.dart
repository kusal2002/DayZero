// Mood types for daily reflection
// Stored locally, no analytics or tracking

import 'package:hive/hive.dart';

part 'mood_type.g.dart';

@HiveType(typeId: 2)
enum MoodType {
  @HiveField(0)
  good,    // 🙂

  @HiveField(1)
  okay,    // 😐

  @HiveField(2)
  heavy,   // 😞
}

extension MoodTypeExtension on MoodType {
  String get emoji {
    switch (this) {
      case MoodType.good:
        return '🙂';
      case MoodType.okay:
        return '😐';
      case MoodType.heavy:
        return '😞';
    }
  }

  String get label {
    switch (this) {
      case MoodType.good:
        return 'Good';
      case MoodType.okay:
        return 'Okay';
      case MoodType.heavy:
        return 'Heavy';
    }
  }
}
