import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/directions_service.dart';
import 'place_detail_screen.dart';

class _MapPlace {
  final String id;
  final String name;
  final String area;
  final String category;
  final double rating;
  final int reviewCount;
  final String price;
  final String topReviewSnippet;
  final LatLng location;

  const _MapPlace({
    required this.id,
    required this.name,
    required this.area,
    required this.category,
    required this.rating,
    required this.reviewCount,
    required this.price,
    required this.topReviewSnippet,
    required this.location,
  });

  double distanceTo(LatLng point) {
    const Distance distance = Distance();
    return distance.as(LengthUnit.Meter, point, location);
  }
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
  final TextEditingController _searchCtrl = TextEditingController();

  static const LatLng _cuCampusLatLng = LatLng(22.4716, 91.7877);

  static const List<_MapPlace> _allPlaces = [
    _MapPlace(
      id: 'p1',
      name: 'Shams Mess',
      area: 'Zakir Hossain Road',
      category: 'Mess',
      rating: 4.8,
      reviewCount: 120,
      price: '৳ 3,400/mo',
      topReviewSnippet: 'Clean rooms and good food quality near campus.',
      location: LatLng(22.3615, 91.8210),
    ),
    _MapPlace(
      id: 'p2',
      name: 'CU Food Court',
      area: 'University Area',
      category: 'Restaurant',
      rating: 4.2,
      reviewCount: 98,
      price: '৳ 120/meal',
      topReviewSnippet: 'Affordable meals and hot parathas between classes.',
      location: LatLng(22.4716, 91.7877),
    ),
    _MapPlace(
      id: 'p3',
      name: 'Laptop Studio CU',
      area: 'Reazuddin Bazar',
      category: 'Gadget',
      rating: 4.9,
      reviewCount: 85,
      price: 'Refurbished Deals',
      topReviewSnippet: 'Fast SSD upgrade and reliable laptop repairs.',
      location: LatLng(22.3500, 91.8320),
    ),
    _MapPlace(
      id: 'p4',
      name: 'Green Life Mess',
      area: '2 No. Gate',
      category: 'Mess',
      rating: 4.5,
      reviewCount: 92,
      price: '৳ 2,800/mo',
      topReviewSnippet: '24/7 water supply & high-speed Wi-Fi.',
      location: LatLng(22.4680, 91.7920),
    ),
    _MapPlace(
      id: 'p5',
      name: 'Nasirabad Boys Mess',
      area: 'Nasirabad, Chattogram',
      category: 'Mess',
      rating: 4.4,
      reviewCount: 64,
      price: '৳ 3,000/mo',
      topReviewSnippet: 'Cooperative mess owner and daily fresh fish curry.',
      location: LatLng(22.3600, 91.8200),
    ),
    _MapPlace(
      id: 'p6',
      name: 'Kacchi Bhai GEC',
      area: 'GEC Circle',
      category: 'Restaurant',
      rating: 5.0,
      reviewCount: 150,
      price: '৳ 220/plate',
      topReviewSnippet: 'Best mutton biryani with generous portions.',
      location: LatLng(22.3585, 91.8220),
    ),
    _MapPlace(
      id: 'p7',
      name: 'Prabartak Girls Mess',
      area: 'Prabartak',
      category: 'Mess',
      rating: 4.6,
      reviewCount: 78,
      price: '৳ 3,200/mo',
      topReviewSnippet: 'CCTV security, clean environment, & study room.',
      location: LatLng(22.3620, 91.8280),
    ),
    _MapPlace(
      id: 'p8',
      name: 'Al-Madina Mess',
      area: 'University Area',
      category: 'Mess',
      rating: 4.0,
      reviewCount: 45,
      price: '৳ 2,200/mo',
      topReviewSnippet: 'Budget friendly mess right next to main gate.',
      location: LatLng(22.4740, 91.7890),
    ),
  ];

  late LatLng _currentSearchCenter;
  String _currentLocationName = 'CU Campus & Surroundings';
  _MapPlace? _selectedPlace;
  String _searchQuery = '';

  bool _isApiQuerying = false;
  String? _lastApiGeocodeResult;

  static const Map<String, LatLng> _quickLocations = {
    'CU Campus': LatLng(22.4716, 91.7877),
    '2 No. Gate': LatLng(22.4735, 91.7820),
    'GEC Circle': LatLng(22.3585, 91.8220),
    'Nasirabad': LatLng(22.3600, 91.8200),
    'Prabartak': LatLng(22.3620, 91.8280),
  };

  @override
  void initState() {
    super.initState();
    _currentSearchCenter = widget.initialLocation ?? _cuCampusLatLng;
    if (widget.selectedPlaceName != null) {
      _searchCtrl.text = widget.selectedPlaceName!;
      _currentLocationName = widget.selectedPlaceName!;
      final match = _allPlaces.firstWhere(
        (p) => p.name.toLowerCase() == widget.selectedPlaceName!.toLowerCase(),
        orElse: () => _allPlaces.first,
      );
      _selectedPlace = match;
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  /// REAL-TIME MAP API QUERY (OpenStreetMap Nominatim Geocoding API)
  Future<void> _executeRealtimeLocationApiQuery(String query) async {
    if (query.trim().isEmpty) return;

    setState(() => _isApiQuerying = true);

    try {
      final String encoded = Uri.encodeComponent('$query, Chattogram, Bangladesh');
      final uri = Uri.parse('https://nominatim.openstreetmap.org/search?q=$encoded&format=json&limit=1');

      final response = await http.get(
        uri,
        headers: {'User-Agent': 'ReviewBoxApp/1.0 (com.reviewbox.app)'},
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final first = data.first;
          final double lat = double.parse(first['lat'].toString());
          final double lon = double.parse(first['lon'].toString());
          final String displayName = first['display_name'].toString();

          final newLocation = LatLng(lat, lon);
          if (!mounted) return;

          setState(() {
            _currentSearchCenter = newLocation;
            _currentLocationName = query;
            _lastApiGeocodeResult = displayName;
            _isApiQuerying = false;
          });

          _mapController.move(newLocation, 16.2);

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.cloud_done_rounded, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '🌐 Real-time Map API Query Executed!\nOSM Returned: ${lat.toStringAsFixed(4)}°N, ${lon.toStringAsFixed(4)}°E',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              duration: const Duration(seconds: 3),
            ),
          );
          return;
        }
      }
    } catch (e) {
      debugPrint('Real-time Map API query exception: $e');
    }

    if (!mounted) return;
    setState(() => _isApiQuerying = false);
  }

  /// REAL-TIME REVERSE GEOCODING API QUERY (lat, lon -> address)
  Future<void> _executeReverseGeocodeApiQuery(LatLng point) async {
    setState(() => _isApiQuerying = true);

    try {
      final uri = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse?lat=${point.latitude}&lon=${point.longitude}&format=json');

      final response = await http.get(
        uri,
        headers: {'User-Agent': 'ReviewBoxApp/1.0 (com.reviewbox.app)'},
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String displayName = data['display_name'] ?? 'Chattogram Campus Region';

        if (!mounted) return;
        setState(() {
          _lastApiGeocodeResult = displayName;
          _isApiQuerying = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.gps_fixed_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '🌐 Real-time GPS API Queried!\nLocation: $displayName',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
            duration: const Duration(seconds: 3),
          ),
        );
        return;
      }
    } catch (_) {}

    if (!mounted) return;
    setState(() => _isApiQuerying = false);
  }

  void _onLocationSelected(String name, LatLng location) {
    setState(() {
      _currentSearchCenter = location;
      _currentLocationName = name;
      _searchCtrl.text = name;
      _selectedPlace = null;
    });
    _mapController.move(location, 16.2);
    _executeReverseGeocodeApiQuery(location);
  }

  List<_MapPlace> _getNearbyReviewedPlaces() {
    List<_MapPlace> list = List.from(_allPlaces);

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list.where((p) => p.name.toLowerCase().contains(q) || p.area.toLowerCase().contains(q) || p.category.toLowerCase().contains(q)).toList();
    }

    list.sort((a, b) => a.distanceTo(_currentSearchCenter).compareTo(b.distanceTo(_currentSearchCenter)));
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nearby = _getNearbyReviewedPlaces();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.selectedPlaceName ?? 'Location & Nearby Reviews'),
        elevation: 0,
        actions: [
          IconButton(
            icon: _isApiQuerying
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                : const Icon(Icons.my_location_rounded),
            onPressed: () {
              _mapController.move(_currentSearchCenter, 16.0);
              _executeReverseGeocodeApiQuery(_currentSearchCenter);
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          // 1. OPENSTREETMAP INTERACTIVE MAP (LIVE HTTP MAP TILE SERVICE)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentSearchCenter,
              initialZoom: 16.0,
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
                  // Actual Location Search Center Pin
                  Marker(
                    point: _currentSearchCenter,
                    width: 60,
                    height: 60,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.22),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.info, width: 2),
                      ),
                      child: const Center(
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: AppColors.info,
                          child: Icon(Icons.my_location_rounded, size: 12, color: Colors.white),
                        ),
                      ),
                    ),
                  ),

                  // Nearby Reviewed Places Pins
                  ..._allPlaces.map((p) {
                    final isSelected = _selectedPlace?.id == p.id;
                    return Marker(
                      point: p.location,
                      width: isSelected ? 58 : 44,
                      height: isSelected ? 58 : 44,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedPlace = isSelected ? null : p;
                          });
                          _mapController.move(p.location, 16.5);
                        },
                        child: AnimatedScale(
                          scale: isSelected ? 1.25 : 1.0,
                          duration: const Duration(milliseconds: 180),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary : AppColors.forCategory(p.category),
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black38,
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

          // 2. TOP LOCATION SEARCH BAR & QUICK CHIPS
          Positioned(
            top: 12,
            left: 14,
            right: 14,
            child: Column(
              children: [
                // Location Search Box with Real-time API query trigger
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.primary.withValues(alpha: 0.3), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => _executeRealtimeLocationApiQuery(_searchCtrl.text),
                        child: _isApiQuerying
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                              )
                            : const Icon(Icons.search_rounded, color: AppColors.primary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          onChanged: (val) {
                            setState(() => _searchQuery = val);
                          },
                          onSubmitted: (val) => _executeRealtimeLocationApiQuery(val),
                          decoration: const InputDecoration(
                            hintText: 'Search location (press enter for live API query)...',
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.travel_explore_rounded, color: AppColors.primary, size: 20),
                        tooltip: 'Execute Real-time Map API Query',
                        onPressed: () => _executeRealtimeLocationApiQuery(_searchCtrl.text),
                      ),
                      if (_searchCtrl.text.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            _searchCtrl.clear();
                            setState(() => _searchQuery = '');
                          },
                          child: const Icon(Icons.close_rounded, size: 18, color: Colors.grey),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),

                // Quick Location Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _quickLocations.entries.map((entry) {
                      final name = entry.key;
                      final loc = entry.value;
                      final selected = _currentLocationName == name;
                      return Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ActionChip(
                          avatar: Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: selected ? Colors.white : AppColors.primary,
                          ),
                          label: Text(name),
                          backgroundColor: selected
                              ? AppColors.primary
                              : theme.colorScheme.surface.withValues(alpha: 0.95),
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : AppColors.lightTextPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 11.5,
                          ),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          onPressed: () => _onLocationSelected(name, loc),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          // 3. BOTTOM PANEL: NEARBY REVIEWED PLACES CAROUSEL / SHEET
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _selectedPlace != null
                  ? _buildSelectedPlaceCard(theme, _selectedPlace!)
                  : _buildNearbySheet(theme, nearby),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearbySheet(ThemeData theme, List<_MapPlace> nearby) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.38,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Center(
            child: Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: theme.dividerColor,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Actual Location Header & GPS Info
          Row(
            children: [
              const Icon(Icons.explore_rounded, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nearby Reviewed Spots',
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    Text(
                      _lastApiGeocodeResult ??
                          'GPS: ${_currentSearchCenter.latitude.toStringAsFixed(4)}° N, ${_currentSearchCenter.longitude.toStringAsFixed(4)}° E',
                      style: const TextStyle(fontSize: 10.5, color: Colors.grey, fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${nearby.length} found',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Nearby Reviewed Places List
          Expanded(
            child: ListView.separated(
              itemCount: nearby.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final p = nearby[i];
                final distMeters = p.distanceTo(_currentSearchCenter);
                final distText = distMeters < 1000
                    ? '${distMeters.round()}m away'
                    : '${(distMeters / 1000).toStringAsFixed(1)}km away';

                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 2),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.forCategory(p.category).withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.storefront_rounded, color: AppColors.forCategory(p.category), size: 22),
                  ),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(
                          p.name,
                          style: theme.textTheme.titleMedium?.copyWith(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.star.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star_rounded, size: 12, color: AppColors.star),
                            const SizedBox(width: 2),
                            Text(
                              '${p.rating}',
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '📍 $distText · ${p.area} · ${p.price}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.primary, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '"${p.topReviewSnippet}"',
                        style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  onTap: () {
                    setState(() => _selectedPlace = p);
                    _mapController.move(p.location, 16.5);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedPlaceCard(ThemeData theme, _MapPlace p) {
    final distMeters = p.distanceTo(_currentSearchCenter);
    final distText = distMeters < 1000
        ? '${distMeters.round()}m away'
        : '${(distMeters / 1000).toStringAsFixed(1)}km away';

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: AppColors.forCategory(p.category).withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.storefront_rounded,
                  color: AppColors.forCategory(p.category),
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text(
                      '📍 $distText · ${p.area}',
                      style: const TextStyle(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _selectedPlace = null),
                child: const Icon(Icons.close_rounded, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '"${p.topReviewSnippet}"',
            style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    DirectionsService.openGoogleMapsDirections(
                      placeName: p.name,
                      area: p.area,
                      location: p.location,
                    );
                  },
                  icon: const Icon(Icons.directions_rounded),
                  label: const Text('Directions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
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
                  icon: const Icon(Icons.rate_review_rounded),
                  label: const Text('View Place'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
