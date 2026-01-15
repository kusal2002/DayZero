// Riverpod Providers - simple, clean state management
// Minimal complexity for a minimal app

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../models/reflection.dart';
import '../models/settings.dart';
import '../models/mood_type.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';
import '../services/midnight_reset_service.dart';

// ═══════════════════════════════════════════════════════════════════
// SERVICE PROVIDERS
// ═══════════════════════════════════════════════════════════════════

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});

final midnightResetServiceProvider = Provider<MidnightResetService>((ref) {
  final storageService = ref.read(storageServiceProvider);
  return MidnightResetService(storageService);
});

// ═══════════════════════════════════════════════════════════════════
// TASK PROVIDERS
// ═══════════════════════════════════════════════════════════════════

class TaskNotifier extends StateNotifier<List<Task>> {
  final StorageService _storageService;
  final NotificationService _notificationService;
  static const _uuid = Uuid();

  TaskNotifier(this._storageService, this._notificationService) : super([]) {
    _loadTasks();
  }

  void _loadTasks() {
    // Load today's tasks and important tasks
    final todaysTasks = _storageService.getTodaysTasks();
    final importantTasks = _storageService.getImportantTasks();
    
    // Combine, removing duplicates
    final allTasks = <String, Task>{};
    for (final task in importantTasks) {
      allTasks[task.id] = task;
    }
    for (final task in todaysTasks) {
      allTasks[task.id] = task;
    }
    
    state = allTasks.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  // Reload tasks (useful after midnight reset)
  void reload() {
    _loadTasks();
  }

  // Add a new task
  Future<void> addTask({
    required String text,
    bool isImportant = false,
    DateTime? reminderTime,
  }) async {
    // Check important task limit
    if (isImportant && importantTaskCount >= 5) {
      return; // Caller should handle this
    }

    final task = Task(
      id: _uuid.v4(),
      text: text,
      isImportant: isImportant,
      reminderTime: reminderTime,
      createdAt: DateTime.now(),
    );

    await _storageService.addTask(task);

    // Schedule reminder if set
    if (reminderTime != null) {
      await _notificationService.scheduleTaskReminder(
        taskId: task.id,
        taskText: text,
        reminderTime: reminderTime,
      );
    }

    state = [...state, task];
  }

  // Toggle task completion
  Future<void> toggleComplete(String taskId) async {
    state = state.map((task) {
      if (task.id == taskId) {
        task.isCompleted = !task.isCompleted;
        _storageService.updateTask(task);
        return task;
      }
      return task;
    }).toList();
  }

  // Toggle task importance
  Future<bool> toggleImportant(String taskId) async {
    final task = state.firstWhere((t) => t.id == taskId);
    
    // If trying to mark as important, check limit
    if (!task.isImportant && importantTaskCount >= 5) {
      return false; // Limit reached
    }

    task.isImportant = !task.isImportant;
    await _storageService.updateTask(task);
    
    state = [...state]; // Trigger rebuild
    return true;
  }

  // Delete a task
  Future<void> deleteTask(String taskId) async {
    await _notificationService.cancelReminder(taskId);
    await _storageService.deleteTask(taskId);
    state = state.where((task) => task.id != taskId).toList();
  }

  // Get count of important tasks
  int get importantTaskCount {
    return state.where((task) => task.isImportant).length;
  }
}

final taskNotifierProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  final storageService = ref.read(storageServiceProvider);
  final notificationService = ref.read(notificationServiceProvider);
  return TaskNotifier(storageService, notificationService);
});

// Filtered providers for easy access
final todaysTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(taskNotifierProvider);
  return tasks.where((task) => !task.isImportant).toList();
});

final importantTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(taskNotifierProvider);
  return tasks.where((task) => task.isImportant).toList();
});

// ═══════════════════════════════════════════════════════════════════
// REFLECTION PROVIDERS
// ═══════════════════════════════════════════════════════════════════

class ReflectionNotifier extends StateNotifier<Reflection?> {
  final StorageService _storageService;
  static const _uuid = Uuid();

  ReflectionNotifier(this._storageService) : super(null) {
    _loadTodaysReflection();
  }

  void _loadTodaysReflection() {
    state = _storageService.getTodaysReflection();
  }

  // Save today's reflection
  Future<void> saveReflection(MoodType mood) async {
    final reflection = Reflection(
      id: _uuid.v4(),
      date: DateTime.now(),
      mood: mood,
    );

    await _storageService.addReflection(reflection);
    state = reflection;
  }

  // Check if reflection exists for today
  bool get hasReflectedToday => state != null;
}

final reflectionNotifierProvider = StateNotifierProvider<ReflectionNotifier, Reflection?>((ref) {
  final storageService = ref.read(storageServiceProvider);
  return ReflectionNotifier(storageService);
});

// ═══════════════════════════════════════════════════════════════════
// SETTINGS PROVIDERS
// ═══════════════════════════════════════════════════════════════════

class SettingsNotifier extends StateNotifier<AppSettings> {
  final StorageService _storageService;

  SettingsNotifier(this._storageService) : super(AppSettings()) {
    _loadSettings();
  }

  void _loadSettings() {
    state = _storageService.getSettings();
  }

  // Toggle dark mode
  Future<void> toggleDarkMode() async {
    state = state.copyWith(isDarkMode: !state.isDarkMode);
    await _storageService.saveSettings(state);
  }

  // Toggle reflection prompt
  Future<void> toggleReflectionPrompt() async {
    state = state.copyWith(showReflectionPrompt: !state.showReflectionPrompt);
    await _storageService.saveSettings(state);
  }

  // Mark reflection prompt as shown for today
  Future<void> markReflectionPromptShown() async {
    state = state.copyWith(lastReflectionPromptDate: DateTime.now());
    await _storageService.saveSettings(state);
  }
}

final settingsNotifierProvider = StateNotifierProvider<SettingsNotifier, AppSettings>((ref) {
  final storageService = ref.read(storageServiceProvider);
  return SettingsNotifier(storageService);
});
