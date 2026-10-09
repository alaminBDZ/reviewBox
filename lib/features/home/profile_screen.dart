import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_translations.dart';
import '../../main.dart';
import 'settings_screen.dart';

class _MenuItem {
  final IconData icon;
  final String labelKey;
  const _MenuItem(this.icon, this.labelKey);
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const _menu = [
    _MenuItem(Icons.rate_review_outlined, 'my_reviews'),
    _MenuItem(Icons.bookmark_outline_rounded, 'saved_places'),
    _MenuItem(Icons.settings_outlined, 'settings'),
    _MenuItem(Icons.help_outline_rounded, 'help_support'),
    _MenuItem(Icons.info_outline_rounded, 'about_app'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = FirebaseAuth.instance.currentUser;

    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          body: SafeArea(
            child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>?>(
              stream: user != null && !user.isAnonymous
                  ? FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots()
                  : null,
              builder: (context, snapshot) {
                final firestoreData = snapshot.data?.data();

                // Dynamic name resolution
                final String name = firestoreData?['name'] ??
                    user?.displayName ??
                    (user?.isAnonymous == true ? 'Instant Demo User' : 'Alamin');

                // Dynamic email / username / bio resolution
                final String username = firestoreData?['username'] != null
                    ? '@${firestoreData!['username']}'
                    : (user?.email ?? 'CSE 24, University of Chittagong');

                final String reviewsCount =
                    firestoreData?['reviewsCount']?.toString() ?? '12';
                final String helpfulVotes =
                    firestoreData?['helpfulVotes']?.toString() ?? '48';
                final String savedCount =
                    firestoreData?['savedCount']?.toString() ?? '3';

                final String initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

                return ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 42,
                              backgroundColor: Colors.white,
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // GAMIFICATION: Rank Badge
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, Color(0xFF6A1B9A)],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.3),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.emoji_events_rounded, color: Colors.white, size: 18),
                                SizedBox(width: 8),
                                Text(
                                  "Local Legend",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            name,
                            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            username,
                            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Row(
                        children: [
                          _StatItem(value: reviewsCount, labelKey: 'reviews'),
                          const _StatDivider(),
                          _StatItem(value: helpfulVotes, labelKey: 'helpful_votes'),
                          const _StatDivider(),
                          _StatItem(value: savedCount, labelKey: 'saved'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    Container(
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Column(
                        children: List.generate(_menu.length, (i) {
                          final item = _menu[i];
                          return Column(
                            children: [
                              ListTile(
                                leading: Icon(item.icon, color: AppColors.primary),
                                title: Text(
                                  AppTranslations.translate(item.labelKey, currentLang),
                                  style: theme.textTheme.titleMedium,
                                ),
                                trailing: const Icon(Icons.chevron_right_rounded),
                                onTap: () {
                                  if (item.labelKey == 'settings') {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (context) => const SettingsScreen()),
                                    );
                                  }
                                },
                              ),
                              if (i != _menu.length - 1)
                                Divider(height: 1, color: theme.dividerColor, indent: 56),
                            ],
                          );
                        }),
                      ),
                    ),
                    const SizedBox(height: 20),

                    OutlinedButton.icon(
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (context.mounted) {
                          Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                        }
                      },
                      icon: const Icon(Icons.logout_rounded, color: AppColors.error),
                      label: Text(
                        AppTranslations.translate('logout', currentLang),
                        style: const TextStyle(color: AppColors.error),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: AppColors.error),
                        minimumSize: const Size.fromHeight(52),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String value, labelKey;
  const _StatItem({required this.value, required this.labelKey});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: ValueListenableBuilder<String>(
        valueListenable: languageNotifier,
        builder: (context, currentLang, _) {
          return Column(
            children: [
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 2),
              Text(
                AppTranslations.translate(labelKey, currentLang),
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11),
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();
  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 40, color: Theme.of(context).dividerColor);
  }
}
