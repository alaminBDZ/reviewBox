import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/glass_container.dart';

class PrivacySettingsScreen extends StatefulWidget {
  const PrivacySettingsScreen({super.key});

  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _isPrivateProfile = false;
  bool _showEmailAndPhone = false;
  bool _allowFollowRequests = true;
  bool _showActivityStatus = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadPrivacySettings();
  }

  Future<void> _loadPrivacySettings() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.isAnonymous) {
      try {
        final doc = await FirebaseFirestore.instance.collection('users').doc(user.uid).get();
        if (!mounted) return;
        if (doc.exists && doc.data() != null) {
          final data = doc.data()!;
          setState(() {
            _isPrivateProfile = data['isPrivateProfile'] ?? false;
            _showEmailAndPhone = data['showEmailAndPhone'] ?? false;
            _allowFollowRequests = data['allowFollowRequests'] ?? true;
            _showActivityStatus = data['showActivityStatus'] ?? true;
          });
        }
      } catch (e) {
        debugPrint('Error loading privacy settings: $e');
      }
    }
  }

  Future<void> _savePrivacySettings() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'isPrivateProfile': _isPrivateProfile,
          'showEmailAndPhone': _showEmailAndPhone,
          'allowFollowRequests': _allowFollowRequests,
          'showActivityStatus': _showActivityStatus,
        }, SetOptions(merge: true));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Privacy settings updated successfully!')),
          );
          Navigator.pop(context);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Privacy preferences saved for demo mode!')),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error saving privacy settings: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('User Privacy Settings'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.privacy_tip_rounded, color: AppColors.primary, size: 28),
                SizedBox(width: 10),
                Text(
                  'Account Privacy & Security',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Control who can see your reviews, contact details, and follow your reviewer profile.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),

            GlassContainer(
              blur: 16,
              opacity: 0.18,
              borderRadius: BorderRadius.circular(20),
              child: Column(
                children: [
                  SwitchListTile(
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.lock_outline_rounded, color: AppColors.primary),
                    title: const Text('Private Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text(
                      'Only approved followers can see your reviews and saved spots.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _isPrivateProfile,
                    onChanged: (v) => setState(() => _isPrivateProfile = v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.contact_mail_outlined, color: AppColors.primary),
                    title: const Text('Show Contact Email / Phone', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text(
                      'Display your email and phone number publicly on your reviewer profile.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _showEmailAndPhone,
                    onChanged: (v) => setState(() => _showEmailAndPhone = v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.person_add_outlined, color: AppColors.primary),
                    title: const Text('Allow Follow Requests', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text(
                      'Let other students follow your reviewer profile.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _allowFollowRequests,
                    onChanged: (v) => setState(() => _allowFollowRequests = v),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    activeTrackColor: AppColors.primary,
                    secondary: const Icon(Icons.circle_notifications_outlined, color: AppColors.primary),
                    title: const Text('Show Activity Status', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                    subtitle: const Text(
                      'Allow campus members to see when you are active on ReviewBox.',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _showActivityStatus,
                    onChanged: (v) => setState(() => _showActivityStatus = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            CustomButton(
              label: 'Save Privacy Settings',
              loading: _isLoading,
              onPressed: _savePrivacySettings,
            ),
          ],
        ),
      ),
    );
  }
}
