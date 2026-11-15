import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_service.dart';
import '../review/reviews_pagination_controller.dart';
import 'place_detail_screen.dart';

/// Facebook-style infinite-scroll list: loads 10 reviews at a time from
/// the real backend (GET /api/reviews?page=&limit=10) and appends each
/// new batch as the user nears the bottom. All page/loading/hasMore state
/// lives in [ReviewsPaginationController] — this widget only renders it
/// and decides *when* to ask for more (scroll position).
class ReviewsListScreen extends StatefulWidget {
  const ReviewsListScreen({super.key});

  @override
  State<ReviewsListScreen> createState() => _ReviewsListScreenState();
}

class _ReviewsListScreenState extends State<ReviewsListScreen> {
  late final ReviewsPaginationController _controller;
  late final ScrollController _scrollController;

  // How close to the bottom (in pixels) before we trigger the next fetch.
  static const _loadMoreThreshold = 300.0;

  @override
  void initState() {
    super.initState();
    _controller = ReviewsPaginationController(pageSize: 10)
      ..addListener(_onControllerChanged);
    _scrollController = ScrollController()..addListener(_onScroll);

    // Initial load — page 1.
    _controller.loadNextPage();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final nearBottom = position.pixels >= position.maxScrollExtent - _loadMoreThreshold;
    if (nearBottom) {
      // loadNextPage() internally no-ops if already loading or hasMore==false,
      // so this is safe to call on every scroll tick near the bottom.
      _controller.loadNextPage();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('All Reviews')),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _controller.reset,
        child: _buildBody(theme),
      ),
    );
  }

  Widget _buildBody(ThemeData theme) {
    // First-load error (nothing fetched yet at all).
    if (_controller.error != null && _controller.isEmpty) {
      return _buildFullScreenError(theme);
    }

    // First-load spinner (nothing fetched yet, request in flight).
    if (_controller.isEmpty && _controller.isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    if (_controller.isEmpty) {
      return Center(
        child: Text('No reviews yet.', style: theme.textTheme.bodyMedium),
      );
    }

    final items = _controller.items;

    return ListView.separated(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: items.length + 1, // +1 for the footer row
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) {
        if (i < items.length) {
          return _ReviewCard(review: items[i]);
        }
        return _buildFooter(theme); // last item = footer (spinner / end / error)
      },
    );
  }

  Widget _buildFooter(ThemeData theme) {
    if (_controller.isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.4, color: AppColors.primary),
          ),
        ),
      );
    }

    if (_controller.error != null) {
      // Error while loading a LATER page (we already have some items shown).
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text('Could not load more reviews.',
                style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.error)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _controller.retry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (!_controller.hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: Text(
            'No more reviews',
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildFullScreenError(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 44, color: AppColors.error),
            const SizedBox(height: 12),
            Text('Could not reach the server.', style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
            const SizedBox(height: 6),
            Text(
              'Make sure the backend is running:\ncd backend && npm start',
              style: theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _controller.retry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  final ApiReview review;
  const _ReviewCard({required this.review});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catColor = AppColors.forCategory(review.category);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaceDetailScreen(
            name: review.vendorName,
            area: review.area,
            category: review.category,
            rating: review.stars.toDouble(),
            reviewCount: 1,
          ),
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: theme.dividerColor),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 12, offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: catColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.storefront_rounded, color: catColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(review.vendorName, style: theme.textTheme.titleMedium)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: catColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(review.category,
                            style: TextStyle(color: catColor, fontWeight: FontWeight.w700, fontSize: 10.5)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(review.area, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(
                      5,
                          (i) => Icon(
                        i < review.stars ? Icons.star_rounded : Icons.star_border_rounded,
                        size: 15,
                        color: AppColors.star,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(review.body, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 4),
                  Text('— ${review.userName}',
                      style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}