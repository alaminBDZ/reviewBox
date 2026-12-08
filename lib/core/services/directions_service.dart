import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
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
  // Reference campus center (University of Chittagong Campus)
  static const LatLng cuCampusCenter = LatLng(22.4716, 91.7877);

  // Database of verified GPS coordinates across Chattogram & CU Campus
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

  /// Query OpenStreetMap Nominatim Geocoding API live over HTTP
  static Future<LatLng?> fetchRealGpsFromOSM(String placeName, {String? area}) async {
    try {
      final String query = '$placeName, ${area ?? "Chattogram, Bangladesh"}';
      final Uri uri = Uri.parse('https://nominatim.openstreetmap.org/search?q=${Uri.encodeComponent(query)}&format=json&limit=1');

      final response = await http.get(
        uri,
        headers: {'User-Agent': 'ReviewBoxApp/1.0 (com.reviewbox.app)'},
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          final double lat = double.parse(data.first['lat'].toString());
          final double lon = double.parse(data.first['lon'].toString());
          debugPrint('DirectionsService: Fetched real API GPS for $placeName -> ($lat, $lon)');
          return LatLng(lat, lon);
        }
      }
    } catch (e) {
      debugPrint('OSM Geocoding API Error: $e');
    }
    return null;
  }

  /// Get real GPS coordinates asynchronously from API first, then fallback
  static Future<LatLng> getCoordinatesAsync(String placeName, {String? area}) async {
    final apiGps = await fetchRealGpsFromOSM(placeName, area: area);
    if (apiGps != null) {
      return apiGps;
    }
    return getCoordinates(placeName, area: area);
  }

  /// Get fallback coordinates for known places
  static LatLng getCoordinates(String placeName, {String? area}) {
    final key = placeName.trim().toLowerCase();
    if (_knownPlaces.containsKey(key)) {
      return _knownPlaces[key]!.location;
    }
    for (final entry in _knownPlaces.entries) {
      if (key.contains(entry.key) || entry.key.contains(key)) {
        return entry.value.location;
      }
    }
    return cuCampusCenter;
  }

  /// Calculate exact mathematical distance in meters using Haversine formula
  static int getExactDistanceInMeters(String placeName, {LatLng? fromLocation, LatLng? placeLocation}) {
    final destination = placeLocation ?? getCoordinates(placeName);
    final start = fromLocation ?? cuCampusCenter;

    const Distance distance = Distance();
    return distance.as(LengthUnit.Meter, start, destination).round();
  }

  /// Calculate real human readable distance in meters/kilometers
  static String calculateRealDistance(String placeName, {LatLng? fromLocation, LatLng? placeLocation}) {
    final int meters = getExactDistanceInMeters(placeName, fromLocation: fromLocation, placeLocation: placeLocation);

    if (meters == 0) {
      return 'On Campus (0 meters)';
    } else if (meters < 1000) {
      return '$meters meters away from CU Campus';
    } else {
      final double km = meters / 1000;
      return '$meters meters (${km.toStringAsFixed(1)} km) away';
    }
  }

  /// Open real turn-by-turn Google Maps navigation directions
  static Future<bool> openGoogleMapsDirections({
    required String placeName,
    String? area,
    LatLng? location,
  }) async {
    final LatLng dest = location ?? await getCoordinatesAsync(placeName, area: area);
    final String query = Uri.encodeComponent('$placeName, ${area ?? "Chattogram, Bangladesh"}');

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
