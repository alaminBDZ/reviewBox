import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/saved_places_service.dart';
import 'place_detail_screen.dart';

class SavedPlacesScreen extends StatefulWidget {
  const SavedPlacesScreen({super.key});

  @override
  State<SavedPlacesScreen> createState() => _SavedPlacesScreenState();
}

class _SavedPlacesScreenState extends State<SavedPlacesScreen> {
  static const _categories = ['All', 'Messes', 'Food', 'Accommodation', 'Gadgets'];
  String _category = 'All';

  List<SavedItem> _saved = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedPlaces();
  }

  Future<void> _loadSavedPlaces() async {
    setState(() => _loading = true);
    final list = await SavedPlacesService.getSavedPlaces();
    if (mounted) {
      setState(() {
        _saved = list;
        _loading = false;
      });
    }
  }

  Future<void> _unsave(SavedItem item) async {
    setState(() => _saved.removeWhere((i) => i.name.trim().toLowerCase() == item.name.trim().toLowerCase()));
    await SavedPlacesService.removeSavedPlace(item.name);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item.name} permanently removed from saved.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final visible = _category == 'All'
        ? _saved
        : _saved.where((s) => s.category.toLowerCase() == _category.toLowerCase()).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Saved Places')),
      body: Column(
        children: [
          SizedBox(
            height: 50,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final c = _categories[i];
                final selected = c == _category;
                return ChoiceChip(
                  label: Text(c),
                  selected: selected,
                  showCheckmark: false,
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(fontWeight: FontWeight.w700, color: selected ? Colors.white : null),
                  onSelected: (_) => setState(() => _category = c),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : visible.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.bookmark_border_rounded, size: 48, color: AppColors.lightTextSecondary),
                            const SizedBox(height: 10),
                            Text('No saved places yet.', style: theme.textTheme.bodyMedium),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: visible.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => _buildTile(theme, visible[i]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(ThemeData theme, SavedItem item) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlaceDetailScreen(
              name: item.name,
              area: item.area,
              category: item.category,
              rating: item.rating,
              reviewCount: item.reviewCount,
            ),
          ),
        );
        _loadSavedPlaces();
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.forCategory(item.category).withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.storefront_rounded, color: Colors.white70),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: theme.textTheme.titleMedium),
                  Text(item.area, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.star, size: 15),
                      const SizedBox(width: 3),
                      Text('${item.rating} (${item.reviewCount})',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () => _unsave(item),
              child: const Icon(Icons.favorite_rounded, color: AppColors.downvote),
            ),
          ],
        ),
      ),
    );
  }
}
