// Midnight Reset Service - the heart of "Today Only"
// At midnight, all non-important tasks vanish quietly
// No warnings, no guilt messages - just a fresh start

import 'package:hive_flutter/hive_flutter.dart';
import 'storage_service.dart';

class MidnightResetService {
  final StorageService _storageService;
  
  // Track the last reset date to avoid running multiple times
  static const String _lastResetKey = 'last_reset_date';
  late Box<String> _metaBox;

  MidnightResetService(this._storageService);

  // Initialize the service
  Future<void> init() async {
    _metaBox = await Hive.openBox<String>('midnight_reset_meta');
  }

  // Check and perform reset if needed
  // Called on app startup
  Future<bool> checkAndResetIfNeeded() async {
    final now = DateTime.now();
    final todayKey = _dateToKey(now);
    
    final lastResetKey = _metaBox.get(_lastResetKey);
    
    // If we've already reset today, skip
    if (lastResetKey == todayKey) {
      return false;
    }
    
    // Perform the reset
    await _performReset();
    
    // Save today's date as last reset
    await _metaBox.put(_lastResetKey, todayKey);
    
    return true;
  }

  // The actual reset logic
  Future<void> _performReset() async {
    // Delete all non-important tasks from previous days
    // Important tasks survive and carry over
    await _storageService.deleteOldNonImportantTasks();
  }

  // Convert date to string key (YYYY-MM-DD)
  String _dateToKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
