import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/custom_button.dart';
import '../../shared/widgets/google_camera_screen.dart';
import '../../shared/widgets/tailwind_rating_meter.dart';

class WriteReviewScreen extends StatefulWidget {
  final String placeName;
  final String placeArea;

  const WriteReviewScreen({super.key, required this.placeName, required this.placeArea});

  @override
  State<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends State<WriteReviewScreen> {
  final _textCtrl = TextEditingController();
  final List<String> _mediaPaths = [];
  final Set<String> _selectedTags = {};
  int _rating = 0;
  bool _picking = false;
  bool _submitting = false;

  static const _tags = ['Food Quality', 'Cleanliness', 'Price', 'Environment', 'Management'];

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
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
              'Add Photo Attachments',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.folder_open_rounded, color: AppColors.primary),
              title: const Text('Choose Photo File from Storage'),
              subtitle: const Text('Pick photos or files from gallery/file picker'),
              onTap: () async {
                Navigator.pop(ctx);
                setState(() => _picking = true);
                try {
                  final ImagePicker picker = ImagePicker();
                  final List<XFile> images = await picker.pickMultiImage();
                  if (images.isNotEmpty) {
                    setState(() {
                      for (final img in images) {
                        _mediaPaths.add(img.path);
                      }
                    });
                  }
                } catch (e) {
                  debugPrint('File picker error: $e');
                } finally {
                  if (mounted) setState(() => _picking = false);
                }
              },
            ),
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
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please tap stars to rate this place.')),
      );
      return;
    }
    if (_textCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please share a few words about your experience.')),
      );
      return;
    }

    setState(() => _submitting = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _submitting = false);

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      const SnackBar(content: Text('Review submitted. Thank you!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Write a Review')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.storefront_rounded, color: AppColors.primary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.placeName, style: theme.textTheme.titleLarge),
                      Text(widget.placeArea, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 26),

            Text('Your rating', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            _buildStarPicker(),
            const SizedBox(height: 24),

            Text('Your experience', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.dividerColor),
              ),
              child: TextField(
                controller: _textCtrl,
                maxLines: 5,
                minLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Share your experience... (quality, price, environment, etc.)',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 20),

            Text('Add photos', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            _buildPhotoRow(),
            const SizedBox(height: 24),

            Text('What stood out?', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _tags.map((tag) {
                final selected = _selectedTags.contains(tag);
                return ChoiceChip(
                  label: Text(tag),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : null,
                  ),
                  onSelected: (_) => setState(() {
                    selected ? _selectedTags.remove(tag) : _selectedTags.add(tag);
                  }),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            CustomButton(
              label: 'Submit Review',
              loading: _submitting,
              onPressed: _submit,
            ),
          ],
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

  Widget _buildPhotoRow() {
    return SizedBox(
      height: 72,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          ..._mediaPaths.map((path) => Padding(
            padding: const EdgeInsets.only(right: 10),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(File(path), width: 72, height: 72, fit: BoxFit.cover),
                ),
                Positioned(
                  top: 3,
                  right: 3,
                  child: GestureDetector(
                    onTap: () => setState(() => _mediaPaths.remove(path)),
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                      child: const Icon(Icons.close_rounded, color: Colors.white, size: 14),
                    ),
                  ),
                ),
              ],
            ),
          )),
          GestureDetector(
            onTap: _picking ? null : _pickPhoto,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor, style: BorderStyle.solid),
              ),
              child: _picking
                  ? const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                  : const Icon(Icons.add_rounded, color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }
}
