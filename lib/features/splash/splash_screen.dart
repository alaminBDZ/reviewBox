import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/session_service.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/custom_button.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import 'onboarding_screen.dart';

/// Facebook-inspired aesthetic opening splash screen.
/// Features a central logo with glowing aura pulse animation, a "from REVIEWBOX"
/// footer during loading, and a smooth animated transition to HomeScreen or Onboarding.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  bool _checkingSession = true;

  late AnimationController _logoAnimController;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;

  late AnimationController _auraAnimController;
  late Animation<double> _auraPulse;

  late AnimationController _actionAnimController;
  late Animation<double> _actionFade;
  late Animation<Offset> _actionSlide;

  @override
  void initState() {
    super.initState();

    // 1. Central logo entrance animation
    _logoAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _logoScale = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimController, curve: Curves.easeOutBack),
    );

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _logoAnimController, curve: Curves.easeIn),
    );

    // 2. Ambient aura pulse animation (around central logo)
    _auraAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _auraPulse = Tween<double>(begin: 0.9, end: 1.25).animate(
      CurvedAnimation(parent: _auraAnimController, curve: Curves.easeInOut),
    );

    // 3. Action buttons animation (shown if not logged in)
    _actionAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _actionFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _actionAnimController, curve: Curves.easeOut),
    );

    _actionSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
      CurvedAnimation(parent: _actionAnimController, curve: Curves.easeOutCubic),
    );

    _logoAnimController.forward();
    _checkExistingSession();
  }

  @override
  void dispose() {
    _logoAnimController.dispose();
    _auraAnimController.dispose();
    _actionAnimController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingSession() async {
    // Elegant opening delay (1.8s) for Facebook-like splash experience
    await Future.delayed(const Duration(milliseconds: 1800));

    bool hasSession = false;
    try {
      hasSession = await SessionService.isLoggedIn();
    } catch (_) {
      // Local storage unavailable (e.g. unit tests) - treat as logged out.
    }

    bool hasFirebaseUser = false;
    try {
      hasFirebaseUser =
          Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;
    } catch (_) {
      // Firebase not initialized - fall back to the cached session only.
    }

    if (mounted && (hasSession || hasFirebaseUser)) {
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, animation, __) => FadeTransition(
            opacity: animation,
            child: const HomeScreen(),
          ),
        ),
        (route) => false,
      );
      return;
    }

    if (mounted) {
      setState(() => _checkingSession = false);
      _actionAnimController.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.splashDark,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF070B12),
              Color(0xFF0B1426),
              Color(0xFF0D231E),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Central Logo & Pulsing Aura
              AnimatedBuilder(
                animation: Listenable.merge([_logoAnimController, _auraAnimController]),
                builder: (context, child) {
                  return FadeTransition(
                    opacity: _logoFade,
                    child: ScaleTransition(
                      scale: _logoScale,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              // Facebook-style ambient glowing aura ring
                              if (_checkingSession)
                                Transform.scale(
                                  scale: _auraPulse.value,
                                  child: Container(
                                    width: 140,
                                    height: 140,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          AppColors.primary.withValues(alpha: 0.35),
                                          AppColors.secondary.withValues(alpha: 0.1),
                                          Colors.transparent,
                                        ],
                                        stops: const [0.0, 0.6, 1.0],
                                      ),
                                    ),
                                  ),
                                ),

                              // Unique App Logo
                              const AppLogo(
                                size: AppLogoSize.xlarge,
                                animated: true,
                              ),
                            ],
                          ),

                          const SizedBox(height: 28),

                          const Text(
                            'ReviewBox',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 36,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.8,
                            ),
                          ),

                          const SizedBox(height: 8),

                          Text(
                            'Real Reviews. Better Choices.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            'By Students. For Students.',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.55),
                              fontSize: 13,
                            ),
                          ),

                          if (_checkingSession) ...[
                            const SizedBox(height: 36),
                            SizedBox(
                              width: 120,
                              child: LinearProgressIndicator(
                                backgroundColor: Colors.white.withValues(alpha: 0.1),
                                color: AppColors.primary,
                                minHeight: 2.5,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Bottom Section:
              // When loading: Facebook-style "from REVIEWBOX" footer signature
              // When finished & not logged in: Slide-in Action Buttons
              Positioned(
                bottom: 30,
                left: 28,
                right: 28,
                child: _checkingSession
                    ? Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'from',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.4),
                              fontSize: 12,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 16,
                                height: 16,
                                decoration: const BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.star_rounded, size: 10, color: Colors.white),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'REVIEWBOX',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 2.2,
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : FadeTransition(
                        opacity: _actionFade,
                        child: SlideTransition(
                          position: _actionSlide,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomButton(
                                label: 'Get Started',
                                onPressed: () => Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (_) => const OnboardingScreen()),
                                ),
                              ),
                              const SizedBox(height: 14),
                              CustomButton(
                                label: 'Sign In',
                                outlined: true,
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
