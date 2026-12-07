import 'dart:io';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/recommendation_service.dart';
import '../../core/services/session_service.dart';
import '../../shared/widgets/ai_assistant_dialog.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/fb_reaction_picker.dart';
import '../profile/reviewer_profile_screen.dart';
import '../review/create_post_screen.dart';
import '../review/widgets/comment_sheet.dart';
import '../review/widgets/share_sheet.dart';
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

  // Collapsible Filters State
  bool _isFiltersExpanded = false;

  // Clean dynamic reviews list (populated by real user posts)
  final List<_Review> _reviews = [];

  final ScrollController _scrollController = ScrollController();
  bool _isLoadingMore = false;
  final bool _hasMorePages = false;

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
    setState(() => _isLoadingMore = true);
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() => _isLoadingMore = false);
  }

  Future<void> _handleRefresh() async {
    await _loadUserPermissions();
    await Future.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Feed updated'),
        duration: Duration(seconds: 1),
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
  }

  void _editPost(_Review r, String newCaption, double newRating) {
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post updated successfully!')),
    );
  }

  void _deletePost(_Review r) {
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Post deleted successfully!')),
    );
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

    final String authorName =
        _currentUserName.isNotEmpty ? _currentUserName : 'You';
    final String initialLetter =
        authorName.isNotEmpty ? authorName[0].toUpperCase() : 'Y';

    setState(() {
      _reviews.insert(
        0,
        _Review(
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
        ),
      );
    });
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
              _buildCollapsibleFiltersBar(theme),
              Expanded(
                child: reviewsToDisplay.isEmpty
                    ? _buildEmptyState(theme)
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                        itemCount: reviewsToDisplay.length + (_isLoadingMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index == reviewsToDisplay.length) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 16),
                              child: Center(
                                child: SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                              ),
                            );
                          }
                          return _buildReviewCard(theme, reviewsToDisplay[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const AppLogo(size: AppLogoSize.small),
          const SizedBox(width: 8),
          const Text(
            'Home Feed',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: -0.5,
            ),
          ),
          const Spacer(),
          // Ask AI Header Chip Button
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
            icon: const Icon(Icons.search_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
    );
  }

  /// Collapsible Categories & Hashtags Filter Bar
  Widget _buildCollapsibleFiltersBar(ThemeData theme) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Collapsed Bar Header with Expand Toggle Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.tune_rounded, size: 18, color: AppColors.primary),
                const SizedBox(width: 6),
                Text(
                  'Filters: $_category ${_selectedTag != '#All' ? '• $_selectedTag' : ''}',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                GestureDetector(
                  onTap: () =>
                      setState(() => _isFiltersExpanded = !_isFiltersExpanded),
                  child: Row(
                    children: [
                      Text(
                        _isFiltersExpanded ? 'Collapse' : 'Expand',
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Icon(
                        _isFiltersExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Expanded Filters Section (Categories & Hashtags)
          if (_isFiltersExpanded) ...[
            const Divider(height: 1),
            const SizedBox(height: 8),
            // Category Chips Row
            SizedBox(
              height: 36,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _categories.length,
                itemBuilder: (context, i) {
                  final cat = _categories[i];
                  final selected = _category == cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: ChoiceChip(
                      label: Text(cat, style: const TextStyle(fontSize: 11)),
                      selected: selected,
                      showCheckmark: false,
                      selectedColor: AppColors.primary,
                      labelStyle: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: selected ? Colors.white : null,
                      ),
                      onSelected: (_) => setState(() => _category = cat),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            // Popular Hashtag Chips Row
            SizedBox(
              height: 34,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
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
            const SizedBox(height: 10),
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
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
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
          // Header Row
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
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.forCategory(r.category)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    r.category,
                    style: TextStyle(
                      fontSize: 10,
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

          // Rating Bar (If Review)
          if (r.isReview && r.rating > 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              child: Row(
                children: [
                  ...List.generate(5, (index) {
                    return Icon(
                      index < r.rating.floor()
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.star,
                      size: 16,
                    );
                  }),
                  const SizedBox(width: 6),
                  Text('${r.rating}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 12)),
                ],
              ),
            ),

          // Caption Text
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
            child: Text(r.caption,
                style: const TextStyle(fontSize: 13, height: 1.4)),
          ),

          // Media Attachments
          if (r.mediaPaths.isNotEmpty)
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

          const Divider(height: 16),

          // Actions Row (Reaction, Comment, Share)
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 0, 10, 8),
            child: Row(
              children: [
                FbReactionButton(
                  currentReaction: r.fbReaction,
                  reactionCount: r.up,
                  onReactionSelected: (type) => _onReactionSelected(r, type),
                ),
                const Spacer(),
                TextButton.icon(
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18),
                  label: Text('${r.comments.length}',
                      style: const TextStyle(fontSize: 12)),
                  onPressed: () => _openComments(r),
                ),
                TextButton.icon(
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('Share', style: TextStyle(fontSize: 12)),
                  onPressed: () => _openShare(r),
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
