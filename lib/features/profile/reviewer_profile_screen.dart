import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/glass_container.dart';

class ReviewerProfileScreen extends StatefulWidget {
  final String reviewerName;
  final String avatarLetter;
  final String location;

  const ReviewerProfileScreen({
    super.key,
    required this.reviewerName,
    required this.avatarLetter,
    required this.location,
  });

  @override
  State<ReviewerProfileScreen> createState() => _ReviewerProfileScreenState();
}

class _ReviewerProfileScreenState extends State<ReviewerProfileScreen> {
  bool _isFollowing = false;
  int _followersCount = 142;
  final int _followingCount = 38;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _checkFollowState();
  }

  Future<void> _checkFollowState() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.isAnonymous) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('following')
            .doc(widget.reviewerName)
            .get();
        if (mounted) {
          setState(() {
            _isFollowing = doc.exists;
          });
        }
      } catch (e) {
        debugPrint('Follow state check error: $e');
      }
    }
  }

  Future<void> _toggleFollow() async {
    final user = FirebaseAuth.instance.currentUser;
    setState(() => _isLoading = true);

    try {
      final newFollowState = !_isFollowing;
      setState(() {
        _isFollowing = newFollowState;
        _followersCount += newFollowState ? 1 : -1;
      });

      if (user != null && !user.isAnonymous) {
        final ref = FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .collection('following')
            .doc(widget.reviewerName);

        if (newFollowState) {
          await ref.set({
            'reviewerName': widget.reviewerName,
            'followedAt': FieldValue.serverTimestamp(),
          });
        } else {
          await ref.delete();
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              newFollowState
                  ? 'You are now following ${widget.reviewerName}!'
                  : 'Unfollowed ${widget.reviewerName}',
            ),
          ),
        );
      }
    } catch (e) {
      debugPrint('Toggle follow error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.reviewerName),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      shape: BoxShape.circle,
                    ),
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: Colors.white,
                      child: Text(
                        widget.avatarLetter,
                        style: const TextStyle(
                          fontSize: 38,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    widget.reviewerName,
                    style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${widget.location} · Verified Reviewer',
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),

                  // FOLLOW / UNFOLLOW BUTTON
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _toggleFollow,
                    icon: Icon(
                      _isFollowing ? Icons.check_rounded : Icons.person_add_rounded,
                      color: Colors.white,
                    ),
                    label: Text(_isFollowing ? 'Following' : 'Follow Reviewer'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isFollowing ? AppColors.secondary : AppColors.primary,
                      minimumSize: const Size(180, 48),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // FOLLOWERS & FOLLOWING COUNTS
            GlassContainer(
              blur: 16,
              opacity: 0.18,
              padding: const EdgeInsets.symmetric(vertical: 18),
              borderRadius: BorderRadius.circular(20),
              child: Row(
                children: [
                  _statItem('$_followersCount', 'Followers'),
                  Container(width: 1, height: 36, color: theme.dividerColor),
                  _statItem('$_followingCount', 'Following'),
                  Container(width: 1, height: 36, color: theme.dividerColor),
                  _statItem('24', 'Reviews'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Recent Reviews by ${widget.reviewerName}',
                style: theme.textTheme.titleLarge,
              ),
            ),
            const SizedBox(height: 12),

            _sampleReviewCard(
              theme,
              'Nasirabad Boys Mess',
              '4.5 ★',
              'Clean rooms and great bhorta curry on campus route.',
            ),
            const SizedBox(height: 12),
            _sampleReviewCard(
              theme,
              'Kacchi Bhai GEC',
              '4.8 ★',
              'Authentic mutton kacchi with generous portion size.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _statItem(String count, String label) {
    return Expanded(
      child: Column(
        children: [
          Text(
            count,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary),
          ),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _sampleReviewCard(ThemeData theme, String title, String rating, String body) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
              Text(rating, style: const TextStyle(color: AppColors.star, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
