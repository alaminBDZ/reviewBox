import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/session_service.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import '../home/home_screen.dart';

enum _UsernameStatus {
  idle,
  checking,
  available,
  taken,
}

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  _UsernameStatus _usernameStatus = _UsernameStatus.idle;

  Timer? _debounce;

  bool _obscure = true;
  bool _loading = false;

  // Temporary username list.
  // We will replace this with real Firestore username checking later.
  static const _fakeTakenNames = [
    'alamin',
    'admin',
    'test',
    'reviewbox',
  ];

  @override
  void dispose() {
    _debounce?.cancel();

    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();

    super.dispose();
  }

  // ------------------------------------------------------------
  // USERNAME CHECK
  // ------------------------------------------------------------

  void _onUsernameChanged(String value) {
    _debounce?.cancel();

    final cleaned = value.trim().toLowerCase();

    if (cleaned.length < 3) {
      setState(() {
        _usernameStatus = _UsernameStatus.idle;
      });
      return;
    }

    setState(() {
      _usernameStatus = _UsernameStatus.checking;
    });

    _debounce = Timer(
      const Duration(milliseconds: 400),
      () async {
        try {
          final query = await FirebaseFirestore.instance
              .collection('users')
              .where('username', isEqualTo: cleaned)
              .get();

          if (!mounted) return;

          final isTakenInFirestore = query.docs.isNotEmpty;
          final isTakenInDemo = _fakeTakenNames.contains(cleaned);

          setState(() {
            _usernameStatus = (isTakenInFirestore || isTakenInDemo)
                ? _UsernameStatus.taken
                : _UsernameStatus.available;
          });
        } catch (_) {
          if (!mounted) return;
          setState(() {
            _usernameStatus = _fakeTakenNames.contains(cleaned)
                ? _UsernameStatus.taken
                : _UsernameStatus.available;
          });
        }
      },
    );
  }

  // ------------------------------------------------------------
  // VALIDATION
  // ------------------------------------------------------------

  String? _validateName(String? v) {
    if (v == null || v.trim().length < 2) {
      return 'Enter your full name';
    }

    return null;
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) {
      return 'Email is required';
    }

    final ok = RegExp(
      r'^[\w.\-]+@([\w-]+\.)+[\w-]{2,4}$',
    ).hasMatch(v.trim());

    return ok ? null : 'Enter a valid email';
  }

  String? _validatePassword(String? v) {
    if (v == null || v.length < 6) {
      return 'At least 6 characters';
    }

    return null;
  }

  // ------------------------------------------------------------
  // FIREBASE SIGN UP
  // ------------------------------------------------------------

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();

    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Make sure username is available
    if (_usernameStatus != _UsernameStatus.available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please choose an available username.',
          ),
        ),
      );

      return;
    }

    setState(() {
      _loading = true;
    });

    try {
      // --------------------------------------------------------
      // 1. CREATE USER IN FIREBASE AUTHENTICATION
      // --------------------------------------------------------

      final UserCredential userCredential =
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
      );

      // Get Firebase user
      final User? user = userCredential.user;

      if (user == null) {
        throw Exception('User creation failed.');
      }

      // Update Firebase Auth Display Name
      await user.updateDisplayName(_nameCtrl.text.trim());

      // --------------------------------------------------------
      // 2. CREATE USER DOCUMENT IN FIRESTORE
      // --------------------------------------------------------

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .set({
        'uid': user.uid,
        'name': _nameCtrl.text.trim(),
        'username': _usernameCtrl.text.trim().toLowerCase(),
        'email': _emailCtrl.text.trim(),
        'reviewsCount': 0,
        'helpfulVotes': 0,
        'savedCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // --------------------------------------------------------
      // 3. SUCCESS
      // --------------------------------------------------------

      await SessionService.saveSession(
        email: _emailCtrl.text.trim(),
        isGuest: false,
      );

      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      final messenger = ScaffoldMessenger.of(context);

      // Go to Home Screen
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
            (route) => false,
      );

      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'Account created successfully!',
          ),
        ),
      );
    }

    // ----------------------------------------------------------
    // FIREBASE AUTHENTICATION ERRORS
    // ----------------------------------------------------------

    on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered.';
          break;

        case 'invalid-email':
          message = 'Please enter a valid email address.';
          break;

        case 'weak-password':
          message = 'Password is too weak.';
          break;

        case 'network-request-failed':
          message = 'Network error. Check your internet connection.';
          break;

        case 'operation-not-allowed':
          message = 'Email/Password authentication is not enabled.';
          break;

        default:
          message = e.message ?? 'Something went wrong.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
        ),
      );
    }

    // ----------------------------------------------------------
    // OTHER ERRORS
    // ----------------------------------------------------------

    catch (e) {
      if (!mounted) return;

      setState(() {
        _loading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Something went wrong: $e',
          ),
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
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 26,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                Text(
                  'Create account',
                  style: theme.textTheme.headlineMedium,
                ),

                const SizedBox(height: 8),

                Text(
                  'Join your campus review community.',
                  style: theme.textTheme.bodyMedium,
                ),

                const SizedBox(height: 32),

                // ------------------------------------------------
                // FULL NAME
                // ------------------------------------------------

                Text(
                  'Full name',
                  style: theme.textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                CustomTextField(
                  controller: _nameCtrl,
                  hint: 'Md. Alamin Molla',
                  icon: Icons.person_outline_rounded,
                  validator: _validateName,
                ),

                const SizedBox(height: 20),

                // ------------------------------------------------
                // USERNAME
                // ------------------------------------------------

                Text(
                  'Username',
                  style: theme.textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                CustomTextField(
                  controller: _usernameCtrl,
                  hint: 'e.g. alamin_24',
                  icon: Icons.alternate_email_rounded,
                  onChanged: _onUsernameChanged,
                  validator: (v) {
                    if (v == null || v.trim().length < 3) {
                      return 'Minimum 3 characters';
                    }

                    return null;
                  },
                  suffix: _buildUsernameSuffix(),
                ),

                _buildUsernameHint(theme),

                const SizedBox(height: 20),

                // ------------------------------------------------
                // EMAIL
                // ------------------------------------------------

                Text(
                  'Email',
                  style: theme.textTheme.titleMedium,
                ),

                const SizedBox(height: 8),

                CustomTextField(
                  controller: _emailCtrl,
                  hint: 'you@university.edu',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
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

                CustomTextField(
                  controller: _passCtrl,
                  hint: '••••••••',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscure,
                  validator: _validatePassword,
                  suffix: IconButton(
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

                const SizedBox(height: 30),

                // ------------------------------------------------
                // CREATE ACCOUNT BUTTON
                // ------------------------------------------------

                CustomButton(
                  label: 'Create Account',
                  loading: _loading,
                  onPressed: _handleSignup,
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // USERNAME STATUS ICON
  // ------------------------------------------------------------

  Widget? _buildUsernameSuffix() {
    switch (_usernameStatus) {
      case _UsernameStatus.checking:
        return const Padding(
          padding: EdgeInsets.all(14),
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        );

      case _UsernameStatus.available:
        return const Icon(
          Icons.check_circle_rounded,
          color: AppColors.success,
        );

      case _UsernameStatus.taken:
        return const Icon(
          Icons.cancel_rounded,
          color: AppColors.error,
        );

      case _UsernameStatus.idle:
        return null;
    }
  }

  // ------------------------------------------------------------
  // USERNAME STATUS TEXT
  // ------------------------------------------------------------

  Widget _buildUsernameHint(ThemeData theme) {
    String text;
    Color color;
    IconData icon;

    switch (_usernameStatus) {
      case _UsernameStatus.available:
        text = '✓ "@${_usernameCtrl.text.trim().toLowerCase()}" is UNIQUE & Available!';
        color = AppColors.success;
        icon = Icons.check_circle_rounded;
        break;

      case _UsernameStatus.taken:
        text = '✗ "@${_usernameCtrl.text.trim().toLowerCase()}" is already TAKEN!';
        color = AppColors.error;
        icon = Icons.cancel_rounded;
        break;

      case _UsernameStatus.checking:
        text = '⚡ Checking uniqueness in Cloud Firestore...';
        color = AppColors.primary;
        icon = Icons.sync_rounded;
        break;

      case _UsernameStatus.idle:
        return const Padding(
          padding: EdgeInsets.only(top: 4, left: 4),
          child: Text(
            'Type at least 3 characters for real-time verification',
            style: TextStyle(fontSize: 11, color: Colors.grey),
          ),
        );
    }

    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 2),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}