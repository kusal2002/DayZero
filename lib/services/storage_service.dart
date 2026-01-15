// Storage Service - manages all Hive database operations
// Handles tasks, reflections, and settings storage

import 'package:hive_flutter/hive_flutter.dart';
import '../models/task.dart';
import '../models/reflection.dart';
import '../models/settings.dart';
import '../models/mood_type.dart';

class StorageService {
  static const String tasksBoxName = 'tasks';
  static const String reflectionsBoxName = 'reflections';
  static const String settingsBoxName = 'settings';
  static const String settingsKey = 'app_settings';

  late Box<Task> _tasksBox;
  late Box<Reflection> _reflectionsBox;
  late Box<AppSettings> _settingsBox;

  // Initialize Hive and open boxes
  Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(TaskAdapter());
    Hive.registerAdapter(ReflectionAdapter());
    Hive.registerAdapter(MoodTypeAdapter());
    Hive.registerAdapter(AppSettingsAdapter());

    // Open boxes
    _tasksBox = await Hive.openBox<Task>(tasksBoxName);
    _reflectionsBox = await Hive.openBox<Reflection>(reflectionsBoxName);
    _settingsBox = await Hive.openBox<AppSettings>(settingsBoxName);
  }

  // ═══════════════════════════════════════════════════════════════════
  // TASKS
  // ═══════════════════════════════════════════════════════════════════

  List<Task> getAllTasks() {
    return _tasksBox.values.toList();
  }

  List<Task> getTodaysTasks() {
    final now = DateTime.now();
    return _tasksBox.values.where((task) {
      return task.createdAt.year == now.year &&
             task.createdAt.month == now.month &&
             task.createdAt.day == now.day;
    }).toList();
  }

  List<Task> getImportantTasks() {
    return _tasksBox.values.where((task) => task.isImportant).toList();
  }

  Future<void> addTask(Task task) async {
    await _tasksBox.put(task.id, task);
  }

  Future<void> updateTask(Task task) async {
    await task.save();
  }

  Future<void> deleteTask(String taskId) async {
    await _tasksBox.delete(taskId);
  }

  // Count of important tasks (for the 5-task limit)
  int get importantTaskCount {
    return _tasksBox.values.where((task) => task.isImportant).length;
  }

  // Delete all non-important tasks from previous days
  Future<void> deleteOldNonImportantTasks() async {
    final now = DateTime.now();
    final tasksToDelete = <String>[];

    for (final task in _tasksBox.values) {
      // Skip today's tasks
      if (task.createdAt.year == now.year &&
          task.createdAt.month == now.month &&
          task.createdAt.day == now.day) {
        continue;
      }

      // Delete if not important
      if (!task.isImportant) {
        tasksToDelete.add(task.id);
      }
    }

    for (final taskId in tasksToDelete) {
      await _tasksBox.delete(taskId);
    }
  }

  // ═══════════════════════════════════════════════════════════════════
  // REFLECTIONS
  // ═══════════════════════════════════════════════════════════════════

  List<Reflection> getAllReflections() {
    return _reflectionsBox.values.toList();
  }

  Reflection? getTodaysReflection() {
    final now = DateTime.now();
    try {
      return _reflectionsBox.values.firstWhere((reflection) {
        return reflection.date.year == now.year &&
               reflection.date.month == now.month &&
               reflection.date.day == now.day;
      });
    } catch (_) {
      return null;
    }
  }

  Future<void> addReflection(Reflection reflection) async {
    await _reflectionsBox.put(reflection.id, reflection);
  }

  // ═══════════════════════════════════════════════════════════════════
  // SETTINGS
  // ═══════════════════════════════════════════════════════════════════

  AppSettings getSettings() {
    return _settingsBox.get(settingsKey) ?? AppSettings();
  }

  Future<void> saveSettings(AppSettings settings) async {
    await _settingsBox.put(settingsKey, settings);
  }
}
