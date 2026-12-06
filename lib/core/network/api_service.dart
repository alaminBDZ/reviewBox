import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Response model for API reviews
class ApiReview {
  final String id;
  final String name;
  final String vendorName;
  final String area;
  final String category;
  final String caption;
  final String body;
  final String userName;
  final double rating;
  final int stars;

  ApiReview({
    required this.id,
    required this.name,
    required this.vendorName,
    required this.area,
    required this.category,
    required this.caption,
    required this.body,
    required this.userName,
    required this.rating,
    required this.stars,
  });

  factory ApiReview.fromJson(Map<String, dynamic> json) {
    return ApiReview(
      id: json['id']?.toString() ?? '0',
      name: json['vendorName'] ?? json['targetItemName'] ?? 'General Place',
      vendorName: json['vendorName'] ?? json['targetItemName'] ?? 'General Place',
      area: json['area'] ?? '',
      category: json['category'] ?? 'Mess',
      caption: json['body'] != null && (json['body'] as String).length > 40
          ? '${(json['body'] as String).substring(0, 40)}...'
          : (json['body'] ?? ''),
      body: json['body'] ?? '',
      userName: json['userName'] ?? 'Anonymous',
      rating: (json['stars'] as num? ?? 0).toDouble(),
      stars: (json['stars'] as num? ?? 0).toInt(),
    );
  }
}

class ApiResult {
  final List<ApiReview> items;
  final bool hasNext;

  ApiResult({required this.items, required this.hasNext});
}

/// Live REST API Service for ReviewBox connecting to Render.com backend.
class ApiService {
  static const String _baseUrl = 'https://reviewbox.onrender.com/api/reviews';

  static Future<ApiResult> fetchReviews({
    required int page,
    required int limit,
    required String category,
  }) async {
    try {
      final Uri uri = Uri.parse('$_baseUrl?page=$page&limit=$limit&category=$category');
      final response = await http.get(uri).timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List itemsJson = data['data'] ?? [];
        final bool hasNext = data['pagination']?['hasNext'] ?? false;

        final items = itemsJson.map((j) => ApiReview.fromJson(j)).toList();
        return ApiResult(items: items, hasNext: hasNext);
      }
    } catch (e) {
      debugPrint('ApiService Fetch Error: $e');
    }

    // Fallback if offline
    return ApiResult(items: [], hasNext: false);
  }
}
