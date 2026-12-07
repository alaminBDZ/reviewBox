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
  final int up;
  final int down;
  final List<String> tags;
  final bool isRequest;
  final List<dynamic> commentsList;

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
    this.up = 0,
    this.down = 0,
    this.tags = const [],
    this.isRequest = false,
    this.commentsList = const [],
  });

  factory ApiReview.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    List<String> parsedTags = [];
    if (rawTags is List) {
      parsedTags = rawTags.map((t) => t.toString()).toList();
    }

    final rawComments = json['commentsList'];
    List<dynamic> parsedComments = [];
    if (rawComments is List) {
      parsedComments = rawComments;
    }

    final String fullBody = json['body'] ?? '';

    return ApiReview(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '0',
      name: json['vendorName'] ?? json['targetItemName'] ?? 'General Place',
      vendorName: json['vendorName'] ?? json['targetItemName'] ?? 'General Place',
      area: json['area'] ?? '',
      category: json['category'] ?? 'Mess',
      caption: fullBody,
      body: fullBody,
      userName: json['userName'] ?? 'Anonymous',
      rating: (json['stars'] as num? ?? 0).toDouble(),
      stars: (json['stars'] as num? ?? 0).toInt(),
      up: (json['up'] as num? ?? 0).toInt(),
      down: (json['down'] as num? ?? 0).toInt(),
      tags: parsedTags,
      isRequest: BooleanUtils.toBool(json['isRequest']),
      commentsList: parsedComments,
    );
  }
}

class BooleanUtils {
  static bool toBool(dynamic val) {
    if (val == null) return false;
    if (val is bool) return val;
    if (val is String) return val.toLowerCase() == 'true';
    if (val is num) return val != 0;
    return false;
  }
}

class ApiResult {
  final List<ApiReview> items;
  final bool hasNext;

  ApiResult({required this.items, required this.hasNext});
}

/// Live REST API Service for ReviewBox connecting to Render.com backend & MongoDB Atlas.
class ApiService {
  static const String _baseUrl = 'https://reviewbox.onrender.com/api/reviews';

  /// Fetch posts/reviews live from Render backend
  static Future<ApiResult> fetchReviews({
    required int page,
    required int limit,
    required String category,
  }) async {
    try {
      final Uri uri = Uri.parse('$_baseUrl?page=$page&limit=$limit&category=$category');
      final response = await http.get(uri).timeout(const Duration(seconds: 8));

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

    return ApiResult(items: [], hasNext: false);
  }

  /// Create a new post/review and persist permanently on MongoDB Atlas via Render backend
  static Future<ApiReview?> createReview({
    required String vendorName,
    required String category,
    required String area,
    required double stars,
    required String body,
    required String userName,
    List<String> tags = const [],
    bool isRequest = false,
  }) async {
    try {
      final Uri uri = Uri.parse(_baseUrl);
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'vendorName': vendorName,
              'category': category,
              'area': area,
              'stars': stars,
              'body': body,
              'userName': userName,
              'tags': tags,
              'isRequest': isRequest,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('ApiService: Post saved permanently to MongoDB Atlas server!');
        return ApiReview.fromJson(data);
      }
    } catch (e) {
      debugPrint('ApiService Create Error: $e');
    }
    return null;
  }

  /// Update / Edit an existing post/review permanently on MongoDB Atlas
  static Future<ApiReview?> updateReview({
    required String reviewId,
    required String body,
    required double stars,
    required String userName,
    String? category,
    String? vendorName,
    List<String>? tags,
  }) async {
    try {
      final Uri uri = Uri.parse('$_baseUrl/$reviewId');
      final response = await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'x-user-name': userName,
            },
            body: jsonEncode({
              'body': body,
              'stars': stars,
              'userName': userName,
              if (category != null) 'category': category,
              if (vendorName != null) 'vendorName': vendorName,
              if (tags != null) 'tags': tags,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('ApiService: Post updated permanently on MongoDB Atlas server!');
        return ApiReview.fromJson(data);
      }
    } catch (e) {
      debugPrint('ApiService Update Error: $e');
    }
    return null;
  }

  /// Delete post from backend permanently
  static Future<bool> deleteReview(String id, {String userName = 'You'}) async {
    try {
      final Uri uri = Uri.parse('$_baseUrl/$id');
      final response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-user-name': userName,
        },
      ).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('ApiService Delete Error: $e');
      return false;
    }
  }

  /// Add comment to a post permanently on MongoDB Atlas via Render backend
  static Future<Map<String, dynamic>?> addComment({
    required String reviewId,
    required String text,
    required String name,
  }) async {
    try {
      final Uri uri = Uri.parse('$_baseUrl/$reviewId/comments');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'text': text,
              'name': name,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('ApiService: Comment saved permanently to MongoDB Atlas server!');
        return data;
      }
    } catch (e) {
      debugPrint('ApiService Add Comment Error: $e');
    }
    return null;
  }

  /// Delete comment from a post permanently on MongoDB Atlas
  static Future<bool> deleteComment({
    required String reviewId,
    required String commentId,
    required String userName,
  }) async {
    try {
      final Uri uri = Uri.parse('$_baseUrl/$reviewId/comments/$commentId');
      final response = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'x-user-name': userName,
        },
      ).timeout(const Duration(seconds: 6));
      return response.statusCode == 200;
    } catch (e) {
      debugPrint('ApiService Delete Comment Error: $e');
      return false;
    }
  }

  /// React (upvote / downvote / FB reaction) to a post permanently on MongoDB Atlas
  static Future<Map<String, dynamic>?> reactToReview({
    required String reviewId,
    required String reactionType,
    required String userName,
  }) async {
    try {
      final Uri uri = Uri.parse('$_baseUrl/$reviewId/react');
      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'reactionType': reactionType,
              'userName': userName,
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('ApiService: Reaction saved permanently to MongoDB Atlas server!');
        return data;
      }
    } catch (e) {
      debugPrint('ApiService React Error: $e');
    }
    return null;
  }
}
