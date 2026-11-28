import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/app_logo.dart';
import '../../shared/widgets/glass_container.dart';

const String kVideoId = 'CLSbSlIcr88';
const String kVideoUrl = 'https://youtube.com/shorts/CLSbSlIcr88';
const String kThumbnailUrl =
    'https://img.youtube.com/vi/CLSbSlIcr88/hqdefault.jpg';

/// Embedded YouTube Video & About ReviewBox Showcase Screen.
class AboutReviewBoxScreen extends StatefulWidget {
  const AboutReviewBoxScreen({super.key});

  @override
  State<AboutReviewBoxScreen> createState() => _AboutReviewBoxScreenState();
}

class _AboutReviewBoxScreenState extends State<AboutReviewBoxScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _playPulseController;
  late Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _playPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _pulseAnim = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _playPulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _playPulseController.dispose();
    super.dispose();
  }

  void _openEmbeddedVideoModal(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => const _VideoDialog(videoId: kVideoId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('About ReviewBox'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const AppLogo(
              size: AppLogoSize.xlarge,
              showText: true,
              showTagline: true,
              animated: true,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
                border:
                Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
              ),
              child: const Text(
                'Version 1.0.0 (Build 2026)',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            const SizedBox(height: 28),

            // VIDEO SHOWCASE CARD
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.smart_display_rounded,
                        color: Color(0xFFFF0000), size: 22),
                    SizedBox(width: 8),
                    Text(
                      'Official Video Showcase',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: -0.3),
                    ),
                    Spacer(),
                    Text(
                      'YouTube Shorts ⚡',
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFFF0000)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => _openEmbeddedVideoModal(context),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              kThumbnailUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFF1E293B),
                                child: const Center(
                                  child: Icon(Icons.movie_rounded,
                                      color: Colors.white54, size: 48),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.1),
                                    Colors.black.withValues(alpha: 0.75),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                            Center(
                              child: AnimatedBuilder(
                                animation: _pulseAnim,
                                builder: (context, child) {
                                  return Transform.scale(
                                    scale: _pulseAnim.value,
                                    child: Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFF0000),
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFFFF0000)
                                                .withValues(alpha: 0.6),
                                            blurRadius: 20,
                                            spreadRadius: 2,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 38,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 14,
                              right: 14,
                              child: Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      '🎬 Watch ReviewBox App Demo & Features Showcase',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color:
                                      Colors.white.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'PLAY',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),

            // APP HIGHLIGHTS & DESCRIPTION CARD
            GlassContainer(
              blur: 16,
              opacity: 0.22,
              borderRadius: BorderRadius.circular(22),
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'About ReviewBox Platform',
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'ReviewBox is a dedicated local mess, restaurant, accommodation, and gadget review platform built by students, for students.\n\n'
                        'Find honest reviews, ask friends for recommendations, filter by campus tags, explore interactive maps, and discover top-rated spots near your university.',
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.45),
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  _buildFeatureRow(Icons.rate_review_rounded,
                      'Honest Student Verified Reviews'),
                  _buildFeatureRow(Icons.mark_chat_unread_rounded,
                      'Ask Friends & Community Review Requests'),
                  _buildFeatureRow(Icons.auto_awesome_rounded,
                      'AI Recommendation Engine ("For You ✨")'),
                  _buildFeatureRow(Icons.map_rounded,
                      'Interactive OpenStreetMap Location Search'),
                  _buildFeatureRow(Icons.palette_rounded,
                      'Tailwind CSS Design System Engine'),
                  _buildFeatureRow(Icons.bolt_rounded,
                      'RESTful & GraphQL Backend API Services'),
                ],
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureRow(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style:
              const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Real YouTube player dialog (youtube_player_iframe).
class _VideoDialog extends StatefulWidget {
  final String videoId;
  const _VideoDialog({required this.videoId});

  @override
  State<_VideoDialog> createState() => _VideoDialogState();
}

class _VideoDialogState extends State<_VideoDialog> {
  late final YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController.fromVideoId(
      videoId: widget.videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: false,
        mute: false,
        loop: true,
        enableCaption: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.close();
    super.dispose();
  }

  Future<void> _openInYoutube() async {
    final uri = Uri.parse(kVideoUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) debugPrint('Could not launch $kVideoUrl');
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(maxWidth: 420),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF0F172A),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.smart_display_rounded,
                    color: Color(0xFFFF0000), size: 24),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'ReviewBox Official Showcase',
                    style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white70),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Real player (Shorts = 9:16)
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 440),
              child: AspectRatio(
                aspectRatio: 9 / 16,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: YoutubePlayer(
                    controller: _controller,
                    aspectRatio: 9 / 16,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            TextButton.icon(
              onPressed: _openInYoutube,
              icon: const Icon(Icons.open_in_new_rounded,
                  size: 16, color: Colors.white70),
              label: const Text(
                'Open in YouTube',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
            const SizedBox(height: 4),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.check_circle_rounded),
              label: const Text('Close Preview'),
              style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46)),
            ),
          ],
        ),
      ),
    );
  }
}