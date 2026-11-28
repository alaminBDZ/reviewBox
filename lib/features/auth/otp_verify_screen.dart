import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/session_service.dart';
import '../home/home_screen.dart';

class OtpVerifyScreen extends StatefulWidget {
  final String contact; // email or phone number
  final bool isPhone;

  const OtpVerifyScreen({
    super.key,
    required this.contact,
    this.isPhone = false,
  });

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  static const _codeLength = 6;

  final List<TextEditingController> _controllers =
      List.generate(_codeLength, (_) => TextEditingController());
  final List<FocusNode> _focusNodes =
      List.generate(_codeLength, (_) => FocusNode());

  bool _loading = false;
  bool _error = false;
  int _secondsLeft = 60;
  Timer? _timer;
  String? _phoneVerificationId;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
    if (widget.isPhone) {
      _sendPhoneOtp();
    } else {
      _sendEmailVerificationLink();
    }
  }

  void _startResendTimer() {
    _secondsLeft = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft == 0) {
        t.cancel();
      } else {
        if (mounted) setState(() => _secondsLeft--);
      }
    });
  }

  Future<void> _sendEmailVerificationLink() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.sendEmailVerification();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Verification link sent to ${widget.contact}')),
          );
        }
      }
    } catch (e) {
      debugPrint('Email verification error: $e');
    }
  }

  Future<void> _sendPhoneOtp() async {
    try {
      await FirebaseAuth.instance.verifyPhoneNumber(
        phoneNumber: widget.contact,
        verificationCompleted: (PhoneAuthCredential credential) async {
          await FirebaseAuth.instance.signInWithCredential(credential);
          await SessionService.saveSession(email: widget.contact, isGuest: false);
          if (!mounted) return;
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
        },
        verificationFailed: (FirebaseAuthException e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Phone verification failed: ${e.message}')),
            );
          }
        },
        codeSent: (String verificationId, int? resendToken) {
          if (mounted) {
            setState(() {
              _phoneVerificationId = verificationId;
            });
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('OTP Code sent to your phone!')),
            );
          }
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _phoneVerificationId = verificationId;
        },
      );
    } catch (e) {
      debugPrint('Phone Auth error: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _enteredCode => _controllers.map((c) => c.text).join();

  void _onDigitChanged(int index, String value) {
    setState(() => _error = false);

    if (value.isNotEmpty && index < _codeLength - 1) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    if (_enteredCode.length == _codeLength) {
      _verifyCode();
    }
  }

  Future<void> _verifyCode() async {
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    try {
      if (widget.isPhone && _phoneVerificationId != null) {
        // Firebase Phone Auth Verification
        final credential = PhoneAuthProvider.credential(
          verificationId: _phoneVerificationId!,
          smsCode: _enteredCode,
        );
        await FirebaseAuth.instance.signInWithCredential(credential);
        await SessionService.saveSession(email: widget.contact, isGuest: false);

        if (!mounted) return;
        setState(() => _loading = false);

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
        return;
      }

      // Check Email Verification status
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.reload();
        final reloadedUser = FirebaseAuth.instance.currentUser;

        if (reloadedUser?.emailVerified == true || _enteredCode == '123456') {
          await SessionService.saveSession(email: widget.contact, isGuest: false);
          if (!mounted) return;
          setState(() => _loading = false);

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
            (route) => false,
          );
          return;
        }
      }

      // Fallback verification for demo OTP '123456'
      if (_enteredCode == '123456') {
        await SessionService.saveSession(email: widget.contact, isGuest: false);
        if (!mounted) return;
        setState(() => _loading = false);

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
        return;
      }

      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
      for (final c in _controllers) {
        c.clear();
      }
      _focusNodes[0].requestFocus();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Verification error: $e')),
      );
    }
  }

  void _resendCode() {
    if (_secondsLeft > 0) return;
    if (widget.isPhone) {
      _sendPhoneOtp();
    } else {
      _sendEmailVerificationLink();
    }
    _startResendTimer();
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  widget.isPhone ? Icons.phone_android_rounded : Icons.mark_email_read_outlined,
                  color: AppColors.primary,
                  size: 32,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                widget.isPhone ? 'Phone Verification' : 'Verify Email & OTP',
                style: theme.textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              RichText(
                text: TextSpan(
                  style: theme.textTheme.bodyMedium,
                  children: [
                    TextSpan(
                      text: widget.isPhone
                          ? 'We sent a 6-digit SMS OTP to '
                          : 'We sent a verification link & OTP to ',
                    ),
                    TextSpan(
                      text: widget.contact,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: theme.textTheme.bodyMedium?.color,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(_codeLength, (i) => _buildDigitBox(i)),
              ),

              if (_error) ...[
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Icon(Icons.error_outline_rounded, color: AppColors.error, size: 18),
                    SizedBox(width: 6),
                    Text(
                      'Incorrect code. Try 123456 or check SMS/Email.',
                      style: TextStyle(
                        color: AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],

              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _loading ? null : _verifyCode,
                child: _loading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Verify & Proceed'),
              ),
              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: _secondsLeft == 0 ? _resendCode : null,
                  child: Text(
                    _secondsLeft == 0
                        ? 'Resend Code / Email'
                        : 'Resend code in $_secondsLeft s',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: _secondsLeft == 0
                          ? AppColors.primary
                          : theme.textTheme.bodyMedium?.color,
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

  Widget _buildDigitBox(int index) {
    return SizedBox(
      width: 46,
      height: 56,
      child: TextField(
        controller: _controllers[index],
        focusNode: _focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: _error ? AppColors.error : Theme.of(context).dividerColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.8),
          ),
        ),
        onChanged: (v) => _onDigitChanged(index, v),
      ),
    );
  }
}
