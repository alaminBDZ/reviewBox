import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SavedItem {
  final String name;
  final String area;
  final String category;
  final double rating;
  final int reviewCount;

  SavedItem({
    required this.name,
    required this.area,
    required this.category,
    required this.rating,
    required this.reviewCount,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'area': area,
        'category': category,
        'rating': rating,
        'reviewCount': reviewCount,
      };

  factory SavedItem.fromJson(Map<String, dynamic> json) => SavedItem(
        name: json['name'] ?? 'General Spot',
        area: json['area'] ?? 'Campus Area',
        category: json['category'] ?? 'Mess',
        rating: (json['rating'] as num? ?? 4.0).toDouble(),
        reviewCount: (json['reviewCount'] as num? ?? 10).toInt(),
      );
}

class SavedPlacesService {
  static const String _keySavedPlaces = 'saved_places_list_v1';
  static const String _keySavedInitialized = 'saved_places_initialized_v1';

  static final List<SavedItem> _initialDefaultPlaces = [
    SavedItem(
      name: 'Shams Mess',
      area: 'Zakir Hossain Road',
      category: 'Messes',
      rating: 4.8,
      reviewCount: 120,
    ),
    SavedItem(
      name: 'CU Food Court',
      area: 'University Area',
      category: 'Food',
      rating: 4.1,
      reviewCount: 98,
    ),
    SavedItem(
      name: 'Laptop Studio CU',
      area: 'Reazuddin Bazar',
      category: 'Gadgets',
      rating: 4.5,
      reviewCount: 85,
    ),
  ];

  /// Get all saved places permanently stored in SharedPreferences
  static Future<List<SavedItem>> getSavedPlaces() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final bool initialized = prefs.getBool(_keySavedInitialized) ?? false;

      if (!initialized) {
        // Initialize defaults for first time launch
        await saveAllPlaces(_initialDefaultPlaces);
        await prefs.setBool(_keySavedInitialized, true);
        return List.from(_initialDefaultPlaces);
      }

      final jsonStr = prefs.getString(_keySavedPlaces);
      if (jsonStr == null || jsonStr.isEmpty) return [];

      final List decoded = jsonDecode(jsonStr);
      return decoded.map((j) => SavedItem.fromJson(j as Map<String, dynamic>)).toList();
    } catch (e) {
      debugPrint('SavedPlacesService getSavedPlaces error: $e');
      return [];
    }
  }

  /// Check if a place is saved permanently
  static Future<bool> isSaved(String name) async {
    final list = await getSavedPlaces();
    return list.any((item) => item.name.trim().toLowerCase() == name.trim().toLowerCase());
  }

  /// Permanently save a new place
  static Future<bool> addSavedPlace(SavedItem item) async {
    final list = await getSavedPlaces();
    if (!list.any((i) => i.name.trim().toLowerCase() == item.name.trim().toLowerCase())) {
      list.insert(0, item);
      return await saveAllPlaces(list);
    }
    return true;
  }

  /// Permanently remove a place by name from SharedPreferences
  static Future<bool> removeSavedPlace(String name) async {
    final list = await getSavedPlaces();
    final initialLength = list.length;
    list.removeWhere((i) => i.name.trim().toLowerCase() == name.trim().toLowerCase());
    final bool removed = list.length < initialLength;
    if (removed) {
      await saveAllPlaces(list);
    }
    return removed;
  }

  /// Toggle saved state permanently
  static Future<bool> toggleSaved(SavedItem item) async {
    final currentlySaved = await isSaved(item.name);
    if (currentlySaved) {
      await removeSavedPlace(item.name);
      return false;
    } else {
      await addSavedPlace(item);
      return true;
    }
  }

  /// Persist entire list to SharedPreferences
  static Future<bool> saveAllPlaces(List<SavedItem> list) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonStr = jsonEncode(list.map((i) => i.toJson()).toList());
      return await prefs.setString(_keySavedPlaces, jsonStr);
    } catch (e) {
      debugPrint('SavedPlacesService saveAllPlaces error: $e');
      return false;
    }
  }
}
