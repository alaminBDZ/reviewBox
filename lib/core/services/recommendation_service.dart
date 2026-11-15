import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// FB & YouTube-style Recommendation Engine for ReviewBox.
/// Computes personalized recommendation scores based on user interest signals,
/// tag affinities, engagement metrics, recency decay, and community ratings.
class RecommendationService {
  static const String _keyCategoryAffinities = 'rec_category_affinities';
  static const String _keyTagAffinities = 'rec_tag_affinities';

  static final Map<String, double> _categoryScores = {};
  static final Map<String, double> _tagScores = {};
  static bool _initialized = false;

  /// Load user preference weights from SharedPreferences
  static Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();

    try {
      final catJson = prefs.getString(_keyCategoryAffinities);
      if (catJson != null) {
        final Map<String, dynamic> map = jsonDecode(catJson);
        map.forEach((k, v) => _categoryScores[k] = (v as num).toDouble());
      }

      final tagJson = prefs.getString(_keyTagAffinities);
      if (tagJson != null) {
        final Map<String, dynamic> map = jsonDecode(tagJson);
        map.forEach((k, v) => _tagScores[k] = (v as num).toDouble());
      }
    } catch (_) {}

    _initialized = true;
  }

  /// Record user interactions (view = 0.5, like = 1.5, upvote = 2.0, comment = 2.5, save = 3.0)
  static Future<void> recordInteraction({
    required String category,
    required List<String> tags,
    double weight = 1.0,
  }) async {
    await init();

    _categoryScores[category] = (_categoryScores[category] ?? 0) + weight;

    for (final tag in tags) {
      final formattedTag = tag.startsWith('#') ? tag : '#$tag';
      _tagScores[formattedTag] = (_tagScores[formattedTag] ?? 0) + weight;
    }

    await _saveProfile();
  }

  static Future<void> _saveProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCategoryAffinities, jsonEncode(_categoryScores));
    await prefs.setString(_keyTagAffinities, jsonEncode(_tagScores));
  }

  /// Calculate Recommendation Score (YouTube / Facebook style)
  /// Score = CategoryAffinity * 3.5 + TagAffinity * 2.8 + RatingWeight * 2.0 + Engagement * 1.2
  static double computeScore({
    required String category,
    required List<String> tags,
    required double rating,
    required int upvotes,
    required int commentCount,
    required bool isRequest,
    String? createdTimeAgo,
  }) {
    double score = 0.0;

    // 1. Category Affinity Weight
    final catWeight = _categoryScores[category] ?? 1.0;
    score += catWeight * 3.5;

    // 2. Tag Affinity Weight
    for (final tag in tags) {
      final formattedTag = tag.startsWith('#') ? tag : '#$tag';
      final tagWeight = _tagScores[formattedTag] ?? 0.5;
      score += tagWeight * 2.8;
    }

    // 3. Rating & Quality Weight
    score += (rating / 5.0) * 12.0;

    // 4. Community Engagement Score (Upvotes & Comments)
    score += (upvotes * 0.8) + (commentCount * 1.5);

    // 5. Review Requests Priority Boost for Community Feedback
    if (isRequest) {
      score += 15.0;
    }

    // 6. Recency Boost
    if (createdTimeAgo != null) {
      if (createdTimeAgo.contains('Just now') || createdTimeAgo.contains('h')) {
        score += 8.0;
      } else if (createdTimeAgo.contains('1d')) {
        score += 4.0;
      }
    }

    return score;
  }

  /// Generate human-readable recommendation explanation badge for UI
  static String getRecommendationReason({
    required String category,
    required List<String> tags,
    required double rating,
    required bool isRequest,
  }) {
    if (isRequest) {
      return '🤝 Friend Review Request needs feedback';
    }

    final topTag = tags.firstWhere(
      (t) => (_tagScores[t.startsWith('#') ? t : '#$t'] ?? 0) > 2.0,
      orElse: () => tags.isNotEmpty ? tags.first : '',
    );

    if (topTag.isNotEmpty && (_tagScores[topTag.startsWith('#') ? topTag : '#$topTag'] ?? 0) > 1.5) {
      return '✨ Recommended based on your interest in $topTag';
    }

    if ((_categoryScores[category] ?? 0) > 3.0) {
      return '🔥 Trending in $category for you';
    }

    if (rating >= 4.5) {
      return '⭐ Top Rated Choice by Campus Peers';
    }

    return '✨ Recommended For You';
  }

  /// Get top user interested tags
  static List<String> getTopUserTags({int limit = 5}) {
    final entries = _tagScores.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return entries.take(limit).map((e) => e.key).toList();
  }
}
