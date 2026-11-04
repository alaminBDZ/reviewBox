import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/custom_text_field.dart';

enum _UsernameStatus { idle, checking, available, taken }

class EditProfileScreen extends StatefulWidget {
  final Map<String, dynamic> userData;
  const EditProfileScreen({super.key, required this.userData});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _usernameCtrl;
  late TextEditingController _bioCtrl;
  late TextEditingController _dobCtrl;
  late TextEditingController _phoneCtrl;
  _UsernameStatus _usernameStatus = _UsernameStatus.available;
  Timer? _debounce;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.userData['name'] ?? '');
    _usernameCtrl = TextEditingController(text: widget.userData['username'] ?? '');
    _bioCtrl = TextEditingController(text: widget.userData['bio'] ?? '');
    _dobCtrl = TextEditingController(text: widget.userData['dob'] ?? '');
    _phoneCtrl = TextEditingController(text: widget.userData['phone'] ?? '');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _nameCtrl.dispose();
    _usernameCtrl.dispose();
    _bioCtrl.dispose();
    _dobCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _onUsernameChanged(String value) {
    _debounce?.cancel();
    final cleaned = value.trim().toLowerCase();
    final initialUsername = (widget.userData['username'] ?? '').toString().toLowerCase();

    if (cleaned == initialUsername) {
      setState(() => _usernameStatus = _UsernameStatus.available);
      return;
    }

    if (cleaned.length < 3) {
      setState(() => _usernameStatus = _UsernameStatus.idle);
      return;
    }

    setState(() => _usernameStatus = _UsernameStatus.checking);

    _debounce = Timer(const Duration(milliseconds: 400), () async {
      try {
        final query = await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: cleaned)
            .get();

        if (!mounted) return;
        setState(() {
          _usernameStatus = query.docs.isNotEmpty ? _UsernameStatus.taken : _UsernameStatus.available;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() => _usernameStatus = _UsernameStatus.available);
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _dobCtrl.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    if (_usernameStatus == _UsernameStatus.taken) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please choose a unique available username.')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Update Auth Display Name
        await user.updateDisplayName(_nameCtrl.text.trim());

        // Update or Set Firestore Document
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'name': _nameCtrl.text.trim(),
          'username': _usernameCtrl.text.trim().toLowerCase(),
          'bio': _bioCtrl.text.trim(),
          'dob': _dobCtrl.text.trim(),
          'phone': _phoneCtrl.text.trim(),
        }, SetOptions(merge: true));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully!')),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated for demo mode!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating profile: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String nameInitial =
        _nameCtrl.text.trim().isNotEmpty ? _nameCtrl.text.trim()[0].toUpperCase() : 'U';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: theme.textTheme.bodyLarge?.color,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        shape: BoxShape.circle,
                      ),
                      child: CircleAvatar(
                        radius: 46,
                        backgroundColor: Colors.white,
                        child: Text(
                          nameInitial,
                          style: const TextStyle(
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              Text('Full Name', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _nameCtrl,
                hint: 'e.g. Md. Alamin Molla',
                icon: Icons.person_outline_rounded,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 18),

              Text('Username', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _usernameCtrl,
                hint: 'e.g. alamin_24',
                icon: Icons.alternate_email_rounded,
                onChanged: _onUsernameChanged,
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Username is required' : null,
              ),
              _buildUsernameHint(),
              const SizedBox(height: 18),

              Text('Bio / Department', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _bioCtrl,
                hint: 'e.g. CSE 24, University of Chittagong',
                icon: Icons.info_outline_rounded,
              ),
              const SizedBox(height: 18),

              Text('Date of Birth', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _dobCtrl,
                hint: 'YYYY-MM-DD',
                icon: Icons.cake_outlined,
                readOnly: true,
                onTap: () => _selectDate(context),
              ),
              const SizedBox(height: 18),

              Text('Phone Number', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              CustomTextField(
                controller: _phoneCtrl,
                hint: '+880 1700 000000',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 32),

              CustomButton(
                label: 'Save Changes',
                loading: _isLoading,
                onPressed: _saveProfile,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUsernameHint() {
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
