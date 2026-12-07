import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserEmail = 'user_email';
  static const String _keyIsGuest = 'is_guest';
  static const String _keyCompletedOnboarding = 'completed_onboarding';
  static const String _keyPermissionsRequested = 'permissions_requested';
  static const String _keyCachedUserData = 'cached_user_data';
  static const String _keyIsAdmin = 'is_admin';
  static const String _keyAdminSecret = 'admin_secret';
  static const String _keyLanguage = 'app_language';

  static const String defaultAdminSecret = 'reviewbox_admin_secret_2026';

  /// Save login session and user details into persistent SharedPreferences cache
  static Future<void> saveSession({
    required String email,
    required bool isGuest,
    bool isAdmin = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setBool(_keyIsGuest, isGuest);

    // Auto grant admin if email is admin email or specified
    if (isAdmin || email.toLowerCase().contains('admin@reviewbox.com')) {
      await prefs.setBool(_keyIsAdmin, true);
      await prefs.setString(_keyAdminSecret, defaultAdminSecret);
    }
  }

  /// Check if user has an active cached login session
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsLoggedIn) ?? false;
  }

  /// Get cached user email
  static Future<String?> getCachedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserEmail);
  }

  /// Get current user name for ownership matching
  static Future<String> getCurrentUserName() async {
    final profile = await getCachedUserProfile();
    if (profile != null && profile['name'] != null && (profile['name'] as String).isNotEmpty) {
      return profile['name'] as String;
    }
    final email = await getCachedEmail();
    if (email != null && email.isNotEmpty) {
      final namePart = email.split('@').first;
      return namePart;
    }
    return 'You';
  }

  /// Check if active session is Guest mode
  static Future<bool> isGuestSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsGuest) ?? false;
  }

  /// Check if user has admin privileges
  static Future<bool> isAdmin() async {
    final prefs = await SharedPreferences.getInstance();
    final bool adminFlag = prefs.getBool(_keyIsAdmin) ?? false;
    final email = await getCachedEmail();
    if (email != null && email.toLowerCase() == 'admin@reviewbox.com') {
      return true;
    }
    return adminFlag;
  }

  /// Set admin mode
  static Future<void> setAdminMode(bool enabled, {String? secret}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsAdmin, enabled);
    if (enabled) {
      await prefs.setString(_keyAdminSecret, secret ?? defaultAdminSecret);
    } else {
      await prefs.remove(_keyAdminSecret);
    }
  }

  /// Get stored admin secret key for backend requests
  static Future<String?> getAdminSecret() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyAdminSecret) ?? defaultAdminSecret;
  }

  /// Persist the user's language selection
  static Future<void> saveLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLanguage, languageCode);
  }

  /// Read the saved language selection (null if the user never chose one)
  static Future<String?> getSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLanguage);
  }

  /// Mark onboarding as completed
  static Future<void> setOnboardingCompleted() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCompletedOnboarding, true);
  }

  /// Check if onboarding was completed
  static Future<bool> hasCompletedOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyCompletedOnboarding) ?? false;
  }

  /// Mark first-time permissions requested
  static Future<void> setPermissionsRequested() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyPermissionsRequested, true);
  }

  /// Check if first-time permissions were requested
  static Future<bool> havePermissionsBeenRequested() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyPermissionsRequested) ?? false;
  }

  /// Cache user profile data map with automatic JSON sanitization
  static Future<void> cacheUserProfile(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final cleanMap = _sanitizeForJson(data);
    await prefs.setString(_keyCachedUserData, jsonEncode(cleanMap));
  }

  static Map<String, dynamic> _sanitizeForJson(Map<String, dynamic> input) {
    final Map<String, dynamic> clean = {};
    input.forEach((key, value) {
      if (value is DateTime) {
        clean[key] = value.toIso8601String();
      } else if (value != null && value.runtimeType.toString().contains('Timestamp')) {
        clean[key] = value.toString();
      } else if (value != null && value.runtimeType.toString().contains('FieldValue')) {
        clean[key] = DateTime.now().toIso8601String();
      } else if (value is Map<String, dynamic>) {
        clean[key] = _sanitizeForJson(value);
      } else if (value is String || value is num || value is bool || value == null) {
        clean[key] = value;
      } else {
        clean[key] = value.toString();
      }
    });
    return clean;
  }

  /// Retrieve cached user profile map
  static Future<Map<String, dynamic>?> getCachedUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_keyCachedUserData);
    if (jsonStr == null) return null;
    try {
      return jsonDecode(jsonStr) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Clear session on logout
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyIsLoggedIn);
    await prefs.remove(_keyUserEmail);
    await prefs.remove(_keyIsGuest);
    await prefs.remove(_keyCachedUserData);
    await prefs.remove(_keyIsAdmin);
    await prefs.remove(_keyAdminSecret);
  }
}
