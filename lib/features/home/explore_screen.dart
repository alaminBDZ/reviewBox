import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'place_detail_screen.dart';
import 'map_view_screen.dart';
import 'reviews_list_screen.dart';
import 'search_screen.dart';

class _CategoryItem {
  final IconData icon;
  final String label;
  const _CategoryItem(this.icon, this.label);
}

class _PlaceCard {
  final String name, area, priceOrTag;
  final double rating;
  final int reviewCount;
  final Color color;
  const _PlaceCard(this.name, this.area, this.priceOrTag, this.rating, this.reviewCount, this.color);
}

class _RecentReviewItem {
  final String name, timeAgo, letter;
  const _RecentReviewItem(this.name, this.timeAgo, this.letter);
}

class ExploreScreen extends StatelessWidget {
  const ExploreScreen({super.key});

  static const _categories = [
    _CategoryItem(Icons.night_shelter_rounded, 'Messes'),
    _CategoryItem(Icons.restaurant_rounded, 'Food'),
    _CategoryItem(Icons.apartment_rounded, 'Accommodation'),
    _CategoryItem(Icons.devices_rounded, 'Gadgets'),
  ];

  static const _popular = [
    _PlaceCard('Shams Mess', 'Zakir Hossain Road', '', 4.3, 120, AppColors.categoryMess),
    _PlaceCard('CU Food Court', 'University Area', '', 4.1, 98, AppColors.categoryRestaurant),
    _PlaceCard('Green Life Mess', '2 No. Gate', '', 4.5, 92, AppColors.categoryMess),
  ];

  static const _recent = [
    _RecentReviewItem('Tanmoy Hasan', '2 hours ago', 'T'),
    _RecentReviewItem('Farhan Kabir', '5 hours ago', 'F'),
    _RecentReviewItem('Nusrat Jahan', '1 day ago', 'N'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 110),
          children: [
            _buildTopBar(context, theme),
            const SizedBox(height: 14),
            _buildLocationChip(theme),
            const SizedBox(height: 14),
            _buildSearchBar(context, theme),
            const SizedBox(height: 20),
            _buildCategoryRow(theme),
            const SizedBox(height: 26),
            _sectionHeader(theme, 'Popular Near You', onSeeAll: () {}),
            const SizedBox(height: 12),
            _buildPopularList(context, theme),
            const SizedBox(height: 26),
            _sectionHeader(
              theme,
              'Recent Reviews',
              onSeeAll: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReviewsListScreen()),
              ),
            ),
            const SizedBox(height: 8),
            ..._recent.map((r) => _buildRecentTile(context, theme, r)),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(Icons.star_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 8),
          Text('ReviewBox', style: theme.textTheme.titleLarge),
          const Spacer(),
          GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const MapViewScreen()),
            ),
            child: Container(
              padding: const EdgeInsets.all(8),
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                shape: BoxShape.circle,
                border: Border.all(color: theme.dividerColor),
              ),
              child: Icon(Icons.map_outlined, size: 20, color: theme.textTheme.bodyMedium?.color),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              shape: BoxShape.circle,
              border: Border.all(color: theme.dividerColor),
            ),
            child: Icon(Icons.notifications_none_rounded,
                size: 20, color: theme.textTheme.bodyMedium?.color),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationChip(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Icon(Icons.location_on_rounded, size: 16, color: AppColors.primary),
          const SizedBox(width: 6),
          Text('University of Chittagong', style: theme.textTheme.titleMedium),
          const SizedBox(width: 4),
          Icon(Icons.keyboard_arrow_down_rounded, color: theme.textTheme.bodyMedium?.color),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(Icons.search_rounded, color: theme.textTheme.bodyMedium?.color),
              const SizedBox(width: 10),
              Text('Search for mess, food, accommodation...',
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryRow(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: _categories.map((c) {
          return Expanded(
            child: Column(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(c.icon, color: AppColors.primary, size: 26),
                ),
                const SizedBox(height: 8),
                Text(c.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11.5)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _sectionHeader(ThemeData theme, String title, {VoidCallback? onSeeAll}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(title, style: theme.textTheme.titleLarge),
          const Spacer(),
          if (onSeeAll != null)
            TextButton(onPressed: onSeeAll, child: const Text('See All')),
        ],
      ),
    );
  }

  Widget _buildPopularList(BuildContext context, ThemeData theme) {
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _popular.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (_, i) => GestureDetector(
          onTap: () => _openDetail(context, _popular[i]),
          child: _buildPopularCard(theme, _popular[i]),
        ),
      ),
    );
  }

  void _openDetail(BuildContext context, _PlaceCard place) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlaceDetailScreen(
          name: place.name,
          area: place.area,
          rating: place.rating,
          reviewCount: place.reviewCount,
        ),
      ),
    );
  }

  Widget _buildPopularCard(ThemeData theme, _PlaceCard place) {
    return Container(
      width: 170,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              Container(height: 96, width: double.infinity, color: place.color.withOpacity(0.25)),
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
                  child: const Icon(Icons.favorite_border_rounded, size: 16, color: AppColors.downvote),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(place.name, style: theme.textTheme.titleMedium, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Text(place.area,
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11.5),
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.star, size: 15),
                    const SizedBox(width: 3),
                    Text('${place.rating} (${place.reviewCount})',
                        style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentTile(BuildContext context, ThemeData theme, _RecentReviewItem item) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PlaceDetailScreen(name: item.name, area: 'Chattogram'),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primary.withOpacity(0.15),
              child: Text(item.letter,
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.name, style: theme.textTheme.titleMedium),
                  Text(item.timeAgo, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                ],
              ),
            ),
            Icon(Icons.favorite_border_rounded, size: 20, color: theme.textTheme.bodyMedium?.color),
          ],
        ),
      ),
    );
  }
}