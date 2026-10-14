import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import '../../shared/widgets/glass_container.dart';

class DarkDashboardScreen extends StatefulWidget {
  const DarkDashboardScreen({super.key});

  @override
  State<DarkDashboardScreen> createState() => _DarkDashboardScreenState();
}

class _DarkDashboardScreenState extends State<DarkDashboardScreen>
    with SingleTickerProviderStateMixin {
  String _selectedTimeframe = '30D';
  late final AnimationController _pulseController;

  static const _timeframes = ['7D', '30D', '6M', '1Y'];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
        title: const Row(
          children: [
            Icon(Icons.space_dashboard_rounded, color: AppColors.primary, size: 24),
            SizedBox(width: 10),
            Text(
              'Performance Dashboard',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: _pulseController,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  '60 FPS LIVE',
                  style: TextStyle(
                    color: AppColors.primary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        children: [
          _buildTimeframeSelector(),
          const SizedBox(height: 20),
          _buildMetricGrid(),
          const SizedBox(height: 24),
          _buildTrendChartCard(),
          const SizedBox(height: 24),
          _buildCategoryBreakdownCard(),
          const SizedBox(height: 24),
          _buildTopReviewsSection(),
        ],
      ),
    );
  }

  Widget _buildTimeframeSelector() {
    return GlassContainer(
      blur: 16,
      opacity: 0.15,
      padding: const EdgeInsets.all(4),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: _timeframes.map((tf) {
          final selected = tf == _selectedTimeframe;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTimeframe = tf),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  gradient: selected ? AppColors.primaryGradient : null,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Text(
                  tf,
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.darkTextSecondary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMetricGrid() {
    final metrics = [
      (
        title: 'Total Reviews',
        value: _selectedTimeframe == '7D'
            ? '42'
            : (_selectedTimeframe == '30D' ? '248' : '1,120'),
        growth: '+18.4%',
        icon: Icons.rate_review_rounded,
        color: AppColors.primary,
      ),
      (
        title: 'Helpful Votes',
        value: _selectedTimeframe == '7D'
            ? '185'
            : (_selectedTimeframe == '30D' ? '1,420' : '5,890'),
        growth: '+24.1%',
        icon: Icons.thumb_up_alt_rounded,
        color: AppColors.secondary,
      ),
      (
        title: 'Avg. Rating Given',
        value: '4.6 ★',
        growth: 'Top 5%',
        icon: Icons.star_rounded,
        color: AppColors.star,
      ),
      (
        title: 'Campus Reach',
        value: _selectedTimeframe == '7D'
            ? '820'
            : (_selectedTimeframe == '30D' ? '3,840' : '18.2k'),
        growth: '+32.8%',
        icon: Icons.visibility_rounded,
        color: AppColors.info,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        childAspectRatio: 1.35,
      ),
      itemBuilder: (context, i) {
        final m = metrics[i];
        return GlassContainer(
          blur: 16,
          opacity: 0.15,
          padding: const EdgeInsets.all(14),
          borderRadius: BorderRadius.circular(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: m.color.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(m.icon, color: m.color, size: 20),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      m.growth,
                      style: const TextStyle(
                        color: AppColors.success,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    m.value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    m.title,
                    style: const TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTrendChartCard() {
    return GlassContainer(
      blur: 16,
      opacity: 0.15,
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Review Activity Trends',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Volume & engagement metrics',
                    style: TextStyle(
                      color: AppColors.darkTextSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Icon(Icons.show_chart_rounded, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 140,
            width: double.infinity,
            child: CustomPaint(
              painter: _PerformanceChartPainter(
                primaryColor: AppColors.primary,
                secondaryColor: AppColors.accent,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Week 1', style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 10)),
              Text('Week 2', style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 10)),
              Text('Week 3', style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 10)),
              Text('Week 4', style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownCard() {
    return GlassContainer(
      blur: 16,
      opacity: 0.15,
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Distribution',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          _buildCategoryBar('Messes & Accommodation', 0.48, AppColors.categoryMess, '48%'),
          const SizedBox(height: 12),
          _buildCategoryBar('Restaurants & Food', 0.35, AppColors.categoryRestaurant, '35%'),
          const SizedBox(height: 12),
          _buildCategoryBar('Gadgets & Electronics', 0.17, AppColors.categoryGadget, '17%'),
        ],
      ),
    );
  }

  Widget _buildCategoryBar(String label, double pct, Color color, String pctText) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
            Text(pctText, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: pct,
            minHeight: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  Widget _buildTopReviewsSection() {
    return GlassContainer(
      blur: 16,
      opacity: 0.15,
      padding: const EdgeInsets.all(18),
      borderRadius: BorderRadius.circular(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Most Impactful Reviews',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          _topReviewTile('Nasirabad Boys Mess', '132 Upvotes', '4.4 ★', AppColors.categoryMess),
          const Divider(height: 20, color: Colors.white12),
          _topReviewTile('Kacchi Bhai GEC', '214 Upvotes', '4.6 ★', AppColors.categoryRestaurant),
          const Divider(height: 20, color: Colors.white12),
          _topReviewTile('Xiaomi Redmi Buds 5', '87 Upvotes', '4.0 ★', AppColors.categoryGadget),
        ],
      ),
    );
  }

  Widget _topReviewTile(String title, String subtitle, String rating, Color catColor) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: catColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.star_outline_rounded, color: catColor, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 11),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.star.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            rating,
            style: const TextStyle(color: AppColors.star, fontWeight: FontWeight.w800, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

class _PerformanceChartPainter extends CustomPainter {
  final Color primaryColor;
  final Color secondaryColor;

  _PerformanceChartPainter({
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final points = [
      Offset(0, size.height * 0.75),
      Offset(size.width * 0.25, size.height * 0.50),
      Offset(size.width * 0.50, size.height * 0.65),
      Offset(size.width * 0.75, size.height * 0.25),
      Offset(size.width, size.height * 0.15),
    ];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < points.length - 1; i++) {
      final p1 = points[i];
      final p2 = points[i + 1];
      final controlPoint1 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p1.dy);
      final controlPoint2 = Offset(p1.dx + (p2.dx - p1.dx) / 2, p2.dy);
      path.cubicTo(
        controlPoint1.dx,
        controlPoint1.dy,
        controlPoint2.dx,
        controlPoint2.dy,
        p2.dx,
        p2.dy,
      );
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          primaryColor.withValues(alpha: 0.35),
          primaryColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = primaryColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final nodePaint = Paint()..color = Colors.white;
    final outerNodePaint = Paint()..color = primaryColor;

    for (final p in points) {
      canvas.drawCircle(p, 6, outerNodePaint);
      canvas.drawCircle(p, 3, nodePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
