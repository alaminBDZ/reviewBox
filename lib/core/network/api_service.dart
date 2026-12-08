import 'dart:async';
import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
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

/// Live Service for ReviewBox connecting directly to Firebase Firestore Cloud Database.
class ApiService {
  static const String _baseUrl = 'https://reviewbox.onrender.com/api/reviews';

  /// Seed initial review data into Firebase Firestore Cloud Database if collection is empty
  static Future<void> seedInitialReviewsToFirestore() async {
    try {
      final reviewsRef = FirebaseFirestore.instance.collection('reviews');
      final snapshot = await reviewsRef.limit(1).get();
      if (snapshot.docs.isNotEmpty) return;

      debugPrint('ApiService: Seeding initial review records directly into Firebase Firestore...');

      final seedData = [
        {
          'vendorName': 'Shams Mess',
          'category': 'Mess',
          'area': 'Zakir Hossain Road',
          'stars': 4.8,
          'body': 'SubhanAllah! Highly recommend Shams Mess for university students. Extremely clean rooms, high-speed Wi-Fi for studying, and fresh halal food served 3 times daily. Monthly meal system is very affordable (৳ 3,400/month)! #BudgetFriendly #CleanFood #NearCampus #FastWifi',
          'userName': 'Md. Alamin Molla',
          'tags': ['#BudgetFriendly', '#CleanFood', '#NearCampus', '#FastWifi'],
          'isRequest': false,
          'up': 42,
          'down': 1,
          'reactions': {'Tariq Hasan': 'love', 'Omar Farooq': 'like'},
          'commentsList': [
            { 'id': 'c_1', 'name': 'Tariq Hasan', 'text': 'Brother Alamin, do they have 24/7 generator backup during summer?', 'time': '1h' },
            { 'id': 'c_2', 'name': 'Md. Alamin Molla', 'text': 'Yes Tariq! Instant IPS generator backup for fans and lights.', 'time': '45m' },
          ],
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'vendorName': 'Kacchi Bhai GEC',
          'category': 'Restaurant',
          'area': 'GEC Circle',
          'stars': 5.0,
          'body': 'Alhamdulillah! Celebrating our CSE semester finals at Kacchi Bhai GEC. The mutton kacchi biryani was cooked to perfection with tender mutton, aromatic basmati rice, and cold borhani. Must try for campus treats! #CleanFood #StudentDiscount #GoodService',
          'userName': 'Tariq Hasan',
          'tags': ['#CleanFood', '#StudentDiscount', '#GoodService'],
          'isRequest': false,
          'up': 38,
          'down': 0,
          'reactions': {'Md. Alamin Molla': 'love', 'Hamza Rahman': 'like'},
          'commentsList': [
            { 'id': 'c_3', 'name': 'Omar Farooq', 'text': 'Is there any student ID discount available?', 'time': '2h' },
            { 'id': 'c_4', 'name': 'Tariq Hasan', 'text': 'Yes! 10% discount on showing CU Student ID card.', 'time': '1h' },
          ],
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'vendorName': 'Green Life Mess',
          'category': 'Mess',
          'area': '2 No. Gate',
          'stars': 4.5,
          'body': 'Green Life Mess has been my home for 2 years now. Peaceful environment for study, attached bathroom options, and delicious fish curry on Fridays. Mess manager Md. Rashid uncle is very cooperative. #QuietPlace #CleanFood #ACRoom',
          'userName': 'Omar Farooq',
          'tags': ['#QuietPlace', '#CleanFood', '#ACRoom'],
          'isRequest': false,
          'up': 29,
          'down': 0,
          'reactions': {'Md. Alamin Molla': 'like'},
          'commentsList': [],
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'vendorName': 'CU Food Court',
          'category': 'Restaurant',
          'area': 'University Area',
          'stars': 4.2,
          'body': 'Quick lunch spot right near the Science Faculty! Hot parathas, dal, and fresh tea between lectures. Very economic pricing for everyday student lunch. #NearCampus #BudgetFriendly',
          'userName': 'Hamza Rahman',
          'tags': ['#NearCampus', '#BudgetFriendly'],
          'isRequest': false,
          'up': 19,
          'down': 0,
          'reactions': {},
          'commentsList': [],
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'vendorName': 'Laptop Studio CU',
          'category': 'Gadget',
          'area': 'Reazuddin Bazar',
          'stars': 4.9,
          'body': 'Upgraded my laptop SSD and RAM here for programming projects. Quick 2-hour service, genuine warranty, and student-friendly pricing. Recommended for all CSE students! #GoodService #StudentDiscount',
          'userName': 'Zayd Al-Mansur',
          'tags': ['#GoodService', '#StudentDiscount'],
          'isRequest': false,
          'up': 31,
          'down': 1,
          'reactions': {'Md. Alamin Molla': 'like'},
          'commentsList': [],
          'createdAt': FieldValue.serverTimestamp(),
        },
        {
          'vendorName': 'Chattogram Campus Area',
          'category': 'Accommodation',
          'area': '2 No. Gate',
          'stars': 0.0,
          'body': 'Assalamu Alaikum brothers! Looking for an AC single room mess near 2 No. Gate or 1 No. Gate with fast Wi-Fi and quiet atmosphere for Masters study. Any recommendations? 🤝 #ACRoom #QuietPlace #NearCampus',
          'userName': 'Bilal Hossain',
          'tags': ['#ACRoom', '#QuietPlace', '#NearCampus'],
          'isRequest': true,
          'targetItemName': 'Chattogram Campus Area',
          'up': 15,
          'down': 0,
          'reactions': {},
          'commentsList': [
            { 'id': 'c_5', 'name': 'Md. Alamin Molla', 'text': 'Check out Shams Mess near Zakir Hossain Road brother, single AC rooms are available!', 'time': '3h' },
          ],
          'createdAt': FieldValue.serverTimestamp(),
        },
      ];

      for (final item in seedData) {
        await reviewsRef.add(item);
      }
      debugPrint('ApiService: ✅ Firebase Firestore seeded with reviews collection successfully!');
    } catch (e) {
      debugPrint('ApiService Seed Error: $e');
    }
  }

  /// Fetch posts/reviews live from Firebase Firestore Cloud Database
  static Future<ApiResult> fetchReviews({
    required int page,
    required int limit,
    required String category,
  }) async {
    try {
      Query query = FirebaseFirestore.instance.collection('reviews').orderBy('createdAt', descending: true);
      if (category != 'All' && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      var snapshot = await query.limit(limit * page).get();

      // Automatically seed if Firestore reviews collection is empty
      if (snapshot.docs.isEmpty && (category == 'All' || category.isEmpty)) {
        await seedInitialReviewsToFirestore();
        snapshot = await query.limit(limit * page).get();
      }

      if (snapshot.docs.isNotEmpty) {
        final items = snapshot.docs.map((doc) {
          final data = Map<String, dynamic>.from(doc.data() as Map);
          data['id'] = doc.id;
          return ApiReview.fromJson(data);
        }).toList();
        return ApiResult(items: items, hasNext: snapshot.docs.length >= (limit * page));
      }
    } catch (e) {
      debugPrint('Firestore fetchReviews Error: $e');
    }

    // Fallback to HTTP API
    try {
      final Uri uri = Uri.parse('$_baseUrl?page=$page&limit=$limit&category=$category');
      final response = await http.get(uri).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List itemsJson = data['data'] ?? [];
        final bool hasNext = data['pagination']?['hasNext'] ?? false;

        final items = itemsJson.map((j) => ApiReview.fromJson(j)).toList();
        return ApiResult(items: items, hasNext: hasNext);
      }
    } catch (_) {}

    return ApiResult(items: [], hasNext: false);
  }

  /// Create a new post/review permanently on Firebase Firestore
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
      final docRef = await FirebaseFirestore.instance.collection('reviews').add({
        'vendorName': vendorName,
        'category': category,
        'area': area,
        'stars': stars,
        'body': body,
        'userName': userName,
        'tags': tags,
        'isRequest': isRequest,
        'up': 0,
        'down': 0,
        'reactions': {},
        'commentsList': [],
        'createdAt': FieldValue.serverTimestamp(),
      });

      debugPrint('ApiService: Post saved permanently to Firebase Firestore with ID ${docRef.id}');

      final savedData = {
        'id': docRef.id,
        'vendorName': vendorName,
        'category': category,
        'area': area,
        'stars': stars,
        'body': body,
        'userName': userName,
        'tags': tags,
        'isRequest': isRequest,
        'up': 0,
        'down': 0,
        'commentsList': [],
      };
      return ApiReview.fromJson(savedData);
    } catch (e) {
      debugPrint('Firestore createReview Error: $e');
    }

    // Fallback to HTTP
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
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 201 || response.statusCode == 200) {
        return ApiReview.fromJson(jsonDecode(response.body));
      }
    } catch (_) {}
    return null;
  }

  /// Update / Edit an existing post/review permanently on Firebase Firestore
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
      await FirebaseFirestore.instance.collection('reviews').doc(reviewId).update({
        'body': body,
        'stars': stars,
        if (category != null) 'category': category,
        if (vendorName != null) 'vendorName': vendorName,
        if (tags != null) 'tags': tags,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      debugPrint('ApiService: Post updated permanently on Firebase Firestore');
      return null;
    } catch (e) {
      debugPrint('Firestore updateReview Error: $e');
    }
    return null;
  }

  /// Delete post from Firebase Firestore permanently
  static Future<bool> deleteReview(String id, {String userName = 'You'}) async {
    try {
      await FirebaseFirestore.instance.collection('reviews').doc(id).delete();
      debugPrint('ApiService: Post deleted permanently from Firebase Firestore');
      return true;
    } catch (e) {
      debugPrint('Firestore deleteReview Error: $e');
    }
    return false;
  }

  /// Add comment to a post permanently on Firebase Firestore
  static Future<Map<String, dynamic>?> addComment({
    required String reviewId,
    required String text,
    required String name,
  }) async {
    try {
      final commentMap = {
        'id': 'c_${DateTime.now().millisecondsSinceEpoch}',
        'name': name,
        'text': text,
        'time': 'Just now',
        'createdAt': DateTime.now().toIso8601String(),
      };
      await FirebaseFirestore.instance.collection('reviews').doc(reviewId).update({
        'commentsList': FieldValue.arrayUnion([commentMap]),
      });
      debugPrint('ApiService: Comment saved permanently to Firebase Firestore');
      return commentMap;
    } catch (e) {
      debugPrint('Firestore addComment Error: $e');
    }
    return null;
  }

  /// Delete comment from a post permanently on Firebase Firestore
  static Future<bool> deleteComment({
    required String reviewId,
    required String commentId,
    required String userName,
  }) async {
    try {
      final docSnap = await FirebaseFirestore.instance.collection('reviews').doc(reviewId).get();
      if (docSnap.exists) {
        final data = docSnap.data();
        final comments = List<dynamic>.from(data?['commentsList'] ?? []);
        comments.removeWhere((c) => c is Map && c['id'] == commentId);
        await FirebaseFirestore.instance.collection('reviews').doc(reviewId).update({
          'commentsList': comments,
        });
        debugPrint('ApiService: Comment deleted permanently from Firebase Firestore');
        return true;
      }
    } catch (e) {
      debugPrint('Firestore deleteComment Error: $e');
    }
    return false;
  }

  /// React (upvote / downvote / FB reaction) to a post permanently on Firebase Firestore
  static Future<Map<String, dynamic>?> reactToReview({
    required String reviewId,
    required String reactionType,
    required String userName,
  }) async {
    try {
      final docRef = FirebaseFirestore.instance.collection('reviews').doc(reviewId);
      await FirebaseFirestore.instance.runTransaction((transaction) async {
        final snapshot = await transaction.get(docRef);
        if (!snapshot.exists) return;

        final data = Map<String, dynamic>.from(snapshot.data() as Map);
        int up = (data['up'] as num? ?? 0).toInt();
        Map<String, dynamic> reactions = Map<String, dynamic>.from(data['reactions'] ?? {});

        final String? prev = reactions[userName];
        if (prev == reactionType || reactionType.isEmpty || reactionType == 'none') {
          reactions.remove(userName);
          if (up > 0) up--;
        } else {
          if (prev == null) up++;
          reactions[userName] = reactionType;
        }

        transaction.update(docRef, {
          'up': up,
          'reactions': reactions,
        });
      });
      debugPrint('ApiService: Reaction saved permanently to Firebase Firestore');
      return {'success': true};
    } catch (e) {
      debugPrint('Firestore reactToReview Error: $e');
    }
    return null;
  }
}
