import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_translations.dart';
import '../../main.dart'; // Import the themeNotifier and languageNotifier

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
                  themeNotifier.value = ThemeMode.light;
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.dark_mode),
                title: Text(AppTranslations.translate('dark_mode', languageNotifier.value)),
                onTap: () {
                  themeNotifier.value = ThemeMode.dark;
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: const Icon(Icons.settings_suggest),
                title: Text(AppTranslations.translate('system_default', languageNotifier.value)),
                onTap: () {
                  themeNotifier.value = ThemeMode.system;
                  Navigator.pop(context);
                },
              ),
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
                icon: Icons.person,
                title: AppTranslations.translate('edit_profile', currentLang),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppTranslations.translate('edit_profile', currentLang) + ' coming soon!')),
                  );
                },
              ),
              _buildSettingsItem(
                icon: Icons.notifications,
                title: AppTranslations.translate('notifications', currentLang),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppTranslations.translate('notifications', currentLang) + ' coming soon!')),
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
                onTap: () {
                  languageNotifier.value = currentLang == 'en' ? 'bn' : 'en';
                },
              ),
              const Divider(indent: 16, endIndent: 16),
              _buildSectionTitle(AppTranslations.translate('support_about', currentLang)),
              _buildSettingsItem(
                icon: Icons.help_outline,
                title: AppTranslations.translate('help_center', currentLang),
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(AppTranslations.translate('help_center', currentLang) + ' coming soon!')),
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
                  onPressed: () {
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
        style: TextStyle(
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
        ? Text(trailing, style: const TextStyle(color: Colors.grey)) 
        : const Icon(Icons.chevron_right, size: 20),
      onTap: onTap,
    );
  }
}
