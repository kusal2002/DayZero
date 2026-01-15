// Today Only - A calm, minimalist productivity app
// Main entry point - initializes services and runs the app

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/storage_service.dart';
import 'services/notification_service.dart';
import 'services/midnight_reset_service.dart';
import 'providers/providers.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize services
  final storageService = StorageService();
  await storageService.init();

  final notificationService = NotificationService();
  await notificationService.init();

  final midnightResetService = MidnightResetService(storageService);
  await midnightResetService.init();

  // Perform midnight reset check on app start
  await midnightResetService.checkAndResetIfNeeded();

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
        notificationServiceProvider.overrideWithValue(notificationService),
        midnightResetServiceProvider.overrideWithValue(midnightResetService),
      ],
      child: const TodayOnlyApp(),
    ),
  );
}

class TodayOnlyApp extends ConsumerWidget {
  const TodayOnlyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsNotifierProvider);

    return MaterialApp(
      title: 'Today Only',
      
      // No debug banner
      debugShowCheckedModeBanner: false,
      
      // Theme
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      
      // Home screen
      home: const HomeScreen(),
    );
  }
}
