import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

import 'core/network/api_service.dart';
import 'core/services/session_service.dart';
import 'core/services/theme_service.dart';
import 'core/theme/app_theme.dart';
import 'features/splash/splash_screen.dart';
import 'features/auth/login_screen.dart';
import 'firebase_options.dart';

// Global notifiers for theme and language
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.system);
final ValueNotifier<String> languageNotifier = ValueNotifier('en'); // Default to English

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Auto-seed initial reviews collection into Firebase Firestore Cloud Database
  try {
    ApiService.seedInitialReviewsToFirestore();
  } catch (e) {
    debugPrint('Firestore seed on startup: $e');
  }

  // Initialize permanently saved theme (defaults to system theme & syncs with core server)
  await ThemeService.initTheme();

  // --- Language: restore saved choice, otherwise auto-detect system locale ---
  final savedLanguage = await SessionService.getSavedLanguage();
  if (savedLanguage == 'en' || savedLanguage == 'bn') {
    languageNotifier.value = savedLanguage!;
  } else {
    try {
      final Locale systemLocale =
          WidgetsBinding.instance.platformDispatcher.locale;

      if (systemLocale.languageCode == 'bn') {
        languageNotifier.value = 'bn'; // Set to Bangla if device is in Bangla
      }
    } catch (e) {
      debugPrint('Could not detect system locale: $e');
    }
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  runApp(const ReviewBoxApp());
}

class ReviewBoxApp extends StatelessWidget {
  const ReviewBoxApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, currentMode, __) {
        return ValueListenableBuilder<String>(
          valueListenable: languageNotifier,
          builder: (_, currentLang, __) {
            return MaterialApp(
              title: 'ReviewBox',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: currentMode,
              home: const SplashScreen(),
              routes: {
                '/login': (context) => const LoginScreen(),
              },
            );
          },
        );
      },
    );
  }
}