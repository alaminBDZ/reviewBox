import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import 'place_detail_screen.dart';

class _MapPlace {
  final String name, area, category;
  final double rating;
  final int reviewCount;
  final LatLng location;

  const _MapPlace(this.name, this.area, this.category, this.rating, this.reviewCount, this.location);
}

class MapViewScreen extends StatefulWidget {
  final LatLng? initialLocation;
  final String? selectedPlaceName;

  const MapViewScreen({
    super.key,
    this.initialLocation,
    this.selectedPlaceName,
  });

  @override
  State<MapViewScreen> createState() => _MapViewScreenState();
}

class _MapViewScreenState extends State<MapViewScreen> {
  final MapController _mapController = MapController();

  // Real GPS coordinates around University of Chittagong / Chattogram
  static const _places = [
    _MapPlace('Shams Mess', 'Zakir Hossain Road', 'Mess', 4.3, 120, LatLng(22.4716, 91.7877)),
    _MapPlace('CU Food Court', 'University Area', 'Restaurant', 4.1, 98, LatLng(22.4750, 91.7910)),
    _MapPlace('Laptop Studio CU', 'Gadget Store', 'Gadget', 4.5, 85, LatLng(22.4680, 91.7850)),
    _MapPlace('Green Life Mess', '2 No. Gate', 'Mess', 4.5, 92, LatLng(22.4735, 91.7820)),
    _MapPlace('Nasirabad Boys Mess', 'Nasirabad, Chattogram', 'Mess', 4.4, 64, LatLng(22.3600, 91.8200)),
    _MapPlace('Kacchi Bhai GEC', 'GEC Circle', 'Restaurant', 4.8, 150, LatLng(22.3585, 91.8220)),
    _MapPlace('Prabartak Girls Mess', 'Prabartak', 'Mess', 4.6, 78, LatLng(22.3620, 91.8280)),
    _MapPlace('Al-Madina Mess', 'University Area', 'Mess', 4.0, 45, LatLng(22.4740, 91.7890)),
  ];

  _MapPlace? _selected;

  @override
  void initState() {
    super.initState();
    if (widget.initialLocation != null) {
      final initialName = widget.selectedPlaceName ?? 'Selected Location';
      final found = _places.firstWhere(
        (p) => p.name.toLowerCase() == initialName.toLowerCase(),
        orElse: () => _MapPlace(
          initialName,
          'Tagged Location',
          'Spot',
          4.5,
          1,
          widget.initialLocation!,
        ),
      );
      _selected = found;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final centerLatLng = widget.initialLocation ?? const LatLng(22.4716, 91.7877);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.selectedPlaceName != null ? widget.selectedPlaceName! : 'Nearby Places (Real Map)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location_rounded),
            onPressed: () {
              // Recenter map on CU Campus or Initial Location
              _mapController.move(centerLatLng, 16.0);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // REAL OPENSTREETMAP INTERACTIVE MAP
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: centerLatLng,
              initialZoom: widget.initialLocation != null ? 16.5 : 15.0,
              minZoom: 10.0,
              maxZoom: 18.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.reviewbox.app',
              ),
              MarkerLayer(
                markers: [
                  // User / Target Location Pin
                  Marker(
                    point: centerLatLng,
                    width: 50,
                    height: 50,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.info, width: 2),
                      ),
                      child: const Center(
                        child: CircleAvatar(
                          radius: 8,
                          backgroundColor: AppColors.info,
                        ),
                      ),
                    ),
                  ),
                  // Places Markers
                  ..._places.map((p) {
                    final selected = _selected == p;
                    return Marker(
                      point: p.location,
                      width: selected ? 56 : 42,
                      height: selected ? 56 : 42,
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selected = selected ? null : p);
                          _mapController.move(p.location, 16.5);
                        },
                        child: AnimatedScale(
                          scale: selected ? 1.25 : 1.0,
                          duration: const Duration(milliseconds: 150),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.forCategory(p.category),
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.location_on_rounded,
                              color: Colors.white,
                              size: 26,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ],
          ),

          // Bottom Place Cards or Sheet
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

  Widget _buildListSheet(ThemeData theme) {
    return Container(
      key: const ValueKey('list'),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.32,
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.dividerColor,
              borderRadius: BorderRadius.circular(8),
            ),
          ),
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: InkWell(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PlaceDetailScreen(
              name: p.name,
              area: p.area,
              category: p.category,
              rating: p.rating,
              reviewCount: p.reviewCount,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.forCategory(p.category).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.storefront_rounded,
                color: AppColors.forCategory(p.category),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(p.name, style: theme.textTheme.titleMedium),
                  Text(
                    '${p.area} · ${p.rating} ★ (${p.reviewCount})',
                    style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                  ),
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
      leading: Icon(
        Icons.location_on_rounded,
        color: AppColors.forCategory(p.category),
      ),
      title: Text(p.name, style: theme.textTheme.titleMedium),
      subtitle: Text(
        '${p.area} · ${p.rating} ★ (${p.reviewCount})',
        style: theme.textTheme.bodyMedium,
      ),
      onTap: () {
        setState(() => _selected = p);
        _mapController.move(p.location, 16.5);
      },
    );
  }
}
