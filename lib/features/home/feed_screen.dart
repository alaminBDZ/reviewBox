import 'dart:io';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../core/network/api_service.dart';
import '../../core/services/recommendation_service.dart';
import '../../core/services/session_service.dart';
import '../../shared/widgets/ai_assistant_dialog.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/fb_reaction_picker.dart';
import '../profile/reviewer_profile_screen.dart';
import '../review/create_post_screen.dart';
import '../review/widgets/comment_sheet.dart';
import '../review/widgets/share_sheet.dart';
import 'place_detail_screen.dart';
import 'search_screen.dart';

enum _VoteState { none, up, down }

class _Review {
  final String id;
  final String name, place, category, avatarLetter, timeAgo;
  String caption;
  double rating;
  final bool isReview;
  final bool isRequest;
  final String? targetItemName;
  final List<String> tags;
  final List<String> mediaPaths;
  final LatLng location;
  int up, down;
  _VoteState vote;
  FbReactionType fbReaction;
  final List<Comment> comments;

  _Review({
    String? id,
    required this.name,
    required this.place,
    required this.category,
    required this.caption,
    required this.avatarLetter,
    required this.timeAgo,
    required this.rating,
    required this.up,
    required this.down,
    LatLng? location,
    this.isReview = true,
    this.isRequest = false,
    this.targetItemName,
    this.tags = const [],
    this.mediaPaths = const [],
    _VoteState? vote,
    FbReactionType? fbReaction,
    List<Comment>? comments,
  })  : id = id ?? 'rev_${DateTime.now().microsecondsSinceEpoch}',
        location = location ?? const LatLng(22.4716, 91.7877),
        vote = vote ?? _VoteState.none,
        fbReaction = fbReaction ?? FbReactionType.none,
        comments = comments ?? [];
}

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  static const _feedTypes = [
    '🏠 For You ✨',
    '⭐ Reviews',
    '💬 Posts',
    '🤝 Requests 🤝'
  ];

  static const _categories = [
    'All',
    'Mess',
    'Restaurant',
    'Gadget',
    'Accommodation',
    'Services',
  ];

  static const _popularTags = [
    '#All',
    '#BudgetFriendly',
    '#FastWifi',
    '#CleanFood',
    '#QuietPlace',
    '#ACRoom',
    '#NearCampus',
    '#StudentDiscount',
    '#GirlsMess',
    '#GoodService',
  ];

  String _currentUserName = 'You';
  bool _isAdmin = false;
  String _selectedTag = '#All';
  String _category = 'All';
  String _activeFeedType = '🏠 For You ✨';

  // Collapsible Filters State
  bool _isFiltersExpanded = true;

  // Dynamic reviews list
  final List<_Review> _reviews = [];

  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  bool _isFetchingServer = true;

  @override
  void initState() {
    super.initState();
    _reviews.addAll(_getDummyReviews());
    _loadUserPermissions();
    RecommendationService.init();
    _fetchReviewsFromBackend();
    _scrollController.addListener(_onScroll);
  }

  static List<_Review> _getDummyReviews() {
    return [
      _Review(
        id: 'rev_dummy_1',
        name: 'Md. Alamin Molla',
        avatarLetter: 'A',
        timeAgo: '2 hours ago',
        place: 'Shams Mess, Zakir Hossain Road',
        category: 'Mess',
        caption:
            'SubhanAllah! Highly recommend Shams Mess for university students. Extremely clean rooms, high-speed Wi-Fi for studying, and fresh halal food served 3 times daily. Monthly meal system is very affordable (৳ 3,400/month)!',
        rating: 4.8,
        up: 42,
        down: 1,
        tags: ['#BudgetFriendly', '#CleanFood', '#NearCampus', '#FastWifi'],
        comments: [
          Comment(
            id: 'c_1',
            name: 'Tariq Hasan',
            text: 'Brother Alamin, do they have 24/7 generator backup during summer?',
            time: '1h',
          ),
          Comment(
            id: 'c_2',
            name: 'Md. Alamin Molla',
            text: 'Yes Tariq! Instant IPS generator backup for fans and lights.',
            time: '45m',
          ),
        ],
      ),
      _Review(
        id: 'rev_dummy_2',
        name: 'Tariq Hasan',
        avatarLetter: 'T',
        timeAgo: '4 hours ago',
        place: 'Kacchi Bhai GEC, Chattogram',
        category: 'Restaurant',
        caption:
            'Alhamdulillah! Celebrating our CSE semester finals at Kacchi Bhai GEC. The mutton kacchi biryani was cooked to perfection with tender mutton, aromatic basmati rice, and cold borhani. Must try for campus treats!',
        rating: 5.0,
        up: 38,
        down: 0,
        tags: ['#CleanFood', '#StudentDiscount', '#GoodService'],
        comments: [
          Comment(
            id: 'c_3',
            name: 'Omar Farooq',
            text: 'Is there any student ID discount available?',
            time: '2h',
          ),
          Comment(
            id: 'c_4',
            name: 'Tariq Hasan',
            text: 'Yes! 10% discount on showing CU Student ID card.',
            time: '1h',
          ),
        ],
      ),
      _Review(
        id: 'rev_dummy_3',
        name: 'Omar Farooq',
        avatarLetter: 'O',
        timeAgo: '1 day ago',
        place: 'Green Life Mess, 2 No. Gate',
        category: 'Mess',
        caption:
            'Green Life Mess has been my home for 2 years now. Peaceful environment for study, attached bathroom options, and delicious fish curry on Fridays. Mess manager Md. Rashid uncle is very cooperative.',
        rating: 4.5,
        up: 29,
        down: 0,
        tags: ['#QuietPlace', '#CleanFood', '#ACRoom'],
      ),
      _Review(
        id: 'rev_dummy_4',
        name: 'Hamza Rahman',
        avatarLetter: 'H',
        timeAgo: '2 days ago',
        place: 'CU Food Court, University Area',
        category: 'Restaurant',
        caption:
            'Quick lunch spot right near the Science Faculty! Hot parathas, dal, and fresh tea between lectures. Very economic pricing for everyday student lunch.',
        rating: 4.2,
        up: 19,
        down: 0,
        tags: ['#NearCampus', '#BudgetFriendly'],
      ),
      _Review(
        id: 'rev_dummy_5',
        name: 'Zayd Al-Mansur',
        avatarLetter: 'Z',
        timeAgo: '2 days ago',
        place: 'Laptop Studio CU, Reazuddin Bazar',
        category: 'Gadget',
        caption:
            'Upgraded my laptop SSD and RAM here for programming projects. Quick 2-hour service, genuine warranty, and student-friendly pricing. Recommended for all CSE students!',
        rating: 4.9,
        up: 31,
        down: 1,
        tags: ['#GoodService', '#StudentDiscount'],
      ),
      _Review(
        id: 'rev_dummy_6',
        name: 'Bilal Hossain',
        avatarLetter: 'B',
        timeAgo: '3 days ago',
        place: 'Chattogram Campus Area',
        category: 'Accommodation',
        caption:
            'Assalamu Alaikum brothers! Looking for an AC single room mess near 2 No. Gate or 1 No. Gate with fast Wi-Fi and quiet atmosphere for Masters study. Any recommendations?',
        rating: 0.0,
        up: 15,
        down: 0,
        isReview: false,
        isRequest: true,
        tags: ['#ACRoom', '#QuietPlace', '#NearCampus'],
        comments: [
          Comment(
            id: 'c_5',
            name: 'Md. Alamin Molla',
            text: 'Check out Shams Mess near Zakir Hossain Road brother, single AC rooms are available!',
            time: '3h',
          ),
        ],
      ),
    ];
  }

  Future<void> _loadUserPermissions() async {
    final name = await SessionService.getCurrentUserName();
    final admin = await SessionService.isAdmin();
    if (mounted) {
      setState(() {
        _currentUserName = name;
        _isAdmin = admin;
      });
    }
  }

  /// Fetch live posts from Render.com server & MongoDB Atlas
  Future<void> _fetchReviewsFromBackend() async {
    if (!mounted) return;
    setState(() => _isFetchingServer = true);

    final result = await ApiService.fetchReviews(
      page: 1,
      limit: 30,
      category: _category,
    );

    if (!mounted) return;

    if (result.items.isNotEmpty) {
      final List<_Review> fetched = result.items.map((apiItem) {
        final authorName = apiItem.userName.isNotEmpty ? apiItem.userName : 'Student';
        final initialLetter = authorName[0].toUpperCase();

        final parsedComments = apiItem.commentsList.map((c) {
          if (c is Map) {
            return Comment(
              id: c['id']?.toString() ?? 'c_${DateTime.now().millisecondsSinceEpoch}',
              name: c['name']?.toString() ?? 'Anonymous',
              text: c['text']?.toString() ?? '',
              time: c['time']?.toString() ?? 'Just now',
            );
          }
          return Comment(name: 'Student', text: c.toString(), time: 'Just now');
        }).toList();

        return _Review(
          id: apiItem.id,
          name: authorName,
          avatarLetter: initialLetter,
          timeAgo: 'Recent',
          place: apiItem.area.isNotEmpty ? apiItem.area : 'Campus, Chattogram',
          category: apiItem.category,
          caption: apiItem.body,
          rating: apiItem.rating,
          up: apiItem.up,
          down: apiItem.down,
          isReview: !apiItem.isRequest,
          isRequest: apiItem.isRequest,
          tags: apiItem.tags,
          comments: parsedComments,
        );
      }).toList();

      setState(() {
        _reviews.clear();
        _reviews.addAll(fetched);
        // Include dummy showcase items if not already present
        for (final dummy in _getDummyReviews()) {
          if (!_reviews.any((r) => r.id == dummy.id || (r.name == dummy.name && r.caption == dummy.caption))) {
            _reviews.add(dummy);
          }
        }
        _isFetchingServer = false;
      });
    } else {
      setState(() {
        _reviews.clear();
        _reviews.addAll(_getDummyReviews());
        _isFetchingServer = false;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreReviews();
    }
  }

  Future<void> _loadMoreReviews() async {
    if (_isLoadingMore) return;
    setState(() => _isLoadingMore = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isLoadingMore = false);
  }

  Future<void> _handleRefresh() async {
    await _loadUserPermissions();
    await _fetchReviewsFromBackend();
  }

  void _recordInteraction(_Review r, {double weight = 1.0}) {
    RecommendationService.recordInteraction(
      category: r.category,
      tags: r.tags,
      weight: weight,
    );
  }

  void _onReactionSelected(_Review r, FbReactionType type) {
    setState(() {
      if (r.vote == _VoteState.down) {
        if (r.down > 0) r.down--;
        r.vote = _VoteState.none;
      }

      if (type == FbReactionType.none || r.fbReaction == type) {
        if (r.fbReaction != FbReactionType.none) {
          if (r.up > 0) r.up--;
        }
        r.fbReaction = FbReactionType.none;
        r.vote = _VoteState.none;
      } else {
        if (r.fbReaction == FbReactionType.none) {
          r.up++;
        }
        r.fbReaction = type;
        r.vote = _VoteState.up;
        _recordInteraction(r, weight: 2.0);
      }
    });

    // Persist reaction permanently to MongoDB Atlas via Render backend
    ApiService.reactToReview(
      reviewId: r.id,
      reactionType: type.name,
      userName: _currentUserName.isNotEmpty ? _currentUserName : 'You',
    );
  }

  void _editPost(_Review r, String newCaption, double newRating) async {
    final bool isOwner = r.name == 'You' ||
        (_currentUserName.isNotEmpty &&
            r.name.trim().toLowerCase() == _currentUserName.trim().toLowerCase());

    if (!isOwner && !_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Forbidden: You can only edit your own posts.'),
        ),
      );
      return;
    }

    setState(() {
      r.caption = newCaption;
      r.rating = newRating;
    });

    await ApiService.updateReview(
      reviewId: r.id,
      body: newCaption,
      stars: newRating,
      userName: _currentUserName,
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post updated permanently on server!')),
    );
  }

  Future<void> _deletePost(_Review r) async {
    final bool isOwner = r.name == 'You' ||
        (_currentUserName.isNotEmpty &&
            r.name.trim().toLowerCase() == _currentUserName.trim().toLowerCase());

    if (!isOwner && !_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Forbidden: You can only delete your own posts.'),
        ),
      );
      return;
    }

    setState(() {
      _reviews.removeWhere((item) => item.id == r.id);
    });

    await ApiService.deleteReview(r.id, userName: _currentUserName);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post deleted permanently from server!')),
    );
  }

  void _openComments(_Review r) {
    _recordInteraction(r, weight: 1.5);
    showCommentSheet(
      context,
      reviewTitle: r.name,
      initialComments: r.comments,
      reviewId: r.id,
    );
  }

  void _openShare(_Review r) {
    _recordInteraction(r, weight: 1.0);
    showShareSheet(context, title: r.name);
  }

  Future<void> _openCreatePost({PostType initialType = PostType.review}) async {
    final result = await Navigator.push<PostResult>(
      context,
      MaterialPageRoute(builder: (_) => CreatePostScreen(initialType: initialType)),
    );

    if (result == null) return;

    final String authorName =
        _currentUserName.isNotEmpty ? _currentUserName : 'You';
    final String initialLetter =
        authorName.isNotEmpty ? authorName[0].toUpperCase() : 'Y';

    // 1. Create locally for instant UI update
    final newLocalReview = _Review(
      name: authorName,
      avatarLetter: initialLetter,
      timeAgo: 'Just now',
      place: 'Campus, Chattogram',
      category: result.category,
      caption: result.caption,
      rating: result.rating,
      up: 0,
      down: 0,
      isReview: result.isReview,
      isRequest: result.isRequest,
      targetItemName: result.targetItemName,
      tags: result.tags,
      mediaPaths: result.mediaPaths,
    );

    setState(() {
      _reviews.insert(0, newLocalReview);
    });

    // 2. Persist permanently to Render backend & MongoDB Atlas Cloud Database
    final savedApiReview = await ApiService.createReview(
      vendorName: result.targetItemName ?? result.category,
      category: result.category,
      area: 'Campus, Chattogram',
      stars: result.rating,
      body: result.caption,
      userName: authorName,
      tags: result.tags,
      isRequest: result.isRequest,
    );

    if (savedApiReview != null) {
      debugPrint('FeedScreen: Post saved permanently to MongoDB Atlas with ID ${savedApiReview.id}');
      _fetchReviewsFromBackend();
    }
  }

  List<_Review> get _filteredReviews {
    return _reviews.where((r) {
      if (_category != 'All' && r.category.toLowerCase() != _category.toLowerCase()) {
        return false;
      }
      if (_selectedTag != '#All') {
        final matches = r.tags.any(
            (t) => t.toLowerCase() == _selectedTag.toLowerCase());
        if (!matches) return false;
      }
      if (_activeFeedType == '⭐ Reviews') return r.isReview && !r.isRequest;
      if (_activeFeedType == '💬 Posts') return !r.isReview && !r.isRequest;
      if (_activeFeedType == '🤝 Requests 🤝') return r.isRequest;
      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reviewsToDisplay = _filteredReviews;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primary,
          child: Column(
            children: [
              _buildTopHeader(theme),
              _buildFeedTypeFilterRow(theme),
              const SizedBox(height: 6),
              Expanded(
                child: ListView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(bottom: 90),
                  children: [
                    _buildWhatsTrendingSection(theme),
                    _buildCollapsibleFiltersBar(theme),
                    if (_isFetchingServer && reviewsToDisplay.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Column(
                            children: [
                              CircularProgressIndicator(),
                              SizedBox(height: 12),
                              Text('Connecting to live Render server...', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        ),
                      )
                    else if (reviewsToDisplay.isEmpty)
                      _buildEmptyState(theme)
                    else
                      ...reviewsToDisplay.map((r) => _buildReviewCard(theme, r)),
                    if (_isLoadingMore)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 1. Top Header Row
  Widget _buildTopHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
      child: Row(
        children: [
          const AppLogo(size: AppLogoSize.small),
          const SizedBox(width: 8),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ReviewBox',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: AppColors.primary,
                ),
              ),
              Text(
                'Share • Review • Discover',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => showAIAssistantDialog(context),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 16),
                  SizedBox(width: 4),
                  Text(
                    'Ask AI',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.search_rounded, size: 22),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none_rounded, size: 22),
                onPressed: () {},
              ),
              Positioned(
                top: 10,
                right: 12,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 2. Top Feed Type Filter Pills Row
  Widget _buildFeedTypeFilterRow(ThemeData theme) {
    return SizedBox(
      height: 38,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _feedTypes.length,
        itemBuilder: (context, index) {
          final type = _feedTypes[index];
          final selected = _activeFeedType == type;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _activeFeedType = type),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primary
                      : theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? AppColors.primary : theme.dividerColor,
                  ),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: selected
                        ? Colors.white
                        : theme.textTheme.bodyMedium?.color,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// 3. 🔥 What's Trending Now Carousel Section
  Widget _buildWhatsTrendingSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              const Text(
                '🔥 What\'s Trending Now',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.3,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.pink.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.pink.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.bolt_rounded, color: Colors.pink, size: 14),
                    SizedBox(width: 2),
                    Text(
                      'LIVE CAMPUS',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: Colors.pink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              _buildTrendingCard(
                theme: theme,
                badge: '#1 Trending in Messes 🔥',
                rating: '4.8',
                title: 'Shams Mess',
                subtitle: '📈 340+ Student Taps',
                gradientColors: [const Color(0xFF1E293B), const Color(0xFF0F172A)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PlaceDetailScreen(
                      name: 'Shams Mess',
                      area: 'Zakir Hossain Road',
                      category: 'Mess',
                      rating: 4.8,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _buildTrendingCard(
                theme: theme,
                badge: '#2 Hot Food Spot ⚡',
                rating: '4.6',
                title: 'Kacchi Bhai GEC',
                subtitle: '📈 410+ Reviews',
                gradientColors: [const Color(0xFF431407), const Color(0xFF1E1B4B)],
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PlaceDetailScreen(
                      name: 'Kacchi Bhai GEC',
                      area: 'GEC Circle',
                      category: 'Restaurant',
                      rating: 4.6,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrendingCard({
    required ThemeData theme,
    required String badge,
    required String rating,
    required String title,
    required String subtitle,
    required List<Color> gradientColors,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 220,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradientColors,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.amber,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.black45,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.star_rounded, color: Colors.amber, size: 12),
                      const SizedBox(width: 2),
                      Text(
                        rating,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w900,
              ),
            ),
            Row(
              children: [
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 10,
                  ),
                ),
                const Spacer(),
                const CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.arrow_forward_rounded, size: 12, color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// 4. Collapsible Filters & Hashtags Box
  Widget _buildCollapsibleFiltersBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.filter_list_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text(
                      'Filters',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.tag_rounded, color: AppColors.primary, size: 16),
              const SizedBox(width: 2),
              const Text(
                'Hashtags',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () =>
                    setState(() => _isFiltersExpanded = !_isFiltersExpanded),
                child: Icon(
                  _isFiltersExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
              ),
            ],
          ),

          if (_isFiltersExpanded) ...[
            const SizedBox(height: 10),
            // Category Chips Row
            SizedBox(
              height: 32,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  final selected = _category == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(cat, style: const TextStyle(fontSize: 10)),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selected ? Colors.white : null,
                      ),
                      onSelected: (_) {
                        setState(() => _category = cat);
                        _fetchReviewsFromBackend();
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            // Popular Hashtags Row
            SizedBox(
              height: 30,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _popularTags.length,
                itemBuilder: (context, i) {
                  final tag = _popularTags[i];
                  final selected = _selectedTag == tag;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(tag, style: const TextStyle(fontSize: 10)),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primary.withValues(alpha: 0.18),
                      labelStyle: TextStyle(
                        color: selected
                            ? AppColors.primary
                            : theme.textTheme.bodyMedium?.color,
                        fontWeight:
                            selected ? FontWeight.bold : FontWeight.normal,
                      ),
                      onSelected: (_) => setState(() => _selectedTag = tag),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit_note_rounded,
                  size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            const Text(
              'No posts yet in this feed',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Be the first student to post a review or ask a friend!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text('Create New Post'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () => _openCreatePost(initialType: PostType.review),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewCard(ThemeData theme, _Review r) {
    final bool isOwner = r.name == 'You' ||
        (_currentUserName.isNotEmpty &&
            r.name.trim().toLowerCase() == _currentUserName.trim().toLowerCase());

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recommendation Header Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome_rounded, color: AppColors.primary, size: 14),
                SizedBox(width: 6),
                Text(
                  'Top Rated Choice by Campus Peers 👑',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),

          // User Row
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ReviewerProfileScreen(
                        reviewerName: r.name,
                        avatarLetter: r.avatarLetter,
                        location: r.place,
                      ),
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 20,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      r.avatarLetter,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(r.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                      Text('${r.place} • ${r.timeAgo}',
                          style:
                              const TextStyle(fontSize: 11, color: Colors.grey)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.forCategory(r.category)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '🍽️ ${r.category}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.forCategory(r.category),
                    ),
                  ),
                ),
                if (isOwner || _isAdmin)
                  PopupMenuButton<String>(
                    icon: const Icon(Icons.more_vert_rounded, size: 20),
                    onSelected: (val) {
                      if (val == 'edit') {
                        _showEditDialog(r);
                      } else if (val == 'delete') {
                        _deletePost(r);
                      }
                    },
                    itemBuilder: (ctx) => [
                      const PopupMenuItem(
                          value: 'edit',
                          child: Row(children: [
                            Icon(Icons.edit_rounded, size: 18),
                            SizedBox(width: 8),
                            Text('Edit')
                          ])),
                      const PopupMenuItem(
                          value: 'delete',
                          child: Row(children: [
                            Icon(Icons.delete_outline_rounded,
                                color: AppColors.error, size: 18),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: AppColors.error))
                          ])),
                    ],
                  ),
              ],
            ),
          ),

          // Prominent Top Star Rating Badge
          if (r.isReview && r.rating > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 2, 14, 6),
              child: Row(
                children: [
                  ...List.generate(5, (starIdx) {
                    return Icon(
                      starIdx < r.rating.round() ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.star,
                      size: 18,
                    );
                  }),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.star.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${r.rating.toStringAsFixed(1)} / 5.0',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Caption Text
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
            child: Text(r.caption,
                style: const TextStyle(fontSize: 13, height: 1.4)),
          ),

          // Tags Row
          if (r.tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Wrap(
                spacing: 6,
                children: r.tags.map((t) {
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      t,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          // Media Attachments
          if (r.mediaPaths.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 180,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                itemCount: r.mediaPaths.length,
                itemBuilder: (context, i) {
                  final path = r.mediaPaths[i];
                  final isNetwork = path.startsWith('http');
                  return Container(
                    width: 220,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Colors.grey.withValues(alpha: 0.2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: isNetwork
                        ? Image.network(path, fit: BoxFit.cover)
                        : Image.file(File(path), fit: BoxFit.cover),
                  );
                },
              ),
            ),
          ],

          const Divider(height: 16),

          // Bottom Bar (Rating + Action Buttons + Ask AI)
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Row(
              children: [
                if (r.isReview && r.rating > 0) ...[
                  ...List.generate(5, (index) {
                    return Icon(
                      index < r.rating.floor()
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.star,
                      size: 16,
                    );
                  }),
                  const SizedBox(width: 4),
                  Text('${r.rating}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 13)),
                ],
                const Spacer(),
                FbReactionButton(
                  currentReaction: r.fbReaction,
                  reactionCount: r.up,
                  onReactionSelected: (type) => _onReactionSelected(r, type),
                ),
                IconButton(
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
                  onPressed: () => _openComments(r),
                ),
                IconButton(
                  icon: const Icon(Icons.share_outlined, size: 20),
                  onPressed: () => _openShare(r),
                ),
                // Ask AI Button Action Chip
                GestureDetector(
                  onTap: () => showAIAssistantDialog(context),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.add_rounded, color: Colors.white, size: 14),
                        SizedBox(width: 2),
                        Icon(Icons.auto_awesome_rounded,
                            color: Colors.white, size: 14),
                        SizedBox(width: 4),
                        Text(
                          'Ask AI',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showEditDialog(_Review r) {
    final captionCtrl = TextEditingController(text: r.caption);
    double currentRating = r.rating;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Post'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: captionCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Caption'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _editPost(r, captionCtrl.text.trim(), currentRating);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
