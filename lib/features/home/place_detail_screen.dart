import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_service.dart';
import '../../core/services/directions_service.dart';
import '../../core/services/report_export_service.dart';
import '../../core/services/saved_places_service.dart';
import '../../core/services/session_service.dart';
import '../../shared/widgets/tailwind_rating_meter.dart';
import '../review/widgets/comment_sheet.dart';
import '../review/widgets/share_sheet.dart';
import 'write_review_screen.dart';

class PlaceDetailScreen extends StatefulWidget {
  final String name;
  final String area;
  final String category;
  final double rating;
  final int reviewCount;
  final String priceLabel;

  const PlaceDetailScreen({
    super.key,
    required this.name,
    required this.area,
    this.category = 'Mess',
    this.rating = 4.3,
    this.reviewCount = 120,
    this.priceLabel = '৳ 2500/month',
  });

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _ReviewItem {
  final String id;
  final String name, letter, timeAgo, text;
  final int stars;
  int helpful;
  bool isHelpful;
  final List<Comment> comments;

  _ReviewItem({
    required this.id,
    required this.name,
    required this.letter,
    required this.timeAgo,
    required this.text,
    required this.stars,
    required this.helpful,
    this.isHelpful = false,
    List<Comment>? comments,
  }) : comments = comments ?? [];
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 3, vsync: this);
  bool _saved = false;
  String _currentUserName = 'You';

  late final List<_ReviewItem> _reviews = [
    _ReviewItem(
      id: 'rev_pd_1',
      name: 'Md. Alamin Molla',
      letter: 'A',
      timeAgo: '2 hours ago',
      text:
          'SubhanAllah! Clean environment, friendly mess owner, and delicious daily halal meals for CU students.',
      stars: 5,
      helpful: 18,
      comments: [
        Comment(
          id: 'c_pd_1',
          name: 'Tariq Hasan',
          text: 'Brother Alamin, does this place have 24/7 IPS generator backup?',
          time: '1 hour ago',
          likeCount: 4,
          replies: [
            CommentReply(
              name: 'Md. Alamin Molla',
              text: 'Yes Tariq! Instant generator backup during power cuts.',
              time: '45 mins ago',
            ),
          ],
        ),
      ],
    ),
    _ReviewItem(
      id: 'rev_pd_2',
      name: 'Tariq Hasan',
      letter: 'T',
      timeAgo: '1 week ago',
      text:
          'Great location near CU campus with high-speed internet and generator backup for study.',
      stars: 4,
      helpful: 12,
      comments: [
        Comment(
          id: 'c_pd_2',
          name: 'Omar Farooq',
          text: 'Is there any student ID discount available?',
          time: '2 days ago',
          likeCount: 2,
        ),
      ],
    ),
    _ReviewItem(
      id: 'rev_pd_3',
      name: 'Omar Farooq',
      letter: 'O',
      timeAgo: '1 month ago',
      text:
          'Affordable monthly meal charge and cooperative room partners. Highly recommended!',
      stars: 5,
      helpful: 8,
      comments: [],
    ),
  ];

  LatLng? _apiGpsLocation;

  @override
  void initState() {
    super.initState();
    _checkSavedStatus();
    _loadUserPermissions();
    _fetchApiGpsLocation();
  }

  Future<void> _fetchApiGpsLocation() async {
    final gps = await DirectionsService.fetchRealGpsFromOSM(widget.name, area: widget.area);
    if (mounted && gps != null) {
      setState(() => _apiGpsLocation = gps);
    }
  }

  Future<void> _loadUserPermissions() async {
    final name = await SessionService.getCurrentUserName();
    if (mounted) setState(() => _currentUserName = name);
  }

  Future<void> _checkSavedStatus() async {
    final isSaved = await SavedPlacesService.isSaved(widget.name);
    if (mounted) {
      setState(() => _saved = isSaved);
    }
  }

  Future<void> _toggleSaved() async {
    final item = SavedItem(
      name: widget.name,
      area: widget.area,
      category: widget.category,
      rating: widget.rating,
      reviewCount: widget.reviewCount,
    );
    final newSavedStatus = await SavedPlacesService.toggleSaved(item);
    if (mounted) {
      setState(() => _saved = newSavedStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newSavedStatus ? '${widget.name} permanently saved!' : '${widget.name} removed from saved places.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            backgroundColor: theme.colorScheme.surface,
            leading: _circleIconButton(context, Icons.arrow_back_rounded, () => Navigator.pop(context)),
            actions: [
              _circleIconButton(
                context,
                Icons.assessment_outlined,
                () => ReportExportService.showCrystalReportModal(
                  context,
                  placeName: widget.name,
                  category: widget.category,
                  rating: widget.rating,
                  totalReviews: widget.reviewCount,
                ),
              ),
              const SizedBox(width: 8),
              _circleIconButton(context, Icons.share_outlined,
                      () => showShareSheet(context, title: widget.name)),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.forCategory(widget.category).withValues(alpha: 0.28),
                child: const Center(
                  child: Icon(Icons.storefront_rounded, size: 64, color: Colors.white70),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(widget.name, style: theme.textTheme.headlineSmall)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.forCategory(widget.category).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(widget.category,
                            style: TextStyle(
                                color: AppColors.forCategory(widget.category),
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.star, size: 18),
                      const SizedBox(width: 4),
                      Text('${widget.rating}', style: theme.textTheme.titleMedium),
                      Text(' (${widget.reviewCount} reviews)', style: theme.textTheme.bodyMedium),
                      const SizedBox(width: 12),
                      Icon(Icons.location_on_outlined, size: 15, color: theme.textTheme.bodyMedium?.color),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(widget.area,
                            style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _actionButton(theme, _saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          'Save', color: _saved ? AppColors.downvote : null,
                          onTap: _toggleSaved),
                      const SizedBox(width: 10),
                      _actionButton(theme, Icons.directions_rounded, 'Direction', onTap: () {
                        DirectionsService.openGoogleMapsDirections(
                          placeName: widget.name,
                          area: widget.area,
                        );
                      }),
                      const SizedBox(width: 10),
                      _actionButton(theme, Icons.share_outlined, 'Share',
                          onTap: () => showShareSheet(context, title: widget.name)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: theme.textTheme.bodyMedium?.color,
                    indicatorColor: AppColors.primary,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                    tabs: const [Tab(text: 'Overview'), Tab(text: 'Reviews'), Tab(text: 'Photos')],
                  ),
                ],
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: true,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(theme),
                _buildReviewsTab(theme),
                _buildPhotosTab(theme),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WriteReviewScreen(placeName: widget.name, placeArea: widget.area),
          ),
        ),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.rate_review_rounded),
        label: const Text('Write a Review', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _circleIconButton(BuildContext context, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _actionButton(ThemeData theme, IconData icon, String label,
      {Color? color, required VoidCallback onTap}) {
    final c = color ?? theme.textTheme.bodyMedium?.color ?? Colors.grey;
    return Expanded(
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: theme.dividerColor),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: c),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        // Prominent Rating Summary Meter at top of Overview
        TailwindRatingMeter(
          rating: widget.rating,
          totalReviews: widget.reviewCount,
        ),
        const SizedBox(height: 20),
        Text('About', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'A popular student ${widget.category.toLowerCase()} with affordable monthly cost, '
              'clean environment and decent food. Suitable for university students.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 24),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      DirectionsService.calculateRealDistance(
                        widget.name,
                        placeLocation: _apiGpsLocation,
                      ),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 32),
                child: Text(
                  _apiGpsLocation != null
                      ? 'GPS: ${_apiGpsLocation!.latitude.toStringAsFixed(4)}°N, ${_apiGpsLocation!.longitude.toStringAsFixed(4)}°E (${widget.area})'
                      : widget.area,
                  style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    DirectionsService.openGoogleMapsDirections(
                      placeName: widget.name,
                      area: widget.area,
                      location: _apiGpsLocation,
                    );
                  },
                  icon: const Icon(Icons.navigation_rounded, size: 18),
                  label: const Text('Open Turn-by-Turn Directions'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.primary, width: 1.2),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.priceLabel, style: theme.textTheme.titleLarge),
                    Text('Approximate cost', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.attach_money_rounded, color: AppColors.primary, size: 28),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        // Tailwind Rating Meter Summary at top of Reviews Tab
        TailwindRatingMeter(
          rating: widget.rating,
          totalReviews: widget.reviewCount,
        ),
        const SizedBox(height: 20),
        Text('Recent Student Reviews', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ...List.generate(_reviews.length, (i) {
          final r = _reviews[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      child: Text(r.letter, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name, style: theme.textTheme.titleMedium),
                          Row(
                            children: [
                              ...List.generate(5, (i) => Icon(
                                  i < r.stars ? Icons.star_rounded : Icons.star_border_rounded,
                                  size: 14, color: AppColors.star)),
                              const SizedBox(width: 6),
                              Text(r.timeAgo, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(r.text, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 8),
                Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (r.isHelpful) {
                            if (r.helpful > 0) r.helpful--;
                            r.isHelpful = false;
                          } else {
                            r.helpful++;
                            r.isHelpful = true;
                          }
                        });
                        ApiService.reactToReview(
                          reviewId: r.id,
                          reactionType: r.isHelpful ? 'like' : 'none',
                          userName: _currentUserName,
                        );
                      },
                      child: Row(
                        children: [
                          Icon(
                            r.isHelpful ? Icons.thumb_up_alt_rounded : Icons.thumb_up_alt_outlined,
                            size: 16,
                            color: r.isHelpful ? AppColors.primary : theme.textTheme.bodyMedium?.color,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Helpful (${r.helpful})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: r.isHelpful ? AppColors.primary : theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    GestureDetector(
                      onTap: () async {
                        await showCommentSheet(
                          context,
                          reviewTitle: r.name,
                          initialComments: r.comments,
                          reviewId: r.id,
                        );
                        if (mounted) setState(() {});
                      },
                      child: Row(
                        children: [
                          Icon(
                            Icons.reply_rounded,
                            size: 16,
                            color: theme.textTheme.bodyMedium?.color,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Reply (${r.comments.length})',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: theme.textTheme.bodyMedium?.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (i != _reviews.length - 1) const Divider(height: 28),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPhotosTab(ThemeData theme) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
      itemCount: 9,
      itemBuilder: (_, i) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(color: AppColors.forCategory(widget.category).withValues(alpha: 0.18 + (i % 3) * 0.05)),
      ),
    );
  }
}
