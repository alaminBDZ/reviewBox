import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

/// Tailwind CSS & Sass inspired Rating Component System.
/// Features fractional star meters, score histograms, criteria aspect ratings,
/// and interactive touch star pickers with glowing feedback.
class TailwindRatingMeter extends StatelessWidget {
  final double rating;
  final int totalReviews;
  final Map<int, double>? starDistribution; // e.g. {5: 0.70, 4: 0.18, 3: 0.07, 2: 0.03, 1: 0.02}
  final Map<String, double>? criteriaRatings; // e.g. {'Food Quality': 4.8, 'Cleanliness': 4.5, 'Wifi Speed': 4.2, 'Value': 4.7}

  const TailwindRatingMeter({
    super.key,
    required this.rating,
    required this.totalReviews,
    this.starDistribution,
    this.criteriaRatings,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dist = starDistribution ??
        {
          5: 0.68,
          4: 0.20,
          3: 0.07,
          2: 0.03,
          1: 0.02,
        };

    final criteria = criteriaRatings ??
        {
          '🍔 Food / Quality': 4.7,
          '🧹 Cleanliness': 4.5,
          '⚡ Wifi / Service Speed': 4.2,
          '💰 Value for Money': 4.6,
        };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Rating Score & Histogram
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Large Overall Score Badge (Tailwind Style)
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w900,
                      height: 1.0,
                      letterSpacing: -1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      5,
                      (i) => Icon(
                        i < rating.floor()
                            ? Icons.star_rounded
                            : (i < rating ? Icons.star_half_rounded : Icons.star_border_rounded),
                        color: AppColors.star,
                        size: 18,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$totalReviews reviews',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 11.5,
                      color: AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 20),
              Container(width: 1, height: 90, color: theme.dividerColor),
              const SizedBox(width: 20),

              // Star Distribution Progress Bars
              Expanded(
                child: Column(
                  children: [5, 4, 3, 2, 1].map((star) {
                    final pct = dist[star] ?? 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2.5),
                      child: Row(
                        children: [
                          Text(
                            '$star',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(width: 3),
                          const Icon(Icons.star_rounded, size: 11, color: AppColors.star),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 7,
                                backgroundColor: theme.dividerColor.withValues(alpha: 0.5),
                                color: star >= 4
                                    ? AppColors.primary
                                    : star == 3
                                        ? AppColors.warning
                                        : AppColors.error,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 28,
                            child: Text(
                              '${(pct * 100).round()}%',
                              style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontWeight: FontWeight.w600),
                              textAlign: TextAlign.end,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Aspect / Criteria Ratings Breakdown (Sass Tokens)
          const Text(
            'Aspect Ratings',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: -0.2),
          ),
          const SizedBox(height: 10),
          Column(
            children: criteria.entries.map((entry) {
              final String label = entry.key;
              final double score = entry.value;
              final double pct = score / 5.0;

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Row(
                  children: [
                    Expanded(
                      flex: 4,
                      child: Text(
                        label,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 5,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: pct,
                          minHeight: 8,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.star_rounded, size: 13, color: AppColors.star),
                        const SizedBox(width: 2),
                        Text(
                          score.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

/// Interactive 1-5 Star Rating Animation with golden yellow fill and bounce feedback.
class TailwindStarPicker extends StatelessWidget {
  final double rating;
  final ValueChanged<double> onChanged;
  final double size;

  const TailwindStarPicker({
    super.key,
    required this.rating,
    required this.onChanged,
    this.size = 38,
  });

  String _getRatingLabel(double r) {
    if (r >= 4.8) return '5.0 - Outstanding! 🎉';
    if (r >= 4.0) return '${r.toStringAsFixed(1)} - Excellent 👌';
    if (r >= 3.0) return '${r.toStringAsFixed(1)} - Good 👍';
    if (r >= 2.0) return '${r.toStringAsFixed(1)} - Average 😐';
    if (r >= 1.0) return '${r.toStringAsFixed(1)} - Poor 👎';
    return 'Tap stars to rate';
  }

  @override
  Widget build(BuildContext context) {
    const Color goldenYellow = Color(0xFFFBBF24);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (i) {
            final starVal = (i + 1).toDouble();
            final filled = starVal <= rating;
            return _AnimatedStarButton(
              index: i,
              isFilled: filled,
              size: size,
              onTap: () => onChanged(starVal),
            );
          }),
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Container(
            key: ValueKey(rating),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
            decoration: BoxDecoration(
              color: rating > 0
                  ? goldenYellow.withValues(alpha: 0.15)
                  : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: rating > 0 ? goldenYellow.withValues(alpha: 0.4) : Colors.transparent,
              ),
            ),
            child: Text(
              _getRatingLabel(rating),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: rating > 0 ? const Color(0xFFD97706) : Colors.grey,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AnimatedStarButton extends StatefulWidget {
  final int index;
  final bool isFilled;
  final double size;
  final VoidCallback onTap;

  const _AnimatedStarButton({
    required this.index,
    required this.isFilled,
    required this.size,
    required this.onTap,
  });

  @override
  State<_AnimatedStarButton> createState() => _AnimatedStarButtonState();
}

class _AnimatedStarButtonState extends State<_AnimatedStarButton> with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    );

    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.35).chain(CurveTween(curve: Curves.easeOutCubic)), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.35, end: 1.0).chain(CurveTween(curve: Curves.easeInBack)), weight: 50),
    ]).animate(_animController);
  }

  @override
  void didUpdateWidget(_AnimatedStarButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFilled && !oldWidget.isFilled) {
      _animController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _handleTap() {
    _animController.forward(from: 0.0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    const Color goldenYellow = Color(0xFFFBBF24);

    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _scaleAnim,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnim.value,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Icon(
                widget.isFilled ? Icons.star_rounded : Icons.star_border_rounded,
                color: widget.isFilled ? goldenYellow : Colors.grey.shade400,
                size: widget.size,
              ),
            ),
          );
        },
      ),
    );
  }
}
