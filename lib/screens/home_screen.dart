// Home Screen - the main screen of Today Only
// Shows today's date, important tasks, and today's tasks
// Clean, minimal, calming design

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/providers.dart';
import '../widgets/task_card.dart';
import '../widgets/empty_state.dart';
import '../widgets/important_tasks_section.dart';
import 'add_task_screen.dart';
import 'reflection_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _reflectionPromptShown = false;

  @override
  void initState() {
    super.initState();
    // Check if we should show reflection prompt after a delay
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkReflectionPrompt();
    });
  }

  void _checkReflectionPrompt() async {
    if (_reflectionPromptShown) return;

    final settings = ref.read(settingsNotifierProvider);
    final hasReflected = ref.read(reflectionNotifierProvider) != null;

    if (settings.shouldShowReflectionPrompt && !hasReflected) {
      _reflectionPromptShown = true;
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        _showReflectionPrompt();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final todaysTasks = ref.watch(todaysTasksProvider);
    final importantTasks = ref.watch(importantTasksProvider);
    final settings = ref.watch(settingsNotifierProvider);

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // App bar
            SliverAppBar(
              floating: true,
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getGreeting(),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  Text(
                    DateFormat('EEEE, MMMM d').format(DateTime.now()),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ],
              ),
              actions: [
                IconButton(
                  icon: Icon(
                    settings.isDarkMode 
                      ? Icons.light_mode_rounded 
                      : Icons.dark_mode_rounded,
                    color: Theme.of(context).textTheme.bodySmall!.color,
                  ),
                  onPressed: () {
                    ref.read(settingsNotifierProvider.notifier).toggleDarkMode();
                  },
                ),
                IconButton(
                  icon: Icon(
                    Icons.settings_outlined,
                    color: Theme.of(context).textTheme.bodySmall!.color,
                  ),
                  onPressed: () => _openSettings(),
                ),
              ],
            ),

            // Content
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Important tasks section
                  ImportantTasksSection(
                    tasks: importantTasks,
                    onToggleComplete: _toggleComplete,
                    onToggleImportant: _toggleImportant,
                    onDelete: _deleteTask,
                  ),

                  // Today's tasks header
                  if (todaysTasks.isNotEmpty || importantTasks.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                      child: Row(
                        children: [
                          Icon(
                            Icons.today_rounded,
                            size: 20,
                            color: Theme.of(context).textTheme.bodySmall!.color,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Today',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context).textTheme.bodySmall!.color,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Today's tasks or empty state
                  if (todaysTasks.isEmpty && importantTasks.isEmpty)
                    const EmptyState()
                  else if (todaysTasks.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'All your regular tasks are done!',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).textTheme.bodySmall!.color,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    )
                  else
                    ...todaysTasks.map((task) => TaskCard(
                      task: task,
                      onToggleComplete: () => _toggleComplete(task.id),
                      onToggleImportant: () => _toggleImportant(task.id),
                      onDelete: () => _deleteTask(task.id),
                    )),

                  // Bottom padding for FAB
                  const SizedBox(height: 88),
                ]),
              ),
            ),
          ],
        ),
      ),
      
      // Floating action button for adding tasks
      floatingActionButton: FloatingActionButton.large(
        onPressed: _openAddTask,
        child: const Icon(Icons.add_rounded, size: 36),
      ),
    );
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  void _toggleComplete(String taskId) {
    ref.read(taskNotifierProvider.notifier).toggleComplete(taskId);
  }

  void _toggleImportant(String taskId) async {
    final success = await ref.read(taskNotifierProvider.notifier).toggleImportant(taskId);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You can only have 5 important tasks'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _deleteTask(String taskId) {
    ref.read(taskNotifierProvider.notifier).deleteTask(taskId);
  }

  void _openAddTask() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).bottomSheetTheme.backgroundColor,
      shape: Theme.of(context).bottomSheetTheme.shape,
      builder: (context) => const AddTaskScreen(),
    );
  }

  void _showReflectionPrompt() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).bottomSheetTheme.backgroundColor,
      shape: Theme.of(context).bottomSheetTheme.shape,
      builder: (context) => const ReflectionScreen(),
    );
  }

  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );
  }
}
