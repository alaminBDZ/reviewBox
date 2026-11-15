import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../main.dart';

/// Permanent Theme Management & Core Server Sync Service.
/// Defaults to [ThemeMode.system], persists settings locally in SharedPreferences,
/// and permanently syncs changes to the core backend server & Firestore database.
class ThemeService {
  static const String _keyThemeMode = 'saved_theme_mode';
  static const String _serverUrl = 'http://localhost:5000/api/reviews/user/preferences';

  /// Initialize theme on app startup. Defaults to ThemeMode.system.
  static Future<void> initTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedStr = prefs.getString(_keyThemeMode);

      if (savedStr != null) {
        themeNotifier.value = _parseThemeMode(savedStr);
      } else {
        // Default is ThemeMode.system
        themeNotifier.value = ThemeMode.system;
      }

      // Try syncing latest saved theme preference from core server asynchronously
      _syncFromCoreServer();
    } catch (e) {
      debugPrint('ThemeService init error: $e');
      themeNotifier.value = ThemeMode.system;
    }
  }

  /// Save and permanently persist selected ThemeMode to local storage, core server, and Firestore.
  static Future<void> saveThemeMode(ThemeMode mode) async {
    themeNotifier.value = mode;

    final String modeStr = mode.name; // 'system', 'light', 'dark'

    // 1. Save locally to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyThemeMode, modeStr);

    // 2. Sync to Core Server via HTTP PUT
    _syncToCoreServer(modeStr);

    // 3. Sync to Firebase Firestore if logged in
    _syncToFirestore(modeStr);
  }

  static Future<void> _syncToCoreServer(String modeStr) async {
    try {
      final response = await http
          .put(
            Uri.parse(_serverUrl),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'theme': modeStr}),
          )
          .timeout(const Duration(seconds: 3));

      if (response.statusCode == 200) {
        debugPrint('✓ Theme permanently saved on core backend server: $modeStr');
      }
    } catch (e) {
      debugPrint('Core server theme sync skipped (offline or server starting): $e');
    }
  }

  static Future<void> _syncFromCoreServer() async {
    try {
      final response = await http
          .get(Uri.parse(_serverUrl))
          .timeout(const Duration(seconds: 2));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['theme'] != null) {
          final serverMode = _parseThemeMode(data['theme'] as String);
          themeNotifier.value = serverMode;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_keyThemeMode, data['theme'] as String);
        }
      }
    } catch (_) {}
  }

  static Future<void> _syncToFirestore(String modeStr) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.isAnonymous) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .set({'themeMode': modeStr}, SetOptions(merge: true));
      }
    } catch (_) {}
  }

  static ThemeMode _parseThemeMode(String val) {
    switch (val.toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }
}
