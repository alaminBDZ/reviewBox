import 'dart:async';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';
import 'otp_verify_screen.dart';

enum _UsernameStatus { idle, checking, available, taken }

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

  // TODO: replace with real backend call: GET /auth/username/check?u=...
  static const _fakeTakenNames = ['alamin', 'admin', 'test', 'reviewbox'];

  @override
  void dispose() {
    _debounce?.cancel();
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    _debounce?.cancel();

    final cleaned = value.trim().toLowerCase();
    if (cleaned.length < 3) {
      setState(() => _usernameStatus = _UsernameStatus.idle);
      return;
    }

    setState(() => _usernameStatus = _UsernameStatus.checking);

    // Debounce: wait 500ms after user stops typing before "calling API".
    _debounce = Timer(const Duration(milliseconds: 500), () async {
      await Future.delayed(const Duration(milliseconds: 400)); // simulate network
      if (!mounted) return;
      setState(() {
        _usernameStatus = _fakeTakenNames.contains(cleaned)
            ? _UsernameStatus.taken
            : _UsernameStatus.available;
      });
    });
  }

  String? _validateName(String? v) =>
      (v == null || v.trim().length < 2) ? 'Enter your full name' : null;

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w.\-]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email';
  }

  String? _validatePassword(String? v) {
    if (v == null || v.length < 6) return 'At least 6 characters';
    return null;
  }

  Future<void> _handleSignup() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_usernameStatus != _UsernameStatus.available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose an available username.')),
      );
      return;
    }

    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 1)); // TODO: real signup call
    if (!mounted) return;
    setState(() => _loading = false);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpVerifyScreen(contact: _emailCtrl.text.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 26),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Create account', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                Text('Join your campus review community.',
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 32),

                Text('Full name', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _nameCtrl,
                  hint: 'Md. Alamin Molla',
                  icon: Icons.person_outline_rounded,
                  validator: _validateName,
                ),
                const SizedBox(height: 20),

                Text('Username', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _usernameCtrl,
                  hint: 'e.g. alamin_24',
                  icon: Icons.alternate_email_rounded,
                  onChanged: _onUsernameChanged,
                  validator: (v) => (v == null || v.trim().length < 3)
                      ? 'Minimum 3 characters'
                      : null,
                  suffix: _buildUsernameSuffix(),
                ),
                _buildUsernameHint(theme),
                const SizedBox(height: 20),

                Text('Email', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _emailCtrl,
                  hint: 'you@university.edu',
                  icon: Icons.mail_outline_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: _validateEmail,
                ),
                const SizedBox(height: 20),

                Text('Password', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                CustomTextField(
                  controller: _passCtrl,
                  hint: '••••••••',
                  icon: Icons.lock_outline_rounded,
                  obscure: _obscure,
                  validator: _validatePassword,
                  suffix: IconButton(
                    icon: Icon(_obscure
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                const SizedBox(height: 30),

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

  Widget? _buildUsernameSuffix() {
    switch (_usernameStatus) {
      case _UsernameStatus.checking:
        return const Padding(
          padding: EdgeInsets.all(14),
          child: SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      case _UsernameStatus.available:
        return const Icon(Icons.check_circle_rounded, color: AppColors.success);
      case _UsernameStatus.taken:
        return const Icon(Icons.cancel_rounded, color: AppColors.error);
      case _UsernameStatus.idle:
        return null;
    }
  }

  Widget _buildUsernameHint(ThemeData theme) {
    String text;
    Color color;
    switch (_usernameStatus) {
      case _UsernameStatus.available:
        text = 'Username is available';
        color = AppColors.success;
        break;
      case _UsernameStatus.taken:
        text = 'Username is already taken';
        color = AppColors.error;
        break;
      case _UsernameStatus.checking:
        text = 'Checking availability...';
        color = theme.textTheme.bodyMedium?.color ?? Colors.grey;
        break;
      case _UsernameStatus.idle:
        return const SizedBox(height: 4);
    }
    return Padding(
      padding: const EdgeInsets.only(top: 6, left: 4),
      child: Text(text,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
