// App settings model - minimal settings for a minimal app

import 'package:hive/hive.dart';

part 'settings.g.dart';

@HiveType(typeId: 3)
class AppSettings extends HiveObject {
  @HiveField(0)
  bool isDarkMode;

  @HiveField(1)
  bool showReflectionPrompt;

  @HiveField(2)
  int reflectionPromptHour; // Hour of day for reflection prompt (default: 18 = 6 PM)

  @HiveField(3)
  DateTime? lastReflectionPromptDate; // Track when we last showed the prompt

  AppSettings({
    this.isDarkMode = false,
    this.showReflectionPrompt = true,
    this.reflectionPromptHour = 18,
    this.lastReflectionPromptDate,
  });

  // Check if we should show reflection prompt today
  bool get shouldShowReflectionPrompt {
    if (!showReflectionPrompt) return false;
    
    final now = DateTime.now();
    
    // Only show after the configured hour
    if (now.hour < reflectionPromptHour) return false;
    
    // Don't show if already shown today
    if (lastReflectionPromptDate != null) {
      final lastDate = lastReflectionPromptDate!;
      if (lastDate.year == now.year &&
          lastDate.month == now.month &&
          lastDate.day == now.day) {
        return false;
      }
    }
    
    return true;
  }

  AppSettings copyWith({
    bool? isDarkMode,
    bool? showReflectionPrompt,
    int? reflectionPromptHour,
    DateTime? lastReflectionPromptDate,
  }) {
    return AppSettings(
      isDarkMode: isDarkMode ?? this.isDarkMode,
      showReflectionPrompt: showReflectionPrompt ?? this.showReflectionPrompt,
      reflectionPromptHour: reflectionPromptHour ?? this.reflectionPromptHour,
      lastReflectionPromptDate: lastReflectionPromptDate ?? this.lastReflectionPromptDate,
    );
  }
}
