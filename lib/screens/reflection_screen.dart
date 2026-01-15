// Reflection Screen - gentle evening check-in
// "How did today feel?" - no analytics, just personal reflection

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/mood_type.dart';
import '../providers/providers.dart';
import '../widgets/mood_selector.dart';
import '../theme/app_theme.dart';

class ReflectionScreen extends ConsumerStatefulWidget {
  const ReflectionScreen({super.key});

  @override
  ConsumerState<ReflectionScreen> createState() => _ReflectionScreenState();
}

class _ReflectionScreenState extends ConsumerState<ReflectionScreen> {
  MoodType? _selectedMood;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Gentle illustration
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppTheme.primary.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.nights_stay_rounded,
              size: 32,
              color: AppTheme.primary,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Title
          Text(
            'How did today feel?',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 8),
          
          // Subtitle
          Text(
            'Just a quick check-in. No pressure.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodySmall!.color,
            ),
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: 32),
          
          // Mood selector
          MoodSelector(
            selectedMood: _selectedMood,
            onMoodSelected: (mood) {
              setState(() => _selectedMood = mood);
            },
          ),
          
          const SizedBox(height: 32),
          
          // Buttons
          Row(
            children: [
              // Skip button
              Expanded(
                child: TextButton(
                  onPressed: _skip,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Skip',
                    style: TextStyle(
                      color: Theme.of(context).textTheme.bodySmall!.color,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Save button
              Expanded(
                flex: 2,
                child: ElevatedButton(
                  onPressed: _selectedMood != null ? _save : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  void _skip() async {
    // Mark as shown for today so we don't prompt again
    await ref.read(settingsNotifierProvider.notifier).markReflectionPromptShown();
    if (mounted) Navigator.pop(context);
  }

  void _save() async {
    if (_selectedMood == null) return;

    // Save the reflection
    await ref.read(reflectionNotifierProvider.notifier).saveReflection(_selectedMood!);
    
    // Mark as shown for today
    await ref.read(settingsNotifierProvider.notifier).markReflectionPromptShown();

    if (mounted) Navigator.pop(context);
  }
}
