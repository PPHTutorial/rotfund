import 'package:geolocator/geolocator.dart';
import 'package:logger/logger.dart';

final _logger = Logger();

/// Service for getting device GPS location
class LocationService {
  /// Check if location services are enabled
  static Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  /// Check location permissions
  static Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  /// Request location permissions
  static Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }

  /// Get current position with high accuracy
  static Future<Position?> getCurrentPosition({
    LocationAccuracy accuracy = LocationAccuracy.high,
  }) async {
    try {
      // Check if location services are enabled
      bool serviceEnabled = await isLocationServiceEnabled();
      if (!serviceEnabled) {
        _logger.w('Location services are disabled');
        return null;
      }

      // Check permissions
      LocationPermission permission = await checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await requestPermission();
        if (permission == LocationPermission.denied) {
          _logger.w('Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _logger.w('Location permissions are permanently denied');
        return null;
      }

      // Get current position with high accuracy
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: accuracy,
        timeLimit: const Duration(seconds: 10), // 10 second timeout
      );

      _logger.i(
        'GPS position obtained: lat=${position.latitude}, lon=${position.longitude}, accuracy=${position.accuracy}',
      );

      return position;
    } catch (e) {
      _logger.e('Error getting GPS position: $e');
      return null;
    }
  }

  /// Get last known position (cached)
  static Future<Position?> getLastKnownPosition() async {
    try {
      Position? position = await Geolocator.getLastKnownPosition();
      if (position != null) {
        _logger.i(
          'Last known position obtained: lat=${position.latitude}, lon=${position.longitude}',
        );
      }
      return position;
    } catch (e) {
      _logger.e('Error getting last known position: $e');
      return null;
    }
  }
}
