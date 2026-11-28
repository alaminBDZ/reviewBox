import 'dart:io';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/recommendation_service.dart';
import '../../core/services/session_service.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/background.dart';
import '../../shared/widgets/fb_reaction_picker.dart';
import '../../shared/widgets/glass_container.dart';
import '../profile/reviewer_profile_screen.dart';
import '../review/create_post_screen.dart';
import '../review/widgets/comment_sheet.dart';
import '../review/widgets/share_sheet.dart';
import 'map_view_screen.dart';
import 'search_screen.dart';

enum _VoteState { none, up, down }

class _Review {
  final String id;
  final String name, place, category, avatarLetter, timeAgo;
  String caption;
  double rating;
  final bool isReview;
  final bool isRequest; // true = Friend Review Request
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
  String _feedType = 'For You ✨'; // 'For You ✨', 'Reviews', 'Posts', 'Requests 🤝'

  final List<_Review> _reviews = [
    _Review(
      id: 'rev_1',
      name: 'Tanvir Ahmed',
      avatarLetter: 'T',
      timeAgo: '2h',
      place: 'Nasirabad, Chattogram',
      category: 'Mess',
      caption:
          'Nasirabad Boys Mess is honestly the best find near campus. Clean rooms, home-style bhorta and daily fish curry. Owner is very cooperative with rent too 🙌 #BudgetFriendly #CleanFood',
      rating: 4.4,
      up: 132,
      down: 8,
      tags: ['#BudgetFriendly', '#CleanFood', '#NearCampus'],
      comments: [
        Comment(name: 'Rafiul', text: 'Wifi could be a bit faster though.', time: '1h'),
      ],
    ),
    _Review(
      id: 'rev_req_1',
      name: 'Sadaf Karim',
      avatarLetter: 'S',
      timeAgo: '1h',
      place: '2 No. Gate, Chattogram',
      category: 'Mess',
      caption:
          'Asking Friends: Has anyone lived in Green Life Mess recently? How is the water supply and wifi speed for CSE students? 🤝',
      rating: 0,
      up: 45,
      down: 1,
      isReview: false,
      isRequest: true,
      targetItemName: 'Green Life Mess',
      tags: ['#FastWifi', '#NearCampus', '#BudgetFriendly'],
      comments: [
        Comment(name: 'Tanvir', text: 'Water supply is 24/7. Wifi gets 15Mbps average.', time: '45m'),
      ],
    ),
    _Review(
      id: 'rev_2',
      name: 'Mim Chowdhury',
      avatarLetter: 'M',
      timeAgo: '4h',
      place: 'GEC Circle, Chattogram',
      category: 'Restaurant',
      caption:
          'Kacchi Bhai never disappoints 😍 Best mutton kacchi near GEC. Portion size is generous, gets crowded on Fridays though. #CleanFood #StudentDiscount',
      rating: 4.6,
      up: 214,
      down: 19,
      tags: ['#CleanFood', '#StudentDiscount'],
      comments: [
        Comment(name: 'Mim', text: 'Their borhani is also amazing!', time: '3h'),
      ],
    ),
    _Review(
      id: 'rev_3',
      name: 'Shanto Barua',
      avatarLetter: 'S',
      timeAgo: '6h',
      place: 'Reazuddin Bazar, Chattogram',
      category: 'Gadget',
      caption:
          'Xiaomi Redmi Buds 5 review after 2 weeks: great bass, 30hr battery. BT range drops after 8 meters though. #GoodService',
      rating: 4.0,
      up: 87,
      down: 14,
      tags: ['#GoodService', '#StudentDiscount'],
    ),
    _Review(
      id: 'rev_4',
      name: 'Nusrat Jahan',
      avatarLetter: 'N',
      timeAgo: '1d',
      place: 'Prabartak, Chattogram',
      category: 'Mess',
      caption:
          'Prabartak Girls Mess — safe environment, CCTV at entrance, food quality above average for the price 💯 #GirlsMess #ACRoom #QuietPlace',
      rating: 4.5,
      up: 143,
      down: 5,
      tags: ['#GirlsMess', '#ACRoom', '#QuietPlace'],
      comments: [
        Comment(name: 'Nusrat', text: 'Been here 1 year, highly recommend!', time: '20h'),
      ],
    ),
    _Review(
      id: 'rev_5',
      name: 'Rafiul Islam',
      avatarLetter: 'R',
      timeAgo: '2d',
      place: '2 No. Gate, Chattogram',
      category: 'Restaurant',
      caption:
          'Quick lunch update from CU Food Court. Fried chicken was warm and crisp, but cold drinks ran out early. #NearCampus',
      rating: 3.8,
      up: 52,
      down: 11,
      isReview: false, // plain post
      tags: ['#NearCampus'],
    ),
  ];

  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  bool _hasMorePages = true;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    _loadUserPermissions();
    RecommendationService.init();
    _scrollController.addListener(_onScroll);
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
    if (_isLoadingMore || !_hasMorePages) return;

    setState(() {
      _isLoadingMore = true;
    });

    await Future.delayed(const Duration(milliseconds: 1000));

    if (!mounted) return;

    setState(() {
      _currentPage++;
      if (_currentPage >= 3) {
        _hasMorePages = false;
      }
      _isLoadingMore = false;
    });
  }

  Future<void> _handleRefresh() async {
    await _loadUserPermissions();
    await Future.delayed(const Duration(milliseconds: 800));
    if (!mounted) return;

    setState(() {
      _currentPage = 1;
      _hasMorePages = true;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Feed updated with recommended campus posts!'),
          ],
        ),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _recordInteraction(_Review r, {double weight = 1.0}) {
    RecommendationService.recordInteraction(
      category: r.category,
      tags: r.tags,
      weight: weight,
    );
  }

  /// REACTION SELECTION & DECREMENT FIX:
  /// When user taps an active reaction to remove it (type == none or type == current reaction),
  /// the count IS DECREMENTED correctly!
  void _onReactionSelected(_Review r, FbReactionType type) {
    setState(() {
      // 1. If user previously downvoted, clear downvote count
      if (r.vote == _VoteState.down) {
        if (r.down > 0) r.down--;
        r.vote = _VoteState.none;
      }

      // 2. If user taps to REMOVE reaction (selecting same type or none)
      if (type == FbReactionType.none || r.fbReaction == type) {
        if (r.fbReaction != FbReactionType.none) {
          if (r.up > 0) r.up--;
        }
        r.fbReaction = FbReactionType.none;
        r.vote = _VoteState.none;
      } else {
        // 3. If adding a reaction for the first time
        if (r.fbReaction == FbReactionType.none) {
          r.up++;
        }
        r.fbReaction = type;
        r.vote = _VoteState.up;
        _recordInteraction(r, weight: 2.0);
      }
    });
  }

  void _editPost(_Review r, String newCaption, double newRating) {
    final bool isOwner = r.name == 'You' ||
        (_currentUserName.isNotEmpty && r.name.trim().toLowerCase() == _currentUserName.trim().toLowerCase());

    if (!isOwner && !_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Forbidden: You can only edit your own posts unless you are an admin.'),
        ),
      );
      return;
    }

    setState(() {
      r.caption = newCaption;
      r.rating = newRating;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isAdmin && !isOwner ? 'Post updated as Admin!' : 'Post updated successfully!'),
      ),
    );
  }

  void _deletePost(_Review r) {
    final bool isOwner = r.name == 'You' ||
        (_currentUserName.isNotEmpty && r.name.trim().toLowerCase() == _currentUserName.trim().toLowerCase());

    if (!isOwner && !_isAdmin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Forbidden: You can only delete your own posts unless you are an admin.'),
        ),
      );
      return;
    }

    setState(() {
      _reviews.removeWhere((item) => item.id == r.id);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isAdmin && !isOwner ? 'Post deleted as Admin!' : 'Post deleted successfully!'),
      ),
    );
  }

  void _toggleDown(_Review r) {
    setState(() {
      if (r.fbReaction != FbReactionType.none || r.vote == _VoteState.up) {
        if (r.up > 0) r.up--;
        r.fbReaction = FbReactionType.none;
      }

      if (r.vote == _VoteState.down) {
        if (r.down > 0) r.down--;
        r.vote = _VoteState.none;
      } else {
        r.down++;
        r.vote = _VoteState.down;
      }
    });
  }

  void _openComments(_Review r) {
    _recordInteraction(r, weight: 1.5);
    showCommentSheet(context, reviewTitle: r.name, initialComments: r.comments);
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

    final newReview = _Review(
      name: _currentUserName.isNotEmpty ? _currentUserName : 'You',
      avatarLetter: _currentUserName.isNotEmpty ? _currentUserName[0].toUpperCase() : 'Y',
      timeAgo: 'Just now',
      place: 'Chattogram',
      category: result.category,
      caption: result.caption,
      rating: result.rating,
      isReview: result.isReview,
      isRequest: result.isRequest,
      targetItemName: result.targetItemName,
      tags: result.tags,
      up: 0,
      down: 0,
      mediaPaths: result.mediaPaths,
    );

    setState(() {
      _reviews.insert(0, newReview);
      if (result.isRequest) {
        _feedType = 'Requests 🤝';
      } else if (result.isReview) {
        _feedType = 'Reviews';
      } else {
        _feedType = 'Posts';
      }
    });
  }

  List<_Review> _getFilteredReviews() {
    List<_Review> filtered = List.from(_reviews);

    // 1. Filter by Category
    if (_category != 'All') {
      filtered = filtered.where((r) => r.category == _category).toList();
    }

    // 2. Filter by Tag
    if (_selectedTag != '#All') {
      filtered = filtered.where((r) => r.tags.contains(_selectedTag) || r.caption.contains(_selectedTag)).toList();
    }

    // 3. Filter by Segment
    if (_feedType == 'Reviews') {
      filtered = filtered.where((r) => r.isReview && !r.isRequest).toList();
    } else if (_feedType == 'Posts') {
      filtered = filtered.where((r) => !r.isReview && !r.isRequest).toList();
    } else if (_feedType == 'Requests 🤝') {
      filtered = filtered.where((r) => r.isRequest).toList();
    } else if (_feedType == 'For You ✨') {
      // FB / YouTube Style Recommendation Algorithm Ranking
      filtered.sort((a, b) {
        final scoreA = RecommendationService.computeScore(
          category: a.category,
          tags: a.tags,
          rating: a.rating,
          upvotes: a.up,
          commentCount: a.comments.length,
          isRequest: a.isRequest,
          createdTimeAgo: a.timeAgo,
        );
        final scoreB = RecommendationService.computeScore(
          category: b.category,
          tags: b.tags,
          rating: b.rating,
          upvotes: b.up,
          commentCount: b.comments.length,
          isRequest: b.isRequest,
          createdTimeAgo: b.timeAgo,
        );
        return scoreB.compareTo(scoreA);
      });
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _getFilteredReviews();

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: PremiumBackground(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          color: AppColors.primary,
          backgroundColor: Theme.of(context).colorScheme.surface,
          displacement: 50,
          strokeWidth: 2.8,
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.top)),
              const SliverToBoxAdapter(child: _TopBar()),
              SliverToBoxAdapter(child: _buildFeedTypeToggle()),
              SliverToBoxAdapter(child: _buildTrendingSection()),
              SliverToBoxAdapter(child: _buildChips()),
              SliverToBoxAdapter(child: _buildTagChips()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                sliver: visible.isEmpty
                    ? SliverToBoxAdapter(child: _buildEmptyState())
                    : SliverList.separated(
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (_, i) {
                          final review = visible[i];
                          final recReason = _feedType == 'For You ✨'
                              ? RecommendationService.getRecommendationReason(
                                  category: review.category,
                                  tags: review.tags,
                                  rating: review.rating,
                                  isRequest: review.isRequest,
                                )
                              : null;

                          return _PostCard(
                            review: review,
                            currentUserName: _currentUserName,
                            isAdmin: _isAdmin,
                            recommendationReason: recReason,
                            onTagTap: (tag) => setState(() => _selectedTag = tag),
                            onReaction: (type) => _onReactionSelected(review, type),
                            onDown: () => _toggleDown(review),
                            onComment: () => _openComments(review),
                            onShare: () => _openShare(review),
                            onEdit: (caption, rating) => _editPost(review, caption, rating),
                            onDelete: () => _deletePost(review),
                            onAnswerRequest: () => _openComments(review),
                          );
                        },
                      ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 110, top: 12),
                  child: Column(
                    children: [
                      if (_isLoadingMore) ...[
                        const Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'AI recommendation engine loading top reviews...',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.lightTextSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ] else if (!_hasMorePages && visible.isNotEmpty) ...[
                        Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.5),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              '🎉 You\'ve reached the end of personalized recommendations!',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.lightTextSecondary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreatePost(initialType: PostType.review),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Review', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildTrendingSection() {
    final trendingItems = [
      {
        'title': 'Shams Mess',
        'rank': '#1 Trending in Messes 🔥',
        'category': 'Mess',
        'rating': 4.8,
        'activity': '340+ Student Taps Today',
        'tag': '#BudgetFriendly',
        'area': 'Zakir Hossain Road',
      },
      {
        'title': 'Kacchi Bhai GEC',
        'rank': '#2 Hot Food Spot ⚡',
        'category': 'Restaurant',
        'rating': 4.6,
        'activity': '410+ Student Reviews',
        'tag': '#CleanFood',
        'area': 'GEC Circle',
      },
      {
        'title': 'Xiaomi Redmi Buds 5',
        'rank': '#3 Trending Gadget 📈',
        'category': 'Gadget',
        'rating': 4.7,
        'activity': '210+ Student Taps',
        'tag': '#StudentDiscount',
        'area': 'Reazuddin Bazar',
      },
      {
        'title': 'Prabartak Girls Mess',
        'rank': '#4 Hot Accommodation 🌸',
        'category': 'Mess',
        'rating': 4.5,
        'activity': '190+ Student Views',
        'tag': '#GirlsMess',
        'area': 'Prabartak',
      },
    ];

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(colors: [Color(0xFFEF4444), Color(0xFFF59E0B)]),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.whatshot_rounded, color: Colors.white, size: 16),
                ),
                const SizedBox(width: 8),
                const Text(
                  'What\'s Trending Now',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: -0.3),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.error.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.bolt_rounded, size: 12, color: AppColors.error),
                      SizedBox(width: 2),
                      Text(
                        'LIVE CAMPUS',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppColors.error),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 124,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: trendingItems.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, i) {
                final item = trendingItems[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () {
                    setState(() {
                      _category = item['category'] as String;
                      _selectedTag = item['tag'] as String;
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Filtering feed for ${item['title']} (${item['tag']})')),
                    );
                  },
                  child: Container(
                    width: 220,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.35),
                        width: 1.2,
                      ),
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
                                item['rank'] as String,
                                style: const TextStyle(
                                  color: AppColors.star,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.star_rounded, color: AppColors.star, size: 12),
                                  const SizedBox(width: 2),
                                  Text(
                                    '${item['rating']}',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          item['title'] as String,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            const Icon(Icons.trending_up_rounded, size: 12, color: AppColors.primaryLight),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                item['activity'] as String,
                                style: const TextStyle(color: Colors.white70, fontSize: 10.5),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedTypeToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 2),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            _feedSegment('For You ✨'),
            _feedSegment('Reviews'),
            _feedSegment('Posts'),
            _feedSegment('Requests 🤝'),
          ],
        ),
      ),
    );
  }

  Widget _feedSegment(String label) {
    final selected = _feedType == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _feedType = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(12),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ]
                : [],
          ),
          child: Center(
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.lightTextSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: _categories.map((c) {
          final sel = _category == c;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(c),
              selected: sel,
              selectedColor: AppColors.primary,
              backgroundColor: Theme.of(context).colorScheme.surface,
              labelStyle: TextStyle(
                color: sel ? Colors.white : AppColors.lightTextPrimary,
                fontWeight: sel ? FontWeight.w700 : FontWeight.w500,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              onSelected: (_) => setState(() => _category = c),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildTagChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      child: Row(
        children: _popularTags.map((t) {
          final sel = _selectedTag == t;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              label: Text(t),
              selected: sel,
              selectedColor: AppColors.secondary,
              backgroundColor: Colors.white.withValues(alpha: 0.45),
              labelStyle: TextStyle(
                color: sel ? Colors.white : AppColors.secondary,
                fontWeight: sel ? FontWeight.bold : FontWeight.w600,
                fontSize: 11.5,
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              onSelected: (_) => setState(() => _selectedTag = t),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return GlassContainer(
      blur: 16,
      opacity: 0.2,
      borderRadius: BorderRadius.circular(24),
      padding: const EdgeInsets.all(32),
      margin: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          const Icon(Icons.saved_search_rounded, size: 56, color: AppColors.primary),
          const SizedBox(height: 16),
          Text('No matching results found', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text(
            'Try switching categories or clearing your tag filter ($_selectedTag).',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => setState(() {
              _selectedTag = '#All';
              _category = 'All';
            }),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Clear Filters'),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Row(
        children: [
          const AppLogo(size: AppLogoSize.small),
          const SizedBox(width: 10),
          ShaderMask(
            shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
            child: const Text('ReviewBox',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
          ),
          const Spacer(),
          _iconButton(
            context,
            Icons.search_rounded,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
          const SizedBox(width: 10),
          _iconButton(
            context,
            Icons.notifications_none_rounded,
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('No new notifications right now.')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _iconButton(BuildContext context, IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.55),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurface),
      ),
    );
  }
}

class _PostCard extends StatelessWidget {
  final _Review review;
  final String currentUserName;
  final bool isAdmin;
  final String? recommendationReason;
  final ValueChanged<String> onTagTap;
  final ValueChanged<FbReactionType> onReaction;
  final VoidCallback onDown, onComment, onShare, onDelete, onAnswerRequest;
  final Function(String newCaption, double newRating) onEdit;

  const _PostCard({
    required this.review,
    required this.currentUserName,
    required this.isAdmin,
    this.recommendationReason,
    required this.onTagTap,
    required this.onReaction,
    required this.onDown,
    required this.onComment,
    required this.onShare,
    required this.onEdit,
    required this.onDelete,
    required this.onAnswerRequest,
  });

  bool get isMyPost {
    if (review.name == 'You') return true;
    if (currentUserName.isEmpty) return false;
    return review.name.trim().toLowerCase() == currentUserName.trim().toLowerCase();
  }

  bool get canModify => isMyPost || isAdmin;

  void _showEditPostDialog(BuildContext context) {
    final captionCtrl = TextEditingController(text: review.caption);
    double editRating = review.rating;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(isAdmin && !isMyPost ? 'Edit Post (Admin Mode)' : 'Edit Post / Review'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (review.isReview) ...[
                    const Text('Rating', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 6),
                    Row(
                      children: List.generate(5, (i) {
                        return GestureDetector(
                          onTap: () => setDialogState(() => editRating = (i + 1).toDouble()),
                          child: Icon(
                            i < editRating ? Icons.star_rounded : Icons.star_border_rounded,
                            color: AppColors.star,
                            size: 28,
                          ),
                        );
                      }),
                    ),
                    const SizedBox(height: 14),
                  ],
                  const Text('Caption', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: captionCtrl,
                    maxLines: 4,
                    decoration: const InputDecoration(hintText: 'Edit your review text...'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (captionCtrl.text.trim().isNotEmpty) {
                      onEdit(captionCtrl.text.trim(), editRating);
                      Navigator.pop(context);
                    }
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDeletePost(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(isAdmin && !isMyPost ? 'Delete Post (Admin)?' : 'Delete Post?'),
          content: Text(
            isAdmin && !isMyPost
                ? 'As an Admin, are you sure you want to delete this user post? This action cannot be undone.'
                : 'Are you sure you want to delete your post/review? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                onDelete();
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catColor = AppColors.forCategory(review.category);

    return GlassContainer(
      blur: 14,
      opacity: review.isRequest ? 0.32 : 0.22,
      borderRadius: BorderRadius.circular(22),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AI Recommendation Reason Badge (Facebook/YouTube recommendation signal)
          if (recommendationReason != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.auto_awesome_rounded, size: 14, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      recommendationReason!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Friend Review Request Banner
          if (review.isRequest)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.secondary, AppColors.primary],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.mark_chat_unread_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                  const Text(
                    '🤝 FRIEND REVIEW REQUEST',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  if (review.targetItemName != null) ...[
                    const Spacer(),
                    Flexible(
                      child: Text(
                        'for ${review.targetItemName!}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ],
              ),
            ),

          // ── Header ──
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReviewerProfileScreen(
                          reviewerName: review.name,
                          avatarLetter: review.avatarLetter,
                          location: review.place,
                        ),
                      ),
                    );
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      review.avatarLetter,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ReviewerProfileScreen(
                            reviewerName: review.name,
                            avatarLetter: review.avatarLetter,
                            location: review.place,
                          ),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(review.name, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 2),
                        GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => MapViewScreen(
                                  initialLocation: review.location,
                                  selectedPlaceName: review.place,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              const Icon(Icons.location_on_rounded, size: 13, color: AppColors.primary),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  '${review.place} · ${review.timeAgo} · 📍 Map',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontSize: 12,
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: catColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(review.category,
                      style: TextStyle(color: catColor, fontWeight: FontWeight.w700, fontSize: 11)),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert_rounded, color: Colors.grey, size: 20),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditPostDialog(context);
                    } else if (value == 'delete') {
                      _confirmDeletePost(context);
                    } else if (value == 'report') {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Post reported to admins for review.')),
                      );
                    }
                  },
                  itemBuilder: (context) => [
                    if (canModify) ...[
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_outlined, size: 18),
                            const SizedBox(width: 8),
                            Text(isAdmin && !isMyPost ? 'Edit Post (Admin)' : 'Edit Post'),
                          ],
                        ),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                            const SizedBox(width: 8),
                            Text(
                              isAdmin && !isMyPost ? 'Delete Post (Admin)' : 'Delete Post',
                              style: const TextStyle(color: AppColors.error),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      const PopupMenuItem(
                        value: 'report',
                        child: Row(
                          children: [
                            Icon(Icons.flag_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Report Post'),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // ── Caption ──
          if (review.caption.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Text(review.caption, style: theme.textTheme.bodyLarge),
            ),

          // ── Tags List Chips ──
          if (review.tags.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: review.tags.map((t) {
                  return GestureDetector(
                    onTap: () => onTagTap(t),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.25)),
                      ),
                      child: Text(
                        t.startsWith('#') ? t : '#$t',
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          // ── Rating (if reviewed, not a plain post) ──
          if (review.rating > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
              child: Row(
                children: [
                  ...List.generate(5, (i) => Icon(
                      i < review.rating.round() ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.star, size: 18)),
                  const SizedBox(width: 6),
                  Text(review.rating.toString(), style: theme.textTheme.titleMedium),
                ],
              ),
            ),

          // ── Media (photo/video grid) ──
          if (review.mediaPaths.isNotEmpty) _buildMedia(context),

          const SizedBox(height: 4),

          // ── Reaction Summary Bar (Facebook Style) ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Row(
              children: [
                if (review.fbReaction != FbReactionType.none) ...[
                  Text(
                    FbReactionData.fromType(review.fbReaction)?.emoji ?? '👍',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  '${review.up} helpful',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (review.down > 0) ...[
                  Text(
                    ' · ${review.down} unhelpful',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                  ),
                ],
                const Spacer(),
                Text(
                  '${review.comments.length} comments',
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
                ),
              ],
            ),
          ),

          const Divider(height: 1, indent: 14, endIndent: 14),

          // ── Interactive Action Bar (Facebook Style Reaction Picker, Comment, Share) ──
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: FbReactionButton(
                    currentReaction: review.fbReaction,
                    reactionCount: review.up,
                    onReactionSelected: onReaction,
                  ),
                ),
                Expanded(
                  child: _ActionBtn(
                    icon: review.isRequest ? Icons.rate_review_rounded : Icons.chat_bubble_outline_rounded,
                    label: review.isRequest ? 'Answer Request' : 'Comment',
                    color: review.isRequest ? AppColors.primary : null,
                    onTap: review.isRequest ? onAnswerRequest : onComment,
                  ),
                ),
                Expanded(
                  child: _ActionBtn(
                    icon: Icons.share_outlined,
                    label: 'Share',
                    onTap: onShare,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMedia(BuildContext context) {
    final paths = review.mediaPaths;
    if (paths.isEmpty) return const SizedBox.shrink();

    if (paths.length == 1) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ClipRRect(
          child: Image.file(
            File(paths.first),
            height: 220,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        height: 180,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          itemCount: paths.length,
          separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(paths[i]),
              width: 220,
              height: 180,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;
  final VoidCallback onTap;

  const _ActionBtn({
    required this.icon,
    required this.label,
    this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final defaultColor = Theme.of(context).textTheme.bodyMedium?.color ?? Colors.grey;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color ?? defaultColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: color ?? defaultColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
