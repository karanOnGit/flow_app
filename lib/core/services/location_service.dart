import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class LocationService {
  static const LatLng defaultLocation = LatLng(37.7749, -122.4194); // San Francisco Default

  /// Checks and requests GPS location permission, returning true if granted.
  static Future<bool> handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  /// Retrieves the user's current GPS coordinates with timeout and fallback
  static Future<LatLng> getCurrentGpsLocation() async {
    try {
      final hasPermission = await handleLocationPermission();
      if (!hasPermission) {
        return defaultLocation;
      }

      final lastKnown = await Geolocator.getLastKnownPosition();

      try {
        final position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 4),
          ),
        );
        return LatLng(position.latitude, position.longitude);
      } catch (_) {
        if (lastKnown != null) {
          return LatLng(lastKnown.latitude, lastKnown.longitude);
        }
      }

      if (lastKnown != null) {
        return LatLng(lastKnown.latitude, lastKnown.longitude);
      }
      return defaultLocation;
    } catch (_) {
      return defaultLocation;
    }
  }

  /// Reverse geocodes coordinates to a human-readable street address using OpenStreetMap Nominatim
  static Future<String> reverseGeocode(LatLng location) async {
    try {
      final uri = Uri.parse(
        'https://nominatim.openstreetmap.org/reverse?format=json&lat=${location.latitude}&lon=${location.longitude}&zoom=18&addressdetails=1',
      );

      final response = await http.get(
        uri,
        headers: {
          'User-Agent': 'FlowApp-RideHailing/1.0 (contact@flow.app)',
        },
      ).timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is Map<String, dynamic>) {
          final address = data['address'] as Map<String, dynamic>?;
          if (address != null) {
            final road = address['road'] ?? address['pedestrian'] ?? address['suburb'] ?? '';
            final houseNumber = address['house_number'] ?? '';
            final city = address['city'] ?? address['town'] ?? address['village'] ?? address['city_district'] ?? '';

            final parts = <String>[];
            if (houseNumber.toString().isNotEmpty) parts.add(houseNumber.toString());
            if (road.toString().isNotEmpty) parts.add(road.toString());
            if (city.toString().isNotEmpty) parts.add(city.toString());

            if (parts.isNotEmpty) {
              return parts.join(', ');
            }
          }
          final displayName = data['display_name'] as String?;
          if (displayName != null && displayName.isNotEmpty) {
            final tokens = displayName.split(',');
            return tokens.take(3).join(',').trim();
          }
        }
      }
    } catch (_) {
      // Fallback
    }

    return 'Current Location (${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)})';
  }
}
