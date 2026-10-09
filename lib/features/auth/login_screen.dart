import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_colors.dart';
import '../home/home_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _obscure = true;
  bool _loading = false;
  bool _forgotLoading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // EMAIL VALIDATION
  // ------------------------------------------------------------

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Email is required';
    }

    final ok = RegExp(
      r'^[\w.\-]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(v.trim());

    if (!ok) {
      return 'Enter a valid email';
    }

    return null;
  }

  // ------------------------------------------------------------
  // PASSWORD VALIDATION
  // ------------------------------------------------------------

  String? _validatePassword(String? v) {
    if (v == null || v.isEmpty) {
      return 'Password is required';
    }

    if (v.length < 6) {
      return 'At least 6 characters';
    }

    return null;
  }

  // ------------------------------------------------------------
  // FIREBASE LOGIN
  // ------------------------------------------------------------

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      // Firebase Authentication Login
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      // Login successful
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
            (route) => false,
      );
    }

    // ----------------------------------------------------------
    // FIREBASE AUTH ERRORS
    // ----------------------------------------------------------

    on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      String message;

      switch (e.code) {
        case 'invalid-credential':
          message = 'Invalid email or password.';
          break;

        case 'user-not-found':
          message = 'No account found with this email.';
          break;

        case 'wrong-password':
          message = 'Incorrect password.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'user-disabled':
          message = 'This account has been disabled.';
          break;

        case 'too-many-requests':
          message = 'Too many attempts. Please try again later.';
          break;

        case 'network-request-failed':
          message = 'Network error. Check your internet connection.';
          break;

        default:
          message = e.message ?? 'Login failed.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    }

    catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
        ),
      );
    }
  }

  // ------------------------------------------------------------
  // FORGOT PASSWORD
  // ------------------------------------------------------------

  Future<void> _handleForgotPassword() async {
    final email = _emailCtrl.text.trim();

    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your email first.'),
        ),
      );
      return;
    }

    final emailError = _validateEmail(email);

    if (emailError != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(emailError),
        ),
      );
      return;
    }

    setState(() {
      _forgotLoading = true;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      setState(() {
        _forgotLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password reset email sent. Check your inbox.',
          ),
        ),
      );
    }

    on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _forgotLoading = false;
      });

      String message;

      switch (e.code) {
        case 'user-not-found':
          message = 'No account found with this email.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'network-request-failed':
          message = 'Network error. Check your internet connection.';
          break;

        default:
          message = e.message ?? 'Could not send reset email.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    }

    catch (e) {
      if (!mounted) return;

      setState(() {
        _forgotLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
        ),
      );
    }
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 40),

                // ------------------------------------------------
                // LOGO
                // ------------------------------------------------

                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    gradient: AppColors.primaryGradient,
                    borderRadius: BorderRadius.all(
                      Radius.circular(22),
                    ),
                  ),
                  child: const Icon(
                    Icons.rate_review_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),

                const SizedBox(height: 28),

                Text(
                  'Welcome back',
                  style: theme.textTheme.headlineMedium,
                ),

                const SizedBox(height: 8),

                Text(
                  'Log in to keep sharing honest reviews with your campus.',
                  style: theme.textTheme.bodyMedium,
                ),

                const SizedBox(height: 36),

                // ------------------------------------------------
                // EMAIL
                // ------------------------------------------------

                Text(
                  'Email',
                  style: theme.textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                  decoration: const InputDecoration(
                    hintText: 'you@university.edu',
                    prefixIcon: Icon(
                      Icons.mail_outline_rounded,
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ------------------------------------------------
                // PASSWORD
                // ------------------------------------------------

                Text(
                  'Password',
                  style: theme.textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _passCtrl,
                  obscureText: _obscure,
                  validator: _validatePassword,
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscure = !_obscure;
                        });
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // ------------------------------------------------
                // FORGOT PASSWORD
                // ------------------------------------------------

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed:
                    _forgotLoading ? null : _handleForgotPassword,
                    child: _forgotLoading
                        ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                        : const Text(
                      'Forgot password?',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // ------------------------------------------------
                // LOGIN BUTTON
                // ------------------------------------------------

                ElevatedButton(
                  onPressed: _loading ? null : _handleLogin,
                  child: _loading
                      ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Log In'),
                ),

                const SizedBox(height: 14),

                // ------------------------------------------------
                // INSTANT DEMO LOGIN BUTTON (NO PASSWORD NEEDED)
                // ------------------------------------------------

                OutlinedButton.icon(
                  onPressed: () async {
                    try {
                      await FirebaseAuth.instance.signInAnonymously();
                    } catch (_) {
                      // Allow direct instant view even if anonymous auth is off
                    }
                    if (!mounted) return;
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeScreen(),
                      ),
                      (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.flash_on_rounded,
                    color: AppColors.secondary,
                  ),
                  label: const Text(
                    'Instant Demo View (No Password)',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.secondary,
                    side: const BorderSide(
                      color: AppColors.secondary,
                      width: 1.5,
                    ),
                    minimumSize: const Size.fromHeight(52),
                  ),
                ),

                const SizedBox(height: 24),

                // ------------------------------------------------
                // SIGN UP
                // ------------------------------------------------

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: theme.textTheme.bodyMedium,
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignupScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}