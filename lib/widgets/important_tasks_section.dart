// Important Tasks Section - displays tasks marked as important
// These survive past midnight (max 5 allowed)

import 'package:flutter/material.dart';
import '../models/task.dart';
import '../theme/app_theme.dart';
import 'task_card.dart';

class ImportantTasksSection extends StatelessWidget {
  final List<Task> tasks;
  final Function(String) onToggleComplete;
  final Function(String) onToggleImportant;
  final Function(String) onDelete;

  const ImportantTasksSection({
    super.key,
    required this.tasks,
    required this.onToggleComplete,
    required this.onToggleImportant,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    if (tasks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Row(
            children: [
              Icon(
                Icons.star_rounded,
                size: 20,
                color: AppTheme.important,
              ),
              const SizedBox(width: 8),
              Text(
                'Important',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: AppTheme.important,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              // Counter
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.important.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${tasks.length}/5',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.important,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // Task cards
        ...tasks.map((task) => TaskCard(
          task: task,
          onToggleComplete: () => onToggleComplete(task.id),
          onToggleImportant: () => onToggleImportant(task.id),
          onDelete: () => onDelete(task.id),
        )),
        
        const SizedBox(height: 16),
        
        // Divider
        Divider(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.3),
          height: 1,
        ),
      ],
    );
  }
}
