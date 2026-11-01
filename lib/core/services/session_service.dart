import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static const String _keyIsLoggedIn = 'is_logged_in';
  static const String _keyUserEmail = 'user_email';
  static const String _keyIsGuest = 'is_guest';
  static const String _keyCompletedOnboarding = 'completed_onboarding';
  static const String _keyPermissionsRequested = 'permissions_requested';
  static const String _keyCachedUserData = 'cached_user_data';

  /// Save login session and user details into persistent SharedPreferences cache
  static Future<void> saveSession({
    required String email,
    required bool isGuest,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyIsLoggedIn, true);
    await prefs.setString(_keyUserEmail, email);
    await prefs.setBool(_keyIsGuest, isGuest);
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

  /// Check if active session is Guest mode
  static Future<bool> isGuestSession() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyIsGuest) ?? false;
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

  /// Cache user profile data map
  static Future<void> cacheUserProfile(Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCachedUserData, jsonEncode(data));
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
  }
}
