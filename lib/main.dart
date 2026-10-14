import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';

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

  // --- Auto Translation Logic (Using WidgetsBinding) ---
  try {
    // Use WidgetsBinding to access the window/platform locale
    final Locale systemLocale =
        WidgetsBinding.instance.platformDispatcher.locale;

    if (systemLocale.languageCode == 'bn') {
      languageNotifier.value = 'bn'; // Set to Bangla if device is in Bangla
    }
  } catch (e) {
    debugPrint('Could not detect system locale: $e');
    // Fallback to 'en' (default)
  }
  // -----------------------------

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
