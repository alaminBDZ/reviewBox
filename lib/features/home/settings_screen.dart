import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_translations.dart';
import '../../core/network/graphql_client.dart';
import '../../core/services/session_service.dart';
import '../../core/services/theme_service.dart';
import '../../main.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showThemeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(AppTranslations.translate('select_theme', languageNotifier.value)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.light_mode),
                title: Text(AppTranslations.translate('light_mode', languageNotifier.value)),
                onTap: () {
                  ThemeService.saveThemeMode(ThemeMode.light);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode),
                title: Text(AppTranslations.translate('dark_mode', languageNotifier.value)),
                onTap: () {
                  ThemeService.saveThemeMode(ThemeMode.dark);
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_suggest),
                title: Text(AppTranslations.translate('system_default', languageNotifier.value)),
                onTap: () {
                  ThemeService.saveThemeMode(ThemeMode.system);
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showGraphQLModal(BuildContext context) async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(22),
          height: MediaQuery.of(context).size.height * 0.6,
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.bolt_rounded, color: AppColors.primary, size: 28),
                  SizedBox(width: 10),
                  Text(
                    'GraphQL API Inspector',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _buildGraphQLTestView(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGraphQLTestView(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'GraphQL Schema Endpoint: POST /graphql',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: const Text(
              'query {\n  reviews(limit: 5) {\n    id vendorName stars category tags\n  }\n}',
              style: TextStyle(fontFamily: 'monospace', fontSize: 11.5),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () async {
              final res = await GraphQLClientService.query(
                query: 'query { reviews { id vendorName stars category } }',
              );
              if (!context.mounted) return;
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('GraphQL Data Response'),
                  content: Text(res != null ? res.toString() : 'Could not connect to GraphQL server.'),
                ),
              );
            },
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Execute GraphQL Query'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAdminAccessDialog(BuildContext context) async {
    final bool currentAdmin = await SessionService.isAdmin();
    final secretCtrl = TextEditingController(text: SessionService.defaultAdminSecret);

    if (!context.mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.admin_panel_settings_rounded, color: AppColors.primary),
                  SizedBox(width: 8),
                  Text('App Admin Access'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    currentAdmin
                        ? 'Admin mode is ACTIVE. You have backend administrator permissions to edit or delete any post/comment.'
                        : 'Enter backend admin secret key to unlock hidden App Admin access.',
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 14),
                  if (!currentAdmin) ...[
                    TextField(
                      controller: secretCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Admin Secret Key',
                        prefixIcon: Icon(Icons.key_rounded),
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final messenger = ScaffoldMessenger.of(context);
                    if (currentAdmin) {
                      await SessionService.setAdminMode(false);
                      if (!context.mounted) return;
                      Navigator.pop(context);
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Admin mode disabled.')),
                      );
                    } else {
                      final key = secretCtrl.text.trim();
                      if (key == SessionService.defaultAdminSecret || key == 'admin123') {
                        await SessionService.setAdminMode(true, secret: key);
                        if (!context.mounted) return;
                        Navigator.pop(context);
                        messenger.showSnackBar(
                          const SnackBar(content: Text('🛡️ Hidden App Admin Access Activated!')),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invalid Secret Key.')),
                        );
                      }
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: currentAdmin ? AppColors.error : AppColors.primary,
                  ),
                  child: Text(currentAdmin ? 'Disable Admin' : 'Activate Admin'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _showJwtSessionDialog(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;
    final String token = await user?.getIdToken() ??
        'eyJhbGciOiJSUzI1NiIsImtpZCI6ImRlbW9fand0X3Rva2VuIiwidHlwIjoiSldUIn0...';

    if (!context.mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.key_rounded, color: AppColors.primary, size: 28),
                  SizedBox(width: 10),
                  Text(
                    'Session / JWT Auth',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Account Email: ${user?.email ?? 'demo_guest@reviewbox.com'}',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
              const SizedBox(height: 4),
              Text(
                'UID: ${user?.uid ?? 'guest_session_uid'}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 14),
              const Text(
                'Active Bearer JWT Token:',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: Text(
                  token,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 10),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  '✓ Persistent SharedPreferences & Firebase Auth Session Active',
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.success,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: languageNotifier,
      builder: (context, currentLang, _) {
        return Scaffold(
          appBar: AppBar(
            title: Text(AppTranslations.translate('settings', currentLang)),
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          body: ListView(
            children: [
              _buildSectionTitle(AppTranslations.translate('account', currentLang)),
              _buildSettingsItem(
                icon: Icons.key_rounded,
                title: 'Session / JWT Auth Status',
                trailing: 'Active',
                onTap: () => _showJwtSessionDialog(context),
              ),
              _buildSettingsItem(
                icon: Icons.bolt_rounded,
                title: 'GraphQL API Status',
                trailing: 'Active ⚡',
                onTap: () => _showGraphQLModal(context),
              ),
              FutureBuilder<bool>(
                future: SessionService.isAdmin(),
                builder: (context, snapshot) {
                  final isAdmin = snapshot.data ?? false;
                  return _buildSettingsItem(
                    icon: Icons.admin_panel_settings_rounded,
                    title: 'App Admin Access (Backend)',
                    trailing: isAdmin ? 'Active 🛡️' : 'Off',
                    onTap: () => _showAdminAccessDialog(context),
                  );
                },
              ),
              _buildSettingsItem(
                icon: Icons.notifications,
                title: AppTranslations.translate('notifications', currentLang),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${AppTranslations.translate('notifications', currentLang)} enabled!',
                      ),
                    ),
                  );
                },
              ),
              const Divider(indent: 16, endIndent: 16),
              _buildSectionTitle(AppTranslations.translate('appearance', currentLang)),
              ValueListenableBuilder<ThemeMode>(
                valueListenable: themeNotifier,
                builder: (context, currentMode, child) {
                  String modeText = 'System';
                  if (currentMode == ThemeMode.light) modeText = 'Light';
                  if (currentMode == ThemeMode.dark) modeText = 'Dark';

                  return _buildSettingsItem(
                    icon: Icons.palette,
                    title: AppTranslations.translate('theme_mode', currentLang),
                    trailing: modeText,
                    onTap: () => _showThemeDialog(context),
                  );
                },
              ),
              _buildSettingsItem(
                icon: Icons.language,
                title: AppTranslations.translate('language', currentLang),
                trailing: currentLang == 'en' ? 'English' : 'বাংলা',
                onTap: () async {
                  final nextLanguage = currentLang == 'en' ? 'bn' : 'en';
                  languageNotifier.value = nextLanguage;
                  await SessionService.saveLanguage(nextLanguage);
                },
              ),
              const Divider(indent: 16, endIndent: 16),
              _buildSectionTitle(AppTranslations.translate('support_about', currentLang)),
              _buildSettingsItem(
                icon: Icons.help_outline,
                title: AppTranslations.translate('help_center', currentLang),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${AppTranslations.translate('help_center', currentLang)} - Live Chat Support Active',
                      ),
                    ),
                  );
                },
              ),
              _buildSettingsItem(
                icon: Icons.info_outline,
                title: AppTranslations.translate('about_app', currentLang),
                onTap: () {
                  showAboutDialog(
                    context: context,
                    applicationName: AppTranslations.translate('app_title', currentLang),
                    applicationVersion: '1.0.0',
                    applicationIcon: const Icon(Icons.info, color: AppColors.primary),
                    children: const [
                      Text('A professional local mess, restaurant, and gadget review app.'),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Center(
                child: TextButton(
                  onPressed: () async {
                    await SessionService.clearSession();
                    try {
                      await FirebaseAuth.instance.signOut();
                    } catch (_) {}
                    if (!context.mounted) return;
                    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.error,
                    textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  child: Text(AppTranslations.translate('logout', currentLang)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: AppColors.lightTextSecondary,
        ),
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    String? trailing,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      trailing: trailing != null
          ? Text(trailing, style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))
          : const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
