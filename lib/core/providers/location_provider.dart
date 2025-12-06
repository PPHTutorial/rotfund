import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/ip_geolocation_service.dart';
import '../services/location_service.dart';
import 'package:geolocator/geolocator.dart';

/// Location data provider with GPS coordinates
final locationProvider = FutureProvider<IPGeolocationData?>((ref) async {
  // Try to get GPS coordinates first
  Position? gpsPosition;
  try {
    gpsPosition = await LocationService.getCurrentPosition(
      accuracy: LocationAccuracy.high,
    );
  } catch (e) {
    // If GPS fails, continue without it
  }

  // Fetch location data with GPS coordinates if available
  return await IPGeolocationService.fetchLocationDataFromServer(
    latitude: gpsPosition?.latitude,
    longitude: gpsPosition?.longitude,
  );
});
