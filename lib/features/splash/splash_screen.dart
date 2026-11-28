import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../../core/services/session_service.dart';
import '../../shared/widgets/custom_button.dart';
import '../auth/login_screen.dart';
import '../home/home_screen.dart';
import 'onboarding_screen.dart';

/// Signature Opening Box Splash Screen for ReviewBox.
/// Color palette: Purple, Deep Violet, Golden Yellow, and Soft White.
/// Animation sequence (~3 sec):
/// 1. ReviewBox 3D box & logo appears in the center.
/// 2. Box lid opens smoothly.
/// 3. Warm golden light emerges from inside.
/// 4. A soft white review card rises out of the box.
/// 5. Five golden stars animate one by one on the card.
/// 6. Review card returns inside the box.
/// 7. Box closes and app transitions to the next screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  bool _checkingSession = true;

  late AnimationController _splashController;

  // Staggered animation timelines (0.0 - 1.0 mapping across ~3.2s)
  late Animation<double> _boxScale;
  late Animation<double> _boxFade;
  late Animation<double> _lidOpen;
  late Animation<double> _goldenLight;
  late Animation<double> _cardRise;
  late Animation<double> _cardReturn;
  late Animation<double> _lidClose;

  // Star staggered animations
  late List<Animation<double>> _starScales;

  late AnimationController _actionAnimController;
  late Animation<double> _actionFade;
  late Animation<Offset> _actionSlide;

  @override
  void initState() {
    super.initState();

    // Main 3.2-second Signature Box Splash Animation Controller
    _splashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );

    // 1. Box Entrance (0.0 - 0.18)
    _boxScale = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.0, 0.18, curve: Curves.easeOutBack),
      ),
    );

    _boxFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.0, 0.12, curve: Curves.easeIn),
      ),
    );

    // 2. Lid Opening (0.18 - 0.35)
    _lidOpen = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.18, 0.35, curve: Curves.easeInOutCubic),
      ),
    );

    // 3. Golden Light Emerging (0.28 - 0.50)
    _goldenLight = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.28, 0.50, curve: Curves.easeOut),
      ),
    );

    // 4. Review Card Rising (0.38 - 0.65)
    _cardRise = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.38, 0.65, curve: Curves.easeOutCubic),
      ),
    );

    // 5. Five Golden Stars Animating One by One (0.52 - 0.80)
    _starScales = List.generate(5, (i) {
      final double start = 0.52 + (i * 0.05);
      final double end = (start + 0.10).clamp(0.0, 1.0);
      return Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: _splashController,
          curve: Interval(start, end, curve: Curves.elasticOut),
        ),
      );
    });

    // 6. Review Card Returning Inside (0.78 - 0.88)
    _cardReturn = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.78, 0.88, curve: Curves.easeInCubic),
      ),
    );

    // 7. Box Closing (0.86 - 0.98)
    _lidClose = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _splashController,
        curve: const Interval(0.86, 0.98, curve: Curves.easeInOutCubic),
      ),
    );

    // Action buttons animation (shown if not logged in after splash completes)
    _actionAnimController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _actionFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _actionAnimController, curve: Curves.easeOut),
    );

    _actionSlide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero).animate(
      CurvedAnimation(parent: _actionAnimController, curve: Curves.easeOutCubic),
    );

    _splashController.forward();
    _checkExistingSession();
  }

  @override
  void dispose() {
    _splashController.dispose();
    _actionAnimController.dispose();
    super.dispose();
  }

  Future<void> _checkExistingSession() async {
    // Complete the 3.2-second opening signature splash sequence
    await Future.delayed(const Duration(milliseconds: 3250));

    bool hasSession = false;
    try {
      hasSession = await SessionService.isLoggedIn();
    } catch (_) {}

    bool hasFirebaseUser = false;
    try {
      hasFirebaseUser =
          Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;
    } catch (_) {}

    if (mounted && (hasSession || hasFirebaseUser)) {
      Navigator.pushAndRemoveUntil(
        context,
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 650),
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
    // Palette: Purple, Deep Violet, Golden Yellow, and Soft White
    const Color deepViolet = Color(0xFF1E1B4B);
    const Color purpleMid = Color(0xFF2E1065);
    const Color purpleVibrant = Color(0xFF6D28D9);
    const Color goldenYellow = Color(0xFFFBBF24);
    const Color softWhite = Color(0xFFFAFAFA);

    return Scaffold(
      backgroundColor: deepViolet,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              deepViolet,
              purpleMid,
              Color(0xFF0F0C29),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Signature Animated Opening Box Stage
              AnimatedBuilder(
                animation: _splashController,
                builder: (context, child) {
                  // Compute net lid angle (opens, then closes near end)
                  final double openProgress = _lidOpen.value;
                  final double closeProgress = _lidClose.value;
                  final double currentLidAngle = (openProgress - closeProgress).clamp(0.0, 1.0);

                  // Compute card height offset (rises out, then returns inside)
                  final double riseProgress = _cardRise.value;
                  final double returnProgress = _cardReturn.value;
                  final double currentCardRise = (riseProgress - returnProgress).clamp(0.0, 1.0);

                  return FadeTransition(
                    opacity: _boxFade,
                    child: ScaleTransition(
                      scale: _boxScale,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 240,
                            height: 240,
                            child: Stack(
                              alignment: Alignment.center,
                              clipBehavior: Clip.none,
                              children: [
                                // 1. Warm Golden Light Beam Emerging from Inside Box
                                if (currentLidAngle > 0.1)
                                  Opacity(
                                    opacity: _goldenLight.value * currentLidAngle,
                                    child: Transform.scale(
                                      scale: 1.0 + (currentLidAngle * 0.4),
                                      child: Container(
                                        width: 200,
                                        height: 200,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          gradient: RadialGradient(
                                            colors: [
                                              goldenYellow.withValues(alpha: 0.85),
                                              goldenYellow.withValues(alpha: 0.35),
                                              Colors.transparent,
                                            ],
                                            stops: const [0.0, 0.45, 1.0],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                // 2. Soft White Review Card Rising out of the Box
                                Positioned(
                                  top: 50 - (currentCardRise * 105),
                                  child: Opacity(
                                    opacity: currentCardRise.clamp(0.0, 1.0),
                                    child: Transform.scale(
                                      scale: 0.85 + (currentCardRise * 0.15),
                                      child: Container(
                                        width: 170,
                                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                        decoration: BoxDecoration(
                                          color: softWhite,
                                          borderRadius: BorderRadius.circular(16),
                                          boxShadow: [
                                            BoxShadow(
                                              color: goldenYellow.withValues(alpha: 0.4),
                                              blurRadius: 20,
                                              offset: const Offset(0, 8),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                ClipRRect(
                                                  borderRadius: BorderRadius.all(Radius.circular(8)),
                                                  child: Image(
                                                    image: AssetImage('assets/images/purple_r_box_logo.png'),
                                                    width: 24,
                                                    height: 24,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                Flexible(
                                                  child: Text(
                                                    'ReviewBox',
                                                    style: TextStyle(
                                                      color: purpleMid,
                                                      fontSize: 13,
                                                      fontWeight: FontWeight.w900,
                                                      letterSpacing: -0.3,
                                                    ),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 8),

                                            // 5 Golden Stars Animating One by One
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: List.generate(5, (i) {
                                                return Transform.scale(
                                                  scale: _starScales[i].value,
                                                  child: const Padding(
                                                    padding: EdgeInsets.symmetric(horizontal: 2),
                                                    child: Icon(
                                                      Icons.star_rounded,
                                                      color: goldenYellow,
                                                      size: 22,
                                                    ),
                                                  ),
                                                );
                                              }),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                // 3. 3D ReviewBox Container Body
                                Positioned(
                                  bottom: 20,
                                  child: Container(
                                    width: 130,
                                    height: 100,
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(
                                        colors: [purpleVibrant, purpleMid],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                      borderRadius: BorderRadius.circular(22),
                                      border: Border.all(
                                        color: goldenYellow.withValues(alpha: 0.7),
                                        width: 2.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.5),
                                          blurRadius: 24,
                                          offset: const Offset(0, 12),
                                        ),
                                        BoxShadow(
                                          color: purpleVibrant.withValues(alpha: 0.4),
                                          blurRadius: 16,
                                          offset: const Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    alignment: Alignment.center,
                                    child: Stack(
                                      alignment: Alignment.center,
                                      children: [
                                        const Text(
                                          'R',
                                          style: TextStyle(
                                            fontFamily: 'serif',
                                            fontSize: 44,
                                            fontWeight: FontWeight.w900,
                                            color: softWhite,
                                          ),
                                        ),
                                        const Positioned(
                                          top: 14,
                                          right: 28,
                                          child: Icon(
                                            Icons.star_rounded,
                                            color: goldenYellow,
                                            size: 16,
                                          ),
                                        ),
                                        Positioned(
                                          bottom: 12,
                                          child: Text(
                                            'REVIEWBOX',
                                            style: TextStyle(
                                              color: softWhite.withValues(alpha: 0.9),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              letterSpacing: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                // 4. Smooth Opening/Closing 3D Box Lid
                                Positioned(
                                  top: 85 - (currentLidAngle * 35),
                                  child: Transform(
                                    alignment: Alignment.topCenter,
                                    transform: Matrix4.identity()
                                      ..setEntry(3, 2, 0.002)
                                      ..rotateX(-currentLidAngle * math.pi * 0.45),
                                    child: Container(
                                      width: 138,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [purpleVibrant, Color(0xFF7C3AED)],
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: goldenYellow,
                                          width: 2.0,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha: 0.3),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: Container(
                                        width: 28,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: goldenYellow,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 18),

                          const Text(
                            'ReviewBox',
                            style: TextStyle(
                              color: softWhite,
                              fontSize: 34,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.8,
                            ),
                          ),

                          const SizedBox(height: 6),

                          Text(
                            'Real Reviews. Better Choices.',
                            style: TextStyle(
                              color: softWhite.withValues(alpha: 0.8),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),

                          if (_checkingSession) ...[
                            const SizedBox(height: 24),
                            SizedBox(
                              width: 100,
                              child: LinearProgressIndicator(
                                backgroundColor: softWhite.withValues(alpha: 0.15),
                                color: goldenYellow,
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

              // Bottom Section: Shown if not logged in after splash animation finishes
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
                              color: softWhite.withValues(alpha: 0.4),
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
                                  color: goldenYellow,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.star_rounded, size: 10, color: purpleMid),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'REVIEWBOX',
                                style: TextStyle(
                                  color: softWhite,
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
