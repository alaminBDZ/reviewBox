import 'package:flutter/foundation.dart';

import '../../core/network/api_service.dart';

/// Pure pagination/data logic for the Reviews List screen, kept separate
/// from any widget so it's easy to test and easy to swap the data source
/// later (in-memory backend -> real MySQL-backed API) without touching UI.
///
/// Call [loadNextPage] to fetch the next batch. It is safe to call this
/// repeatedly (e.g. from a scroll listener) — it no-ops while a request
/// is already in flight or once there's nothing left to load.
class ReviewsPaginationController extends ChangeNotifier {
  ReviewsPaginationController({this.pageSize = 10, this.category = 'All'});

  final int pageSize;
  final String category;

  final List<ApiReview> _items = [];
  List<ApiReview> get items => List.unmodifiable(_items);

  int _currentPage = 0; // 0 = nothing fetched yet
  int get currentPage => _currentPage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _hasMore = true;
  bool get hasMore => _hasMore;

  String? _error;
  String? get error => _error;

  bool get isEmpty => _items.isEmpty;

  /// Fetches the next page (currentPage + 1) and appends results.
  /// Guards against duplicate in-flight requests and against fetching
  /// once hasMore is false.
  Future<void> loadNextPage() async {
    if (_isLoading || !_hasMore) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    final nextPage = _currentPage + 1;

    try {
      final result = await ApiService.fetchReviews(
        page: nextPage,
        limit: pageSize,
        category: category,
      );

      _items.addAll(result.items);
      _currentPage = nextPage;
      _hasMore = result.hasNext;
    } catch (e) {
      _error = e.toString();
      // currentPage intentionally NOT advanced on failure, so retry()
      // re-requests the same page rather than skipping it.
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Retries the page that just failed (same as calling loadNextPage
  /// again — kept as a separate named method for clarity in the UI).
  Future<void> retry() => loadNextPage();

  /// Resets all state and starts over from page 1. Useful for pull-to-refresh.
  Future<void> reset() async {
    _items.clear();
    _currentPage = 0;
    _hasMore = true;
    _error = null;
    notifyListeners();
    await loadNextPage();
  }
}