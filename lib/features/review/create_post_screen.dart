import 'dart:io';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/custom_button.dart';

class PostResult {
  final String caption;
  final String category;
  final List<String> mediaPaths; // image or video file paths
  final bool isReview;
  final double rating; // only meaningful when isReview == true

  PostResult({
    required this.caption,
    required this.category,
    required this.mediaPaths,
    required this.isReview,
    required this.rating,
  });
}

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends State<CreatePostScreen> {
  final _captionCtrl = TextEditingController();
  final List<String> _mediaPaths = [];
  String _category = 'Mess';
  bool _isReview = true; // true = Review (with rating), false = plain Post
  int _rating = 0;
  bool _picking = false;

  static const _categories = ['Mess', 'Restaurant', 'Gadget'];

  @override
  void dispose() {
    _captionCtrl.dispose();
    super.dispose();
  }

  bool _isVideo(String path) {
    final lower = path.toLowerCase();
    return lower.endsWith('.mp4') || lower.endsWith('.mov') || lower.endsWith('.mkv');
  }

  Future<void> _pickMedia() async {
    setState(() => _picking = true);
    try {
      // File picker removed due to build conflicts.
      // This is now a placeholder to allow the app to compile.
      await Future.delayed(const Duration(milliseconds: 500));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Media upload will be available in the next version.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open file picker: $e')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  void _removeMedia(int index) {
    setState(() => _mediaPaths.removeAt(index));
  }

  void _submit() {
    if (_captionCtrl.text.trim().isEmpty && _mediaPaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Write something or add a photo/video.')),
      );
      return;
    }
    if (_isReview && _rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tap stars to give a rating.')),
      );
      return;
    }

    Navigator.pop(
      context,
      PostResult(
        caption: _captionCtrl.text.trim(),
        category: _category,
        mediaPaths: _mediaPaths,
        isReview: _isReview,
        rating: _isReview ? _rating.toDouble() : 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isReview ? 'New Review' : 'New Post'),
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

            if (_isReview) ...[
              Text('Your rating', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              _buildStarPicker(),
              const SizedBox(height: 18),
            ],

            TextField(
              controller: _captionCtrl,
              maxLines: 5,
              minLines: 3,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: _isReview
                    ? "What's your honest review?"
                    : "What's on your mind?",
              ),
            ),
            const SizedBox(height: 10),
            if (_mediaPaths.isNotEmpty) _buildMediaGrid(theme),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _picking ? null : _pickMedia,
              icon: _picking
                  ? const SizedBox(
                  width: 18, height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_photo_alternate_outlined),
              label: Text(_picking ? 'Opening picker...' : 'Add photo / video'),
            ),
            const SizedBox(height: 28),
            CustomButton(
              label: _isReview ? 'Share Review' : 'Share Post',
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
          _toggleSegment(theme, label: 'Review', selected: _isReview, onTap: () => setState(() => _isReview = true)),
          _toggleSegment(theme, label: 'Post', selected: !_isReview, onTap: () => setState(() => _isReview = false)),
        ],
      ),
    );
  }

  Widget _toggleSegment(ThemeData theme,
      {required String label, required bool selected, required VoidCallback onTap}) {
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
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : theme.textTheme.bodyMedium?.color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStarPicker() {
    return Row(
      children: List.generate(5, (i) {
        final filled = i < _rating;
        return GestureDetector(
          onTap: () => setState(() => _rating = i + 1),
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              filled ? Icons.star_rounded : Icons.star_border_rounded,
              color: AppColors.star,
              size: 34,
            ),
          ),
        );
      }),
    );
  }

  Widget _buildCategoryDropdown(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.forCategory(_category).withOpacity(0.14),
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
        items: _categories
            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
            .toList(),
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
                child: const Icon(Icons.play_circle_fill_rounded,
                    color: Colors.white, size: 34),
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
                  child: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 16),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}