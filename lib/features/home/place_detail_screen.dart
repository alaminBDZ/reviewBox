import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/directions_service.dart';
import '../../core/services/report_export_service.dart';
import '../../core/services/saved_places_service.dart';
import '../../shared/widgets/tailwind_rating_meter.dart';
import '../review/widgets/share_sheet.dart';
import 'write_review_screen.dart';

class PlaceDetailScreen extends StatefulWidget {
  final String name;
  final String area;
  final String category;
  final double rating;
  final int reviewCount;
  final String priceLabel;

  const PlaceDetailScreen({
    super.key,
    required this.name,
    required this.area,
    this.category = 'Mess',
    this.rating = 4.3,
    this.reviewCount = 120,
    this.priceLabel = '৳ 2500/month',
  });

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _ReviewItem {
  final String name, letter, timeAgo, text;
  final int stars, helpful;
  const _ReviewItem(this.name, this.letter, this.timeAgo, this.text, this.stars, this.helpful);
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(length: 3, vsync: this);
  bool _saved = false;

  static const _reviews = [
    _ReviewItem('Md. Alamin Molla', 'A', '2 hours ago',
        'SubhanAllah! Clean environment, friendly mess owner, and delicious daily halal meals for CU students.', 5, 18),
    _ReviewItem('Tariq Hasan', 'T', '1 week ago',
        'Great location near CU campus with high-speed internet and generator backup for study.', 4, 12),
    _ReviewItem('Omar Farooq', 'O', '1 month ago',
        'Affordable monthly meal charge and cooperative room partners. Highly recommended!', 5, 8),
  ];

  @override
  void initState() {
    super.initState();
    _checkSavedStatus();
  }

  Future<void> _checkSavedStatus() async {
    final isSaved = await SavedPlacesService.isSaved(widget.name);
    if (mounted) {
      setState(() => _saved = isSaved);
    }
  }

  Future<void> _toggleSaved() async {
    final item = SavedItem(
      name: widget.name,
      area: widget.area,
      category: widget.category,
      rating: widget.rating,
      reviewCount: widget.reviewCount,
    );
    final newSavedStatus = await SavedPlacesService.toggleSaved(item);
    if (mounted) {
      setState(() => _saved = newSavedStatus);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            newSavedStatus ? '${widget.name} permanently saved!' : '${widget.name} removed from saved places.',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 240,
            backgroundColor: theme.colorScheme.surface,
            leading: _circleIconButton(context, Icons.arrow_back_rounded, () => Navigator.pop(context)),
            actions: [
              _circleIconButton(
                context,
                Icons.assessment_outlined,
                () => ReportExportService.showCrystalReportModal(
                  context,
                  placeName: widget.name,
                  category: widget.category,
                  rating: widget.rating,
                  totalReviews: widget.reviewCount,
                ),
              ),
              const SizedBox(width: 8),
              _circleIconButton(context, Icons.share_outlined,
                      () => showShareSheet(context, title: widget.name)),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                color: AppColors.forCategory(widget.category).withValues(alpha: 0.28),
                child: const Center(
                  child: Icon(Icons.storefront_rounded, size: 64, color: Colors.white70),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(widget.name, style: theme.textTheme.headlineSmall)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: AppColors.forCategory(widget.category).withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(widget.category,
                            style: TextStyle(
                                color: AppColors.forCategory(widget.category),
                                fontWeight: FontWeight.w700,
                                fontSize: 12)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star_rounded, color: AppColors.star, size: 18),
                      const SizedBox(width: 4),
                      Text('${widget.rating}', style: theme.textTheme.titleMedium),
                      Text(' (${widget.reviewCount} reviews)', style: theme.textTheme.bodyMedium),
                      const SizedBox(width: 12),
                      Icon(Icons.location_on_outlined, size: 15, color: theme.textTheme.bodyMedium?.color),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(widget.area,
                            style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      _actionButton(theme, _saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          'Save', color: _saved ? AppColors.downvote : null,
                          onTap: _toggleSaved),
                      const SizedBox(width: 10),
                      _actionButton(theme, Icons.directions_rounded, 'Direction', onTap: () {
                        DirectionsService.openGoogleMapsDirections(
                          placeName: widget.name,
                          area: widget.area,
                        );
                      }),
                      const SizedBox(width: 10),
                      _actionButton(theme, Icons.share_outlined, 'Share',
                          onTap: () => showShareSheet(context, title: widget.name)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primary,
                    unselectedLabelColor: theme.textTheme.bodyMedium?.color,
                    indicatorColor: AppColors.primary,
                    labelStyle: const TextStyle(fontWeight: FontWeight.w700),
                    tabs: const [Tab(text: 'Overview'), Tab(text: 'Reviews'), Tab(text: 'Photos')],
                  ),
                ],
              ),
            ),
          ),
          SliverFillRemaining(
            hasScrollBody: true,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(theme),
                _buildReviewsTab(theme),
                _buildPhotosTab(theme),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WriteReviewScreen(placeName: widget.name, placeArea: widget.area),
          ),
        ),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.rate_review_rounded),
        label: const Text('Write a Review', style: TextStyle(fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _circleIconButton(BuildContext context, IconData icon, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(left: 12),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.35), shape: BoxShape.circle),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
      ),
    );
  }

  Widget _actionButton(ThemeData theme, IconData icon, String label,
      {Color? color, required VoidCallback onTap}) {
    final c = color ?? theme.textTheme.bodyMedium?.color ?? Colors.grey;
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: c),
        label: Text(label, style: TextStyle(color: c)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: theme.dividerColor),
          minimumSize: const Size.fromHeight(46),
        ),
      ),
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        Text('About', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          'A popular student ${widget.category.toLowerCase()} with affordable monthly cost, '
              'clean environment and decent food. Suitable for university students.',
          style: theme.textTheme.bodyLarge,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DirectionsService.calculateRealDistance(widget.name),
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(widget.area, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {
                  DirectionsService.openGoogleMapsDirections(
                    placeName: widget.name,
                    area: widget.area,
                  );
                },
                icon: const Icon(Icons.navigation_rounded, size: 16),
                label: const Text('Directions'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.priceLabel, style: theme.textTheme.titleLarge),
                    Text('Approximate cost', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.attach_money_rounded, color: AppColors.primary, size: 28),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Tailwind / Sass Rating Breakdown System
        TailwindRatingMeter(
          rating: widget.rating,
          totalReviews: widget.reviewCount,
        ),
      ],
    );
  }

  Widget _buildReviewsTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      children: [
        // Tailwind Rating Meter Summary at top of Reviews Tab
        TailwindRatingMeter(
          rating: widget.rating,
          totalReviews: widget.reviewCount,
        ),
        const SizedBox(height: 20),
        Text('Recent Student Reviews', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        ...List.generate(_reviews.length, (i) {
          final r = _reviews[i];
          return Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                      child: Text(r.letter, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w800)),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(r.name, style: theme.textTheme.titleMedium),
                          Row(
                            children: [
                              ...List.generate(5, (i) => Icon(
                                  i < r.stars ? Icons.star_rounded : Icons.star_border_rounded,
                                  size: 14, color: AppColors.star)),
                              const SizedBox(width: 6),
                              Text(r.timeAgo, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(r.text, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.thumb_up_alt_outlined, size: 15, color: theme.textTheme.bodyMedium?.color),
                    const SizedBox(width: 4),
                    Text('Helpful (${r.helpful})', style: theme.textTheme.bodyMedium),
                    const SizedBox(width: 16),
                    Icon(Icons.reply_rounded, size: 15, color: theme.textTheme.bodyMedium?.color),
                    const SizedBox(width: 4),
                    Text('Reply', style: theme.textTheme.bodyMedium),
                  ],
                ),
                if (i != _reviews.length - 1) const Divider(height: 28),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildPhotosTab(ThemeData theme) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, mainAxisSpacing: 8, crossAxisSpacing: 8),
      itemCount: 9,
      itemBuilder: (_, i) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Container(color: AppColors.forCategory(widget.category).withValues(alpha: 0.18 + (i % 3) * 0.05)),
      ),
    );
  }
}
