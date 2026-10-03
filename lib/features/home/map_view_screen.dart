import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';
import 'place_detail_screen.dart';

class _MapPlace {
  final String name, area, category;
  final double rating;
  final int reviewCount;
  final Offset position; // fractional 0.0–1.0 position on the map area

  const _MapPlace(this.name, this.area, this.category, this.rating, this.reviewCount, this.position);
}

/// A stylized placeholder map (no real GPS/tiles) so the app has a working
/// "Nearby" experience without needing a Google Maps API key yet.
/// Swap the CustomPaint area for GoogleMap() once google_maps_flutter +
/// an API key are set up.
class MapViewScreen extends StatefulWidget {
  const MapViewScreen({super.key});

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  static const _places = [
    _MapPlace('Shams Mess', 'Zakir Hossain Road', 'Mess', 4.3, 120, Offset(0.30, 0.35)),
    _MapPlace('CU Food Court', 'University Area', 'Restaurant', 4.1, 98, Offset(0.62, 0.28)),
    _MapPlace('Laptop Studio CU', 'Gadget Store', 'Gadget', 4.5, 85, Offset(0.45, 0.60)),
    _MapPlace('Green Life Mess', '2 No. Gate', 'Mess', 4.5, 92, Offset(0.72, 0.68)),
  ];

  _MapPlace? _selected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Nearby Places')),
      body: Stack(
        children: [
          _buildMapArea(context),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _selected == null
                  ? _buildListSheet(theme)
                  : _buildSelectedCard(theme, _selected!),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMapArea(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          color: const Color(0xFFE7F3EF),
          child: Stack(
            children: [
              CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: _GridPainter(),
              ),
              ..._places.map((p) {
                final selected = _selected == p;
                return Positioned(
                  left: p.position.dx * constraints.maxWidth - 18,
                  top: p.position.dy * constraints.maxHeight - 36,
                  child: GestureDetector(
                    onTap: () => setState(() => _selected = selected ? null : p),
                    child: AnimatedScale(
                      scale: selected ? 1.25 : 1.0,
                      duration: const Duration(milliseconds: 150),
                      child: Icon(
                        Icons.location_on_rounded,
                        color: selected ? AppColors.primary : AppColors.forCategory(p.category),
                        size: 38,
                      ),
                    ),
                  ),
                );
              }),
              // "You are here" marker
              Positioned(
                left: constraints.maxWidth * 0.5 - 8,
                top: constraints.maxHeight * 0.45 - 8,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: AppColors.info,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                    boxShadow: [BoxShadow(color: AppColors.info.withOpacity(0.4), blurRadius: 8)],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildListSheet(ThemeData theme) {
    return Container(
      key: const ValueKey('list'),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.32),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: theme.dividerColor, borderRadius: BorderRadius.circular(8))),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              itemCount: _places.length,
              itemBuilder: (_, i) => _buildRow(theme, _places[i]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedCard(ThemeData theme, _MapPlace p) {
    return Container(
      key: const ValueKey('card'),
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 16, offset: const Offset(0, 6))],
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlaceDetailScreen(
              name: p.name, area: p.area, category: p.category, rating: p.rating, reviewCount: p.reviewCount,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.forCategory(p.category).withOpacity(0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.storefront_rounded, color: AppColors.forCategory(p.category)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: theme.textTheme.titleMedium),
                  Text('${p.area} · ${p.rating} ★ (${p.reviewCount})', style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(ThemeData theme, _MapPlace p) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(Icons.location_on_rounded, color: AppColors.forCategory(p.category)),
      title: Text(p.name, style: theme.textTheme.titleMedium),
      subtitle: Text('${p.area} · ${p.rating} ★ (${p.reviewCount})', style: theme.textTheme.bodyMedium),
      onTap: () => setState(() => _selected = p),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary.withOpacity(0.06)
      ..strokeWidth = 1;
    const step = 32.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}