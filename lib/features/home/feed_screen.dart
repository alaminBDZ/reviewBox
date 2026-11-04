import 'dart:io';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/background.dart';
import '../../shared/widgets/fb_reaction_picker.dart';
import '../../shared/widgets/glass_container.dart';
import '../profile/reviewer_profile_screen.dart';
import '../review/create_post_screen.dart';
import '../review/widgets/comment_sheet.dart';
import '../review/widgets/share_sheet.dart';
import 'map_view_screen.dart';

enum _VoteState { none, up, down }

class _Review {
  final String name, place, category, avatarLetter, timeAgo;
  String caption;
  double rating;
  final bool isReview; // true = Review (rating shown), false = plain Post
  final List<String> mediaPaths;
  final LatLng location;
  int up, down;
  _VoteState vote;
  FbReactionType fbReaction;
  final List<Comment> comments;

  _Review({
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
    this.mediaPaths = const [],
    _VoteState? vote,
    FbReactionType? fbReaction,
    List<Comment>? comments,
  })  : location = location ?? const LatLng(22.4716, 91.7877),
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
  static const _categories = ['All', 'Mess', 'Restaurant', 'Gadget'];

  final List<_Review> _reviews = [
    _Review(
      name: 'Tanvir Ahmed',
      avatarLetter: 'T',
      timeAgo: '2h',
      place: 'Nasirabad, Chattogram',
      category: 'Mess',
      caption:
      'Nasirabad Boys Mess is honestly the best find near campus. Clean rooms, home-style bhorta and daily fish curry. Owner is very cooperative with rent too 🙌',
      rating: 4.4,
      up: 132,
      down: 8,
      comments: [
        Comment(name: 'Rafiul', text: 'Wifi could be a bit faster though.', time: '1h'),
      ],
    ),
    _Review(
      name: 'Mim Chowdhury',
      avatarLetter: 'M',
      timeAgo: '4h',
      place: 'GEC Circle, Chattogram',
      category: 'Restaurant',
      caption:
      'Kacchi Bhai never disappoints 😍 Best mutton kacchi near GEC. Portion size is generous, gets crowded on Fridays though.',
      rating: 4.6,
      up: 214,
      down: 19,
      comments: [
        Comment(name: 'Mim', text: 'Their borhani is also amazing!', time: '3h'),
      ],
    ),
    _Review(
      name: 'Shanto Barua',
      avatarLetter: 'S',
      timeAgo: '6h',
      place: 'Reazuddin Bazar, Chattogram',
      category: 'Gadget',
      caption:
      'Xiaomi Redmi Buds 5 review after 2 weeks: great bass, 30hr battery. BT range drops after 8 meters though.',
      rating: 4.0,
      up: 87,
      down: 14,
    ),
    _Review(
      name: 'Nusrat Jahan',
      avatarLetter: 'N',
      timeAgo: '1d',
      place: 'Prabartak, Chattogram',
      category: 'Mess',
      caption:
      'Prabartak Girls Mess — safe environment, CCTV at entrance, food quality above average for the price 💯',
      rating: 4.5,
      up: 143,
      down: 5,
      comments: [
        Comment(name: 'Nusrat', text: 'Been here 1 year, highly recommend!', time: '20h'),
      ],
    ),
    _Review(
      name: 'Rafiul Islam',
      avatarLetter: 'R',
      timeAgo: '3h',
      place: 'Chawkbazar, Chattogram',
      category: 'Mess',
      caption:
      'Anyone know a good mess near Chawkbazar for a single student? Budget around 4500 tk 🙏',
      rating: 0,
      up: 22,
      down: 1,
      isReview: false,
    ),
    _Review(
      name: 'Farhan Kabir',
      avatarLetter: 'F',
      timeAgo: '8h',
      place: 'GEC Circle, Chattogram',
      category: 'Gadget',
      caption:
      'Just picked up my new phone from Reazuddin Bazar 📱 Full review coming soon!',
      rating: 0,
      up: 45,
      down: 2,
      isReview: false,
    ),
  ];

  static final List<_Review> _page2Reviews = [
    _Review(
      name: 'Adnan Sami',
      avatarLetter: 'A',
      timeAgo: '1d ago',
      place: '2 No. Gate, Chattogram',
      category: 'Restaurant',
      caption: 'Al-Hera Restaurant has really affordable lunch packages for students. Rice + Fish Curry for 90 tk!',
      rating: 4.2,
      up: 98,
      down: 6,
    ),
    _Review(
      name: 'Sadia Islam',
      avatarLetter: 'S',
      timeAgo: '2d ago',
      place: 'Halishahar, Chattogram',
      category: 'Gadget',
      caption: 'Anker Soundcore Motion 300 bluetooth speaker review: crystal clear treble and sturdy build.',
      rating: 4.8,
      up: 156,
      down: 3,
    ),
    _Review(
      name: 'Mahir Faiyaz',
      avatarLetter: 'M',
      timeAgo: '2d ago',
      place: 'CU Station, Chattogram',
      category: 'Mess',
      caption: 'Shuttle Train time friendly mess near station. Walking distance 3 minutes!',
      rating: 4.1,
      up: 64,
      down: 4,
    ),
  ];

  static final List<_Review> _page3Reviews = [
    _Review(
      name: 'Zubayer Hossain',
      avatarLetter: 'Z',
      timeAgo: '3d ago',
      place: 'Agrabad, Chattogram',
      category: 'Gadget',
      caption: 'Baseus 65W GaN Charger — charges my laptop and phone simultaneously without heating up.',
      rating: 4.7,
      up: 180,
      down: 9,
    ),
    _Review(
      name: 'Tasmia Rahman',
      avatarLetter: 'T',
      timeAgo: '3d ago',
      place: 'Zakir Hossain Road, Chattogram',
      category: 'Mess',
      caption: 'Green Life Mess review: Very spacious balcony and high speed WiFi included in monthly package.',
      rating: 4.3,
      up: 112,
      down: 7,
    ),
  ];

  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  final int _maxPages = 3;
  bool _isLoadingMore = false;
  bool _hasMorePages = true;

  String _feedType = 'Review'; // 'Review' or 'Post'
  String _category = 'All';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200 &&
        !_isLoadingMore &&
        _hasMorePages) {
      _loadNextPage();
    }
  }

  Future<void> _loadNextPage() async {
    if (_isLoadingMore || !_hasMorePages) return;
    setState(() => _isLoadingMore = true);

    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;

    setState(() {
      _currentPage++;
      if (_currentPage == 2) {
        _reviews.addAll(_page2Reviews);
      } else if (_currentPage == 3) {
        _reviews.addAll(_page3Reviews);
        _hasMorePages = false;
      }
      _isLoadingMore = false;
    });
  }

  void _onReactionSelected(_Review r, FbReactionType type) {
    setState(() {
      // 1. If user previously disliked (downvoted), clear the dislike
      if (r.vote == _VoteState.down) {
        if (r.down > 0) r.down--;
        r.vote = _VoteState.none;
      }

      // 2. If user taps the exact same reaction they already have -> toggle off
      if (r.fbReaction == type) {
        r.fbReaction = FbReactionType.none;
        r.vote = _VoteState.none;
        if (r.up > 0) r.up--;
      } else {
        // 3. If user is adding a reaction for the first time -> increment up count
        if (r.fbReaction == FbReactionType.none) {
          r.up++;
        }
        r.fbReaction = type;
        r.vote = _VoteState.up;
      }
    });
  }

  void _editPost(_Review r, String newCaption, double newRating) {
    setState(() {
      r.caption = newCaption;
      r.rating = newRating;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post updated successfully!')),
    );
  }

  void _deletePost(_Review r) {
    setState(() {
      _reviews.removeWhere((item) => item == r);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post deleted successfully!')),
    );
  }

  void _toggleDown(_Review r) {
    setState(() {
      // 1. If user currently has an upvote/reaction, clear it
      if (r.fbReaction != FbReactionType.none || r.vote == _VoteState.up) {
        if (r.up > 0) r.up--;
        r.fbReaction = FbReactionType.none;
      }

      // 2. Toggle downvote state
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
    showCommentSheet(context, reviewTitle: r.name, initialComments: r.comments);
  }

  void _openShare(_Review r) {
    showShareSheet(context, title: r.name);
  }

  Future<void> _openCreatePost() async {
    final result = await Navigator.push<PostResult>(
      context,
      MaterialPageRoute(builder: (_) => const CreatePostScreen()),
    );
    if (result == null) return;

    setState(() {
      _reviews.insert(
        0,
        _Review(
          name: 'You',
          avatarLetter: 'Y',
          timeAgo: 'Just now',
          place: 'Chattogram',
          category: result.category,
          caption: result.caption,
          rating: result.rating,
          isReview: result.isReview,
          up: 0,
          down: 0,
          mediaPaths: result.mediaPaths,
        ),
      );
      // New review/post should show up regardless of current feed-type filter.
      _feedType = result.isReview ? 'Review' : 'Post';
    });
  }

  @override
  Widget build(BuildContext context) {
    final byType = _reviews.where((r) => r.isReview == (_feedType == 'Review')).toList();
    final visible = _category == 'All'
        ? byType
        : byType.where((r) => r.category == _category).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: PremiumBackground(
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: SizedBox(height: MediaQuery.of(context).padding.top)),
            const SliverToBoxAdapter(child: _TopBar()),
            SliverToBoxAdapter(child: _buildFeedTypeToggle()),
            SliverToBoxAdapter(child: _buildChips()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              sliver: visible.isEmpty
                  ? SliverToBoxAdapter(child: _buildEmptyState())
                  : SliverList.separated(
                itemCount: visible.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (_, i) {
                  final review = visible[i];
                  return _PostCard(
                    review: review,
                    onReaction: (type) => _onReactionSelected(review, type),
                    onDown: () => _toggleDown(review),
                    onComment: () => _openComments(review),
                    onShare: () => _openShare(review),
                    onEdit: (caption, rating) => _editPost(review, caption, rating),
                    onDelete: () => _deletePost(review),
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
                                strokeWidth: 2,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Loading page...',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else if (_hasMorePages) ...[
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: _loadNextPage,
                          icon: const Icon(Icons.arrow_downward_rounded, size: 18),
                          label: Text('Load Page ${_currentPage + 1} of $_maxPages'),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.primary.withOpacity(0.5)),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          ),
                        ),
                      ),
                    ] else ...[
                      Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'You\'ve viewed all pages (Page $_currentPage of $_maxPages)',
                            style: const TextStyle(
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePost,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Review', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildFeedTypeToggle() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.55),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            _feedSegment('Review', Icons.rate_review_rounded),
            _feedSegment('Post', Icons.dynamic_feed_rounded),
          ],
        ),
      ),
    );
  }

  Widget _feedSegment(String label, IconData icon) {
    final selected = _feedType == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _feedType = label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(13),
            boxShadow: selected
                ? [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ]
                : [],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 17, color: selected ? Colors.white : AppColors.lightTextSecondary),
              const SizedBox(width: 6),
              Text(
                label == 'Review' ? 'Reviews' : 'Posts',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : AppColors.lightTextSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Icon(
            _feedType == 'Review' ? Icons.rate_review_outlined : Icons.dynamic_feed_outlined,
            size: 48,
            color: AppColors.lightTextSecondary,
          ),
          const SizedBox(height: 12),
          Text(
            _feedType == 'Review' ? 'No reviews in this category yet.' : 'No posts in this category yet.',
            style: const TextStyle(color: AppColors.lightTextSecondary, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildChips() {
    return SizedBox(
      height: 58,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
        scrollDirection: Axis.horizontal,
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (_, i) {
          final c = _categories[i];
          final selected = c == _category;
          final color = c == 'All' ? AppColors.primary : AppColors.forCategory(c);
          return ChoiceChip(
            label: Text(c),
            selected: selected,
            showCheckmark: false,
            selectedColor: color,
            backgroundColor: Colors.white.withOpacity(0.6),
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : null,
            ),
            onSelected: (_) => setState(() => _category = c),
          );
        },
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
          ShaderMask(
            shaderCallback: (bounds) => AppColors.primaryGradient.createShader(bounds),
            child: const Text('ReviewBox',
                style: TextStyle(
                    fontSize: 26, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
          ),
          const Spacer(),
          _iconButton(Icons.search_rounded),
          const SizedBox(width: 10),
          _iconButton(Icons.notifications_none_rounded),
        ],
      ),
    );
  }

  Widget _iconButton(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.55),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, size: 20, color: AppColors.lightTextPrimary),
    );
  }
}

class _PostCard extends StatelessWidget {
  final _Review review;
  final ValueChanged<FbReactionType> onReaction;
  final VoidCallback onDown, onComment, onShare, onDelete;
  final Function(String newCaption, double newRating) onEdit;

  const _PostCard({
    required this.review,
    required this.onReaction,
    required this.onDown,
    required this.onComment,
    required this.onShare,
    required this.onEdit,
    required this.onDelete,
  });

  void _showEditPostDialog(BuildContext context) {
    final captionCtrl = TextEditingController(text: review.caption);
    double editRating = review.rating;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Post / Review'),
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
          title: const Text('Delete Post?'),
          content: const Text('Are you sure you want to delete this post/review? This action cannot be undone.'),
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

  bool _isVideo(String path) {
    final l = path.toLowerCase();
    return l.endsWith('.mp4') || l.endsWith('.mov') || l.endsWith('.mkv');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final catColor = AppColors.forCategory(review.category);

    return GlassContainer(
      blur: 18,
      opacity: 0.72,
      borderRadius: BorderRadius.circular(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header: avatar, name, place, category badge ──
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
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
                    color: catColor.withOpacity(0.14),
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
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 18),
                          SizedBox(width: 8),
                          Text('Edit Post'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.error),
                          SizedBox(width: 8),
                          Text('Delete Post', style: TextStyle(color: AppColors.error)),
                        ],
                      ),
                    ),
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                FbReactionSummary(
                  activeTypes: review.fbReaction != FbReactionType.none
                      ? [review.fbReaction, FbReactionType.like, FbReactionType.love]
                      : const [FbReactionType.like, FbReactionType.love, FbReactionType.helpful],
                  totalCount: review.up,
                ),
                GestureDetector(
                  onTap: onComment,
                  child: Text(
                    '${review.comments.length} comments',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: theme.dividerColor),

          // ── Action Bar: FB Reaction Button, Dislike, Comment, Share ──
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                FbReactionButton(
                  currentReaction: review.fbReaction,
                  reactionCount: 0,
                  onReactionSelected: onReaction,
                ),
                _barAction(
                  context,
                  icon: review.vote == _VoteState.down
                      ? Icons.thumb_down_alt_rounded
                      : Icons.thumb_down_alt_outlined,
                  label: '${review.down}',
                  color: review.vote == _VoteState.down ? AppColors.downvote : null,
                  onTap: onDown,
                ),
                _barAction(
                  context,
                  icon: Icons.mode_comment_outlined,
                  label: 'Comment',
                  onTap: onComment,
                ),
                _barAction(
                  context,
                  icon: Icons.share_outlined,
                  label: 'Share',
                  onTap: onShare,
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

    if (paths.length == 1) {
      return _mediaTile(paths.first, height: 260);
    }

    return SizedBox(
      height: 200,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        itemCount: paths.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) => SizedBox(
          width: 160,
          child: _mediaTile(paths[i], height: 200),
        ),
      ),
    );
  }

  Widget _mediaTile(String path, {required double height}) {
    final isVid = _isVideo(path);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: isVid
            ? Container(
          color: Colors.black87,
          alignment: Alignment.center,
          child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 44),
        )
            : Image.file(File(path), fit: BoxFit.cover),
      ),
    );
  }

  Widget _barAction(
      BuildContext context, {
        required IconData icon,
        required String label,
        Color? color,
        required VoidCallback onTap,
      }) {
    final theme = Theme.of(context);
    final c = color ?? theme.textTheme.bodyMedium?.color ?? Colors.grey;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: c),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}