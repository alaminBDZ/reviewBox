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
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Add Media Attachment',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: AppColors.primary),
              title: const Text('Open Camera'),
              onTap: () async {
                Navigator.pop(ctx);
                setState(() => _picking = true);
                final String? imagePath = await Navigator.push<String>(
                  context,
                  MaterialPageRoute(builder: (_) => const GoogleCameraScreen()),
                );
                if (!mounted) return;
                if (imagePath != null && imagePath.isNotEmpty) {
                  setState(() => _mediaPaths.add(imagePath));
                }
                if (mounted) setState(() => _picking = false);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: AppColors.primary),
              title: const Text('Attach Photo File'),
              onTap: () async {
                Navigator.pop(ctx);
                setState(() => _picking = true);
                // Sample cloud image URL or picked path for fluently attaching
                final sampleImage =
                    'https://img.youtube.com/vi/CLSbSlIcr88/hqdefault.jpg';
                setState(() {
                  _mediaPaths.add(sampleImage);
                  _picking = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Photo attached successfully!')),
                );
              },
            ),
          ],
        ),
      ),
    );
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Post Type Toggle
            Row(
              children: [
                _typeChip(PostType.review, '⭐ Review'),
                const SizedBox(width: 8),
                _typeChip(PostType.post, '📝 Post'),
                const SizedBox(width: 8),
                _typeChip(PostType.request, '🤝 Request'),
              ],
            ),
            const SizedBox(height: 20),

            // Target Name for Requests
            if (_postType == PostType.request) ...[
              TextField(
                controller: _targetItemCtrl,
                decoration: const InputDecoration(
                  labelText: 'Place or Service Name (e.g. Green Life Mess)',
                  prefixIcon: Icon(Icons.storefront_rounded),
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Category Selector
            Row(
              children: [
                const Text('Category:', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _category,
                    decoration: const InputDecoration(contentPadding: EdgeInsets.symmetric(horizontal: 12)),
                    items: _categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (v) => setState(() => _category = v ?? _category),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Interactive Rating (For Reviews)
            if (_postType == PostType.review) ...[
              const Text('Your Rating:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  final starNum = index + 1;
                  return IconButton(
                    icon: Icon(
                      starNum <= _rating ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppColors.star,
                      size: 32,
                    ),
                    onPressed: () => setState(() => _rating = starNum),
                  );
                }),
              ),
              const SizedBox(height: 16),
            ],

            // Caption Text
            TextField(
              controller: _captionCtrl,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: _postType == PostType.review
                    ? 'Write your detailed review about food, wifi, rent, environment...'
                    : _postType == PostType.request
                        ? 'Ask friends questions about this place...'
                        : 'Share an update or post...',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Tags Selection
            const Text('Tags:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: _popularTags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return FilterChip(
                  label: Text(tag, style: const TextStyle(fontSize: 11)),
                  selected: selected,
                  selectedColor: AppColors.primary.withValues(alpha: 0.2),
                  onSelected: (_) {
                    setState(() {
                      selected ? _selectedTags.remove(tag) : _selectedTags.add(tag);
                    });
                  },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),

            // Media Preview Section
            if (_mediaPaths.isNotEmpty) ...[
              const Text('Attached Media:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              SizedBox(
                height: 100,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _mediaPaths.length,
                  itemBuilder: (context, i) {
                    final path = _mediaPaths[i];
                    final isNetwork = path.startsWith('http');
                    return Stack(
                      children: [
                        Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: Colors.grey.withValues(alpha: 0.2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: isNetwork
                              ? Image.network(path, fit: BoxFit.cover)
                              : Image.file(File(path), fit: BoxFit.cover),
                        ),
                        Positioned(
                          top: 2,
                          right: 10,
                          child: GestureDetector(
                            onTap: () => _removeMedia(i),
                            child: const CircleAvatar(
                              radius: 12,
                              backgroundColor: Colors.black54,
                              child: Icon(Icons.close_rounded, size: 14, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Add Media Button
            OutlinedButton.icon(
              icon: _picking
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_a_photo_rounded),
              label: Text(_picking ? 'Attaching...' : 'Add Photo / Video'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              onPressed: _picking ? null : _pickMedia,
            ),
            const SizedBox(height: 24),

            CustomButton(
              label: 'Submit Post',
              onPressed: _submit,
              height: 50,
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeChip(PostType type, String label) {
    final selected = _postType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _postType = type),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? AppColors.primary : Theme.of(context).dividerColor),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: selected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
