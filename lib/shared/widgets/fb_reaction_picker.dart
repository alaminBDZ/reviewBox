import 'dart:ui';
import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

enum FbReactionType {
  none,
  like,
  love,
  helpful,
  wow,
  angry,
}

class FbReactionData {
  final FbReactionType type;
  final String emoji;
  final String label;
  final Color color;

  const FbReactionData({
    required this.type,
    required this.emoji,
    required this.label,
    required this.color,
  });

  static const List<FbReactionData> reactions = [
    FbReactionData(type: FbReactionType.like, emoji: '👍', label: 'Like', color: Color(0xFF1877F2)),
    FbReactionData(type: FbReactionType.love, emoji: '❤️', label: 'Love', color: Color(0xFFED4956)),
    FbReactionData(type: FbReactionType.helpful, emoji: '💡', label: 'Helpful', color: Color(0xFFF59E0B)),
    FbReactionData(type: FbReactionType.wow, emoji: '😮', label: 'Wow', color: Color(0xFFF59E0B)),
    FbReactionData(type: FbReactionType.angry, emoji: '😡', label: 'Dislike', color: Color(0xFFEF4444)),
  ];

  static FbReactionData? fromType(FbReactionType type) {
    if (type == FbReactionType.none) return null;
    return reactions.firstWhere(
      (r) => r.type == type,
      orElse: () => reactions.first,
    );
  }
}

/// Interactive Facebook-style Reaction Bar overlay that pops up on long-press or tap.
class FbReactionButton extends StatefulWidget {
  final FbReactionType currentReaction;
  final int reactionCount;
  final ValueChanged<FbReactionType> onReactionSelected;

  const FbReactionButton({
    super.key,
    required this.currentReaction,
    required this.reactionCount,
    required this.onReactionSelected,
  });

  @override
  State<FbReactionButton> createState() => _FbReactionButtonState();
}

class _FbReactionButtonState extends State<FbReactionButton> {
  final GlobalKey _buttonKey = GlobalKey();

  void _showReactionPopup() {
    final RenderBox? renderBox = _buttonKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final Offset position = renderBox.localToGlobal(Offset.zero);

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.15),
      builder: (context) {
        return Stack(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(color: Colors.transparent),
            ),
            Positioned(
              left: (position.dx - 40).clamp(16.0, MediaQuery.of(context).size.width - 280),
              top: position.dy - 60,
              child: Material(
                color: Colors.transparent,
                child: _FbReactionOverlayBar(
                  selectedReaction: widget.currentReaction,
                  onSelect: (type) {
                    Navigator.pop(context);
                    widget.onReactionSelected(type);
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeData = FbReactionData.fromType(widget.currentReaction);

    return GestureDetector(
      key: _buttonKey,
      onLongPress: _showReactionPopup,
      onTap: () {
        if (widget.currentReaction == FbReactionType.none) {
          _showReactionPopup();
        } else {
          // Toggle off
          widget.onReactionSelected(FbReactionType.none);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: activeData != null
              ? activeData.color.withValues(alpha: 0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (activeData != null) ...[
              Text(activeData.emoji, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 6),
              Text(
                activeData.label,
                style: TextStyle(
                  color: activeData.color,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ] else ...[
              Icon(
                Icons.thumb_up_alt_outlined,
                size: 19,
                color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                'React',
                style: TextStyle(
                  color: theme.textTheme.bodyMedium?.color ?? Colors.grey,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
            if (widget.reactionCount > 0) ...[
              const SizedBox(width: 6),
              Text(
                '${widget.reactionCount}',
                style: TextStyle(
                  color: activeData?.color ?? theme.textTheme.bodyMedium?.color,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FbReactionOverlayBar extends StatefulWidget {
  final FbReactionType selectedReaction;
  final ValueChanged<FbReactionType> onSelect;

  const _FbReactionOverlayBar({
    required this.selectedReaction,
    required this.onSelect,
  });

  @override
  State<_FbReactionOverlayBar> createState() => _FbReactionOverlayBarState();
}

class _FbReactionOverlayBarState extends State<_FbReactionOverlayBar>
    with SingleTickerProviderStateMixin {
  int? _hoveredIndex;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    )..forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: CurvedAnimation(parent: _animController, curve: Curves.elasticOut),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(FbReactionData.reactions.length, (i) {
                final r = FbReactionData.reactions[i];
                final isHovered = _hoveredIndex == i;

                return GestureDetector(
                  onTap: () => widget.onSelect(r.type),
                  onTapDown: (_) => setState(() => _hoveredIndex = i),
                  onTapCancel: () => setState(() => _hoveredIndex = null),
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _hoveredIndex = i),
                    onExit: (_) => setState(() => _hoveredIndex = null),
                    child: AnimatedScale(
                      scale: isHovered ? 1.4 : 1.0,
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOutBack,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(r.emoji, style: const TextStyle(fontSize: 26)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// Mini stacked reaction summary icons (e.g. 👍 ❤️ 💡 142)
class FbReactionSummary extends StatelessWidget {
  final List<FbReactionType> activeTypes;
  final int totalCount;

  const FbReactionSummary({
    super.key,
    required this.activeTypes,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    if (totalCount == 0) return const SizedBox();

    final displayTypes = activeTypes.isEmpty
        ? [FbReactionType.like, FbReactionType.love, FbReactionType.helpful]
        : activeTypes;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 22,
          width: (displayTypes.length * 14.0) + 10,
          child: Stack(
            children: List.generate(displayTypes.length.clamp(0, 3), (i) {
              final r = FbReactionData.fromType(displayTypes[i]);
              if (r == null) return const SizedBox();
              return Positioned(
                left: i * 14.0,
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: Text(r.emoji, style: const TextStyle(fontSize: 12)),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '$totalCount',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.lightTextSecondary,
          ),
        ),
      ],
    );
  }
}
