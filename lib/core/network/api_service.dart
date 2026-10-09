import 'dart:async';

/// Mock response for API reviews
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
}

class ApiResult {
  final List<ApiReview> items;
  final bool hasNext;

  ApiResult({required this.items, required this.hasNext});
}

/// A mock API service to satisfy the pagination controller's dependencies.
/// This allows the project to compile and run without a real backend.
class ApiService {
  static Future<ApiResult> fetchReviews({
    required int page,
    required int limit,
    required String category,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Simulate end of data after 3 pages
    if (page > 3) {
      return ApiResult(items: [], hasNext: false);
    }

    // Generate mock data
    final items = List.generate(limit, (i) {
      final id = (page - 1) * limit + i;
      return ApiReview(
        id: 'id_$id',
        name: 'Review $id',
        vendorName: 'Vendor $id',
        area: 'Area $id',
        category: category == 'All' ? 'Restaurant' : category,
        caption: 'Short caption $id',
        body: 'Full review body for review $id. This is where the long text goes.',
        userName: 'User $id',
        rating: (id % 5 + 1).toDouble(),
        stars: (id % 5 + 1),
      );
    });

    return ApiResult(
      items: items,
      hasNext: page < 3,
    );
  }
}

