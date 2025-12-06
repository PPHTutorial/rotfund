import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'core/theme/app_theme.dart';
import 'core/providers/app_providers.dart';
import 'core/router/app_router.dart';
import 'core/utils/responsive.dart';
import 'core/utils/api_client.dart';
import 'core/services/device_fingerprint_service.dart';
import 'core/constants/app_constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables (safe - won't fail if file doesn't exist)
  try {
    await dotenv.load(fileName: '.env');
  } catch (e) {
    // .env file not found - will use defaults from code
    debugPrint('Warning: .env file not found, using defaults');
  }

  // Initialize API Client
  ApiClient.initialize();

  // Initialize Device Fingerprinting
  await DeviceFingerprintService.generateFingerprint();

  runApp(const ProviderScope(child: RotfundApp()));
}

class RotfundApp extends ConsumerWidget {
  const RotfundApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDarkMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);
    final appInit = ref.watch(appInitializationProvider);

    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        // Set system UI overlay style to match background color
        final isDark = isDarkMode;
        final backgroundColor = isDark
            ? AppTheme.darkSecondary
            : AppTheme.lightSecondary;

        final systemUiOverlayStyle = SystemUiOverlayStyle(
          statusBarColor: backgroundColor,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
          systemNavigationBarColor: backgroundColor,
          systemNavigationBarIconBrightness: isDark
              ? Brightness.light
              : Brightness.dark,
          systemNavigationBarDividerColor: backgroundColor,
        );
        return appInit.when(
          data: (initialized) => initialized
              ? MaterialApp.router(
                  title: AppConstants.appName,
                  debugShowCheckedModeBanner: false,
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
                  routerConfig: router,
                  builder: (context, widget) {
                    Responsive.init(context);
                    return AnnotatedRegion<SystemUiOverlayStyle>(
                      value: systemUiOverlayStyle,
                      child: MediaQuery(
                        data: MediaQuery.of(context).copyWith(
                          textScaler: TextScaler.linear(
                            1.0,
                          ), // Prevent system font scaling issues
                        ),
                        child: widget!,
                      ),
                    );
                  },
                )
              : MaterialApp(
                  debugShowCheckedModeBanner: false,
                  home: _ErrorPage(message: 'Failed to initialize app'),
                ),
          loading: () => MaterialApp(
            home: _LoadingPage(),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            builder: (context, widget) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: systemUiOverlayStyle,
                child: widget!,
              );
            },
          ),
          error: (error, stack) => MaterialApp(
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
            debugShowCheckedModeBanner: false,
            home: _ErrorPage(message: error.toString()),
            builder: (context, widget) {
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: systemUiOverlayStyle,
                child: widget!,
              );
            },
          ),
        );
      },
    );
  }
}

class _LoadingPage extends StatelessWidget {
  const _LoadingPage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(
                Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Initializing Rotfund...',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorPage extends StatelessWidget {
  final String message;

  const _ErrorPage({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 24),
              Text(
                'Initialization Error',
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
