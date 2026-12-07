import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_translations.dart';
import '../../core/services/session_service.dart';
import '../../main.dart';
import '../../shared/widgets/background.dart';
import '../../shared/widgets/glass_container.dart';
import '../profile/about_reviewbox_screen.dart';
import '../profile/privacy_settings_screen.dart';
import 'edit_profile_screen.dart';
import 'reviews_list_screen.dart';
import 'saved_places_screen.dart';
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
    _MenuItem(Icons.privacy_tip_outlined, 'privacy_settings'),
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
          body: PremiumBackground(
            child: SafeArea(
              child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>?>(
                stream: user != null && !user.isAnonymous
                    ? FirebaseFirestore.instance.collection('users').doc(user.uid).snapshots()
                    : null,
                builder: (context, snapshot) {
                  final firestoreData = snapshot.data?.data();

                  // Guest / Demo Detection
                  final bool isGuest = user == null ||
                      user.isAnonymous ||
                      user.email == 'demo@reviewbox.com';

                  // Dynamic name resolution
                  final String name = isGuest
                      ? 'Md. Alamin Molla'
                      : (firestoreData?['name'] ?? user.displayName ?? 'Md. Alamin Molla');

                  // Dynamic email / username / bio resolution
                  final String rawUsername = isGuest
                      ? 'alamin_24'
                      : (firestoreData?['username'] ??
                          (user.email != null ? user.email!.split('@').first : 'alamin_24'));
                  final String usernameDisplay = '@$rawUsername';

                  final String bio = isGuest
                      ? 'CSE \'24, University of Chittagong 🎓 | Tech Enthusiast & Campus Reviewer 🍲'
                      : (firestoreData?['bio'] ?? user.email ?? 'CSE \'24, University of Chittagong 🎓');

                  final String reviewsCount = isGuest
                      ? '24'
                      : (firestoreData?['reviewsCount']?.toString() ?? '24');
                  final String helpfulVotes = isGuest
                      ? '148'
                      : (firestoreData?['helpfulVotes']?.toString() ?? '148');
                  final String savedCount = isGuest
                      ? '12'
                      : (firestoreData?['savedCount']?.toString() ?? '12');

                  final String initial = isGuest ? 'A' : (name.isNotEmpty ? name[0].toUpperCase() : 'A');
                  final String badgeText = isGuest ? "Top Campus Reviewer" : "Local Legend";

                  final Map<String, dynamic> currentUserData = firestoreData ?? {
                    'name': name,
                    'username': rawUsername,
                    'bio': bio,
                    'dob': firestoreData?['dob'] ?? '',
                    'phone': firestoreData?['phone'] ?? '',
                  };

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
                            const SizedBox(height: 14),
                            // GAMIFICATION: Rank Badge
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isGuest
                                      ? [AppColors.secondary, const Color(0xFF4B5563)]
                                      : [AppColors.primary, const Color(0xFF6A1B9A)],
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isGuest ? Icons.person_outline_rounded : Icons.emoji_events_rounded,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    badgeText,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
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
                            const SizedBox(height: 2),
                            Text(
                              usernameDisplay,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              bio,
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                            ),
                            const SizedBox(height: 12),

                            // SINGLE EDIT PROFILE BUTTON
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => EditProfileScreen(userData: currentUserData),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text(
                                'Edit Profile',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 22),

                      GlassContainer(
                        blur: 16,
                        opacity: 0.22,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        borderRadius: BorderRadius.circular(18),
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
                      const SizedBox(height: 22),

                      GlassContainer(
                        blur: 16,
                        opacity: 0.22,
                        borderRadius: BorderRadius.circular(18),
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
                                    if (item.labelKey == 'my_reviews') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const ReviewsListScreen(),
                                        ),
                                      );
                                    } else if (item.labelKey == 'saved_places') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const SavedPlacesScreen(),
                                        ),
                                      );
                                    } else if (item.labelKey == 'privacy_settings') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const PrivacySettingsScreen(),
                                        ),
                                      );
                                    } else if (item.labelKey == 'settings') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) => const SettingsScreen(),
                                        ),
                                      );
                                    } else if (item.labelKey == 'about_app') {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const AboutReviewBoxScreen(),
                                        ),
                                      );
                                    } else if (item.labelKey == 'help_support') {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Help & Support Live Chat Active')),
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
                          await SessionService.clearSession();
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
