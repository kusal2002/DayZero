// Add Task Screen - modal bottom sheet for adding new tasks
// Simple, focused: task text, importance toggle, optional reminder

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/providers.dart';
import '../theme/app_theme.dart';

class AddTaskScreen extends ConsumerStatefulWidget {
  const AddTaskScreen({super.key});

  @override
  ConsumerState<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends ConsumerState<AddTaskScreen> {
  final _textController = TextEditingController();
  bool _isImportant = false;
  DateTime? _reminderTime;

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = ref.watch(taskNotifierProvider);
    final importantCount = tasks.where((t) => t.isImportant).length;
    final canMarkImportant = importantCount < 5;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
          
          const SizedBox(height: 24),
          
          // Title
          Text(
            'Add a task',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          
          const SizedBox(height: 8),
          
          // Friendly hint
          Text(
            'What would you like to do today?',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).textTheme.bodySmall!.color,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Task text field
          TextField(
            controller: _textController,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: Theme.of(context).textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: 'e.g., Go for a walk',
              hintStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).textTheme.bodySmall!.color,
              ),
            ),
            onSubmitted: (_) => _saveTask(),
          ),
          
          const SizedBox(height: 24),
          
          // Options row
          Row(
            children: [
              // Important toggle
              Expanded(
                child: _OptionTile(
                  icon: Icons.star_rounded,
                  label: 'Important',
                  isSelected: _isImportant,
                  isEnabled: canMarkImportant || _isImportant,
                  onTap: () {
                    if (canMarkImportant || _isImportant) {
                      setState(() => _isImportant = !_isImportant);
                    } else {
                      _showImportantLimitDialog();
                    }
                  },
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Reminder toggle
              Expanded(
                child: _OptionTile(
                  icon: Icons.alarm_rounded,
                  label: _reminderTime != null 
                    ? _formatTime(_reminderTime!) 
                    : 'Reminder',
                  isSelected: _reminderTime != null,
                  onTap: _pickReminderTime,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Save button
          SizedBox(
            height: 56,
            child: ElevatedButton(
              onPressed: _textController.text.trim().isNotEmpty ? _saveTask : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Add Task',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _saveTask() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    await ref.read(taskNotifierProvider.notifier).addTask(
      text: text,
      isImportant: _isImportant,
      reminderTime: _reminderTime,
    );

    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  void _pickReminderTime() async {
    final now = DateTime.now();
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(
        _reminderTime ?? now.add(const Duration(hours: 1)),
      ),
    );

    if (time != null && mounted) {
      setState(() {
        _reminderTime = DateTime(
          now.year,
          now.month,
          now.day,
          time.hour,
          time.minute,
        );
        // If the time has passed today, set to null and show a message
        if (_reminderTime!.isBefore(now)) {
          _reminderTime = null;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Please choose a future time'),
              duration: Duration(seconds: 2),
            ),
          );
        }
      });
    }
  }

  void _showImportantLimitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Limit Reached'),
        content: const Text(
          'You can only have 5 important tasks. '
          'To add a new one, unmark an existing important task.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    final hour = time.hour > 12 ? time.hour - 12 : time.hour;
    final period = time.hour >= 12 ? 'PM' : 'AM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '${hour == 0 ? 12 : hour}:$minute $period';
  }
}

// Option tile for toggles
class _OptionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onTap;

  const _OptionTile({
    required this.icon,
    required this.label,
    required this.isSelected,
    this.isEnabled = true,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected 
            ? AppTheme.primary.withValues(alpha: 0.15) 
            : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected 
              ? AppTheme.primary 
              : Theme.of(context).dividerColor,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected 
                ? AppTheme.primary 
                : isEnabled 
                  ? Theme.of(context).textTheme.bodySmall!.color 
                  : Theme.of(context).disabledColor,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: isSelected 
                    ? AppTheme.primary 
                    : isEnabled 
                      ? Theme.of(context).textTheme.bodySmall!.color 
                      : Theme.of(context).disabledColor,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
