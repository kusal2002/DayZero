// Mood Selector Widget - for daily reflection
// Simple, large tap targets for 🙂 Good, 😐 Okay, 😞 Heavy

import 'package:flutter/material.dart';
import '../models/mood_type.dart';
import '../theme/app_theme.dart';

class MoodSelector extends StatelessWidget {
  final MoodType? selectedMood;
  final ValueChanged<MoodType> onMoodSelected;

  const MoodSelector({
    super.key,
    this.selectedMood,
    required this.onMoodSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: MoodType.values.map((mood) {
        final isSelected = selectedMood == mood;
        return _MoodButton(
          mood: mood,
          isSelected: isSelected,
          onTap: () => onMoodSelected(mood),
        );
      }).toList(),
    );
  }
}

class _MoodButton extends StatelessWidget {
  final MoodType mood;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodButton({
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected 
            ? AppTheme.primary.withValues(alpha: 0.15) 
            : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? AppTheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Emoji
            AnimatedScale(
              scale: isSelected ? 1.2 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: Text(
                mood.emoji,
                style: const TextStyle(fontSize: 40),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // Label
            Text(
              mood.label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: isSelected 
                  ? AppTheme.primary 
                  : Theme.of(context).textTheme.bodySmall!.color,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
