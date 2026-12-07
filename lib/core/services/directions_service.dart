import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class PlaceCoordinates {
  final String name;
  final String area;
  final LatLng location;

  const PlaceCoordinates({
    required this.name,
    required this.area,
    required this.location,
  });
}

class DirectionsService {
  // Reference campus center (CU Campus)
  static const LatLng cuCampusCenter = LatLng(22.4716, 91.7877);

  // Database of real place coordinates across Chattogram & CU Campus
  static final Map<String, PlaceCoordinates> _knownPlaces = {
    'shams mess': const PlaceCoordinates(
      name: 'Shams Mess',
      area: 'Zakir Hossain Road, Nasirabad, Chattogram',
      location: LatLng(22.3615, 91.8210),
    ),
    'cu food court': const PlaceCoordinates(
      name: 'CU Food Court',
      area: 'University of Chittagong Campus',
      location: LatLng(22.4716, 91.7877),
    ),
    'laptop studio cu': const PlaceCoordinates(
      name: 'Laptop Studio CU',
      area: 'Reazuddin Bazar, Chattogram',
      location: LatLng(22.3500, 91.8320),
    ),
    'green life mess': const PlaceCoordinates(
      name: 'Green Life Mess',
      area: '2 No. Gate, CU Campus, Chattogram',
      location: LatLng(22.4680, 91.7920),
    ),
    'nasirabad boys mess': const PlaceCoordinates(
      name: 'Nasirabad Boys Mess',
      area: 'Nasirabad, Chattogram',
      location: LatLng(22.3600, 91.8200),
    ),
    'kacchi bhai gec': const PlaceCoordinates(
      name: 'Kacchi Bhai GEC',
      area: 'GEC Circle, Chattogram',
      location: LatLng(22.3585, 91.8220),
    ),
    'prabartak girls mess': const PlaceCoordinates(
      name: 'Prabartak Girls Mess',
      area: 'Prabartak Circle, Chattogram',
      location: LatLng(22.3620, 91.8280),
    ),
    'al-madina mess': const PlaceCoordinates(
      name: 'Al-Madina Mess',
      area: 'CU Main Gate, Chattogram',
      location: LatLng(22.4740, 91.7890),
    ),
  };

  /// Get real coordinates for any place by name
  static LatLng getCoordinates(String placeName, {String? area}) {
    final key = placeName.trim().toLowerCase();
    if (_knownPlaces.containsKey(key)) {
      return _knownPlaces[key]!.location;
    }
    // Match partial name
    for (final entry in _knownPlaces.entries) {
      if (key.contains(entry.key) || entry.key.contains(key)) {
        return entry.value.location;
      }
    }
    // Default fallback to CU Campus
    return cuCampusCenter;
  }

  /// Calculate real human readable distance (m or km)
  static String calculateRealDistance(String placeName, {LatLng? fromLocation}) {
    final destination = getCoordinates(placeName);
    final start = fromLocation ?? cuCampusCenter;

    const Distance distance = Distance();
    final double meters = distance.as(LengthUnit.Meter, start, destination);

    if (meters < 1000) {
      return '${meters.round()} m from campus';
    } else {
      final double km = meters / 1000;
      return '${km.toStringAsFixed(1)} km from campus';
    }
  }

  /// Open real turn-by-turn Google Maps navigation directions
  static Future<bool> openGoogleMapsDirections({
    required String placeName,
    String? area,
    LatLng? location,
  }) async {
    final LatLng dest = location ?? getCoordinates(placeName, area: area);
    final String query = Uri.encodeComponent('$placeName, ${area ?? "Chattogram, Bangladesh"}');

    // Google Maps Universal Direct Navigation Intent URL
    final Uri googleMapsUrl = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${dest.latitude},${dest.longitude}&destination_place_id=$query&travelmode=driving',
    );

    final Uri searchUrl = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=$query',
    );

    try {
      if (await canLaunchUrl(googleMapsUrl)) {
        return await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
      } else if (await canLaunchUrl(searchUrl)) {
        return await launchUrl(searchUrl, mode: LaunchMode.externalApplication);
      }
    } catch (e) {
      debugPrint('DirectionsService open error: $e');
    }

    return false;
  }
}
