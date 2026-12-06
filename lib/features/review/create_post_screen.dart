import 'dart:io';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/cloud_storage_service.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/google_camera_screen.dart';
import '../../shared/widgets/tailwind_rating_meter.dart';

enum PostType { review, post, request }

class PostResult {
  final String caption;
  final String category;
  final List<String> tags;
  final List<String> mediaPaths;
  final bool isReview;
  final bool isRequest;
  final String? targetItemName;
  final double rating;

  PostResult({
    required this.caption,
    required this.category,
    this.tags = const [],
    required this.mediaPaths,
    required this.isReview,
    this.isRequest = false,
    this.targetItemName,
    required this.rating,
  });
}

class CreatePostScreen extends StatefulWidget {
  final PostType initialType;
  const CreatePostScreen({super.key, this.initialType = PostType.review});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _captionCtrl = TextEditingController();
  final _targetItemCtrl = TextEditingController();
  final _customTagCtrl = TextEditingController();

  late PostType _postType;
  final List<String> _mediaPaths = [];
  String _category = 'Mess';
  int _rating = 0;
  bool _picking = false;

  final Set<String> _selectedTags = {};

  static const _categories = [
    'Mess',
    'Restaurant',
    'Gadget',
    'Accommodation',
    'Services',
  ];

  static const _popularTags = [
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

  @override
  void initState() {
    super.initState();
    _postType = widget.initialType;
  }

  @override
  void dispose() {
    _captionCtrl.dispose();
    _targetItemCtrl.dispose();
    _customTagCtrl.dispose();
    super.dispose();
  }

  bool _isVideo(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.mkv');
  }

  Future<void> _pickMedia() async {
    setState(() => _picking = true);
    final String? imagePath = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const GoogleCameraScreen()),
    );

    if (!mounted) return;
    if (imagePath != null && imagePath.isNotEmpty) {
      setState(() {
        _mediaPaths.add(imagePath);
      });
    }
    if (mounted) setState(() => _picking = false);
  }

  void _removeMedia(int index) {
    setState(() => _mediaPaths.removeAt(index));
  }

  void _addCustomTag() {
    String text = _customTagCtrl.text.trim();
    if (text.isEmpty) return;
    if (!text.startsWith('#')) text = '#$text';
    setState(() {
      _selectedTags.add(text);
      _customTagCtrl.clear();
    });
  }

  Future<void> _submit() async {
    if (_captionCtrl.text.trim().isEmpty && _mediaPaths.isEmpty && _postType != PostType.request) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something or add a photo/video.')),
      );
      return;
    }
    if (_postType == PostType.review && _rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tap stars to give a rating.')),
      );
      return;
    }
    if (_postType == PostType.request && _targetItemCtrl.text.trim().isEmpty && _captionCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please specify what service/product you are asking about.')),
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(context);
    final tagsList = _selectedTags.toList();

    // Upload selected media files to Cloud Storage
    List<String> uploadedCloudUrls = _mediaPaths;
    if (_mediaPaths.isNotEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Uploading media files to Cloud Storage...')),
      );
      uploadedCloudUrls = await CloudStorageService.uploadMultipleMedia(
        localPaths: _mediaPaths,
        folderName: 'review_attachments',
      );
    }

    if (!mounted) return;

    Navigator.pop(
      context,
      PostResult(
        caption: _captionCtrl.text.trim(),
        category: _category,
        tags: tagsList,
        mediaPaths: uploadedCloudUrls,
        isReview: _postType == PostType.review,
        isRequest: _postType == PostType.request,
        targetItemName: _targetItemCtrl.text.trim().isNotEmpty ? _targetItemCtrl.text.trim() : null,
        rating: _postType == PostType.review ? _rating.toDouble() : 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _postType == PostType.review
              ? 'New Review'
              : _postType == PostType.request
                  ? 'Ask Friends for Review 🤝'
                  : 'New Post',
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: TextButton(
              onPressed: _submit,
              child: const Text('Post', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildTypeToggle(theme),
            const SizedBox(height: 18),

            if (_postType == PostType.request) ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.live_help_rounded, color: AppColors.primary, size: 24),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Ask your friends & campus community for honest feedback on a mess, restaurant, or service!',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              Text('What are you asking about?', style: theme.textTheme.titleMedium),
              const SizedBox(height: 6),
              TextField(
                controller: _targetItemCtrl,
                decoration: const InputDecoration(
                  hintText: 'e.g. Shams Mess, Kacchi Bhai, Xiaomi Buds 5...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 16),
            ],

            Row(
              children: [
                const CircleAvatar(
                  radius: 22,
                  backgroundColor: AppColors.primary,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('You', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      _buildCategoryDropdown(theme),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_postType == PostType.review) ...[
              Text('Your rating', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _buildStarPicker(),
              const SizedBox(height: 18),
            ],

            TextField(
              controller: _captionCtrl,
              maxLines: 4,
              minLines: 3,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: _postType == PostType.review
                    ? "What's your honest review?"
                    : _postType == PostType.request
                        ? "Ask your question (e.g. Anyone tried their food? How is the wifi?)"
                        : "What's on your mind?",
              ),
            ),
            const SizedBox(height: 14),

            // TAGGING & HASHTAG SYSTEM SECTION
            Text('Tags & Topics', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _popularTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return ChoiceChip(
                  label: Text(tag),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  backgroundColor: theme.colorScheme.surface,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : AppColors.lightTextPrimary,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    fontSize: 12,
                  ),
                  onSelected: (val) {
                    setState(() {
                      if (val) {
                        _selectedTags.add(tag);
                      } else {
                        _selectedTags.remove(tag);
                      }
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customTagCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Add custom hashtag (e.g. #LowRent)',
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                    onSubmitted: (_) => _addCustomTag(),
                  ),
                ),
                const SizedBox(width: 8),
                OutlinedButton(
                  onPressed: _addCustomTag,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  ),
                  child: const Text('Add Tag'),
                ),
              ],
            ),

            const SizedBox(height: 16),
            if (_mediaPaths.isNotEmpty) _buildMediaGrid(theme),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _picking ? null : _pickMedia,
              icon: _picking
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_picking ? 'Opening picker...' : 'Add photo / video'),
            ),
            const SizedBox(height: 28),
            CustomButton(
              label: _postType == PostType.review
                  ? 'Share Review'
                  : _postType == PostType.request
                      ? 'Ask Friends Now 🤝'
                      : 'Share Post',
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeToggle(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        children: [
          _toggleSegment(
            theme,
            label: 'Review ⭐',
            selected: _postType == PostType.review,
            onTap: () => setState(() => _postType = PostType.review),
          ),
          _toggleSegment(
            theme,
            label: 'Post 📝',
            selected: _postType == PostType.post,
            onTap: () => setState(() => _postType = PostType.post),
          ),
          _toggleSegment(
            theme,
            label: 'Ask Friends 🤝',
            selected: _postType == PostType.request,
            onTap: () => setState(() => _postType = PostType.request),
          ),
        ],
      ),
    );
  }

  Widget _toggleSegment(
    ThemeData theme, {
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: selected ? AppColors.primaryGradient : null,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : theme.textTheme.bodyMedium?.color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStarPicker() {
    return TailwindStarPicker(
      rating: _rating.toDouble(),
      onChanged: (val) => setState(() => _rating = val.round()),
    );
  }

  Widget _buildCategoryDropdown(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.forCategory(_category).withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: DropdownButton<String>(
        value: _category,
        underline: const SizedBox(),
        isDense: true,
        icon: const Icon(Icons.arrow_drop_down_rounded),
        style: TextStyle(
          color: AppColors.forCategory(_category),
          fontWeight: FontWeight.w700,
          fontSize: 13,
        ),
        items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
        onChanged: (v) => setState(() => _category = v ?? _category),
      ),
    );
  }

  Widget _buildMediaGrid(ThemeData theme) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _mediaPaths.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemBuilder: (context, i) {
        final path = _mediaPaths[i];
        final isVideo = _isVideo(path);
        return Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: isVideo
                  ? Container(
                      color: Colors.black87,
                      child: const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 34),
                    )
                  : Image.file(File(path), fit: BoxFit.cover),
            ),
            Positioned(
              top: 4,
              right: 4,
              child: GestureDetector(
                onTap: () => _removeMedia(i),
                child: Container(
                  padding: const EdgeInsets.all(3),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
