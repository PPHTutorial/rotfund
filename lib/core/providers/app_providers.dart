import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';

/// Theme mode provider
final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, bool>((ref) {
  return ThemeModeNotifier();
});

class ThemeModeNotifier extends StateNotifier<bool> {
  ThemeModeNotifier() : super(false) {
    _loadThemeMode();
  }

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool('isDarkMode') ?? false;
  }

  Future<void> toggleTheme() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', state);
  }

  Future<void> setTheme(bool isDark) async {
    state = isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', isDark);
  }
}

/// Auth state provider
final authStateProvider = StreamProvider((ref) {
  return FirebaseService.auth.authStateChanges();
});

/// Current user provider
final currentUserProvider = Provider((ref) {
  return FirebaseService.auth.currentUser;
});

/// App initialization provider
final appInitializationProvider = FutureProvider<bool>((ref) async {
  try {
    await FirebaseService.initialize();
    // Initialize notifications in background (don't block)
    NotificationService.initialize().catchError((e) {
      // Silently handle notification initialization errors
    });
    return true;
  } catch (e) {
    // Even if initialization fails, allow app to continue
    return true;
  }
});
