import 'package:permission_handler/permission_handler.dart';
import 'package:logger/logger.dart';

/// Service for handling app permissions
class PermissionService {
  static final Logger _logger = Logger();

  /// Request camera permission
  static Future<bool> requestCamera() async {
    try {
      final status = await Permission.camera.request();
      if (status.isGranted) {
        _logger.i('Camera permission granted');
        return true;
      } else if (status.isPermanentlyDenied) {
        _logger.w('Camera permission permanently denied');
        await openAppSettings();
        return false;
      }
      _logger.w('Camera permission denied');
      return false;
    } catch (e) {
      _logger.e('Error requesting camera permission: $e');
      return false;
    }
  }

  /// Request photo library permission
  static Future<bool> requestPhotos() async {
    try {
      final status = await Permission.photos.request();
      if (status.isGranted) {
        _logger.i('Photos permission granted');
        return true;
      } else if (status.isPermanentlyDenied) {
        _logger.w('Photos permission permanently denied');
        await openAppSettings();
        return false;
      }
      _logger.w('Photos permission denied');
      return false;
    } catch (e) {
      _logger.e('Error requesting photos permission: $e');
      return false;
    }
  }

  /// Request storage permission (for Android)
  static Future<bool> requestStorage() async {
    try {
      final status = await Permission.storage.request();
      if (status.isGranted) {
        _logger.i('Storage permission granted');
        return true;
      } else if (status.isPermanentlyDenied) {
        _logger.w('Storage permission permanently denied');
        await openAppSettings();
        return false;
      }
      _logger.w('Storage permission denied');
      return false;
    } catch (e) {
      _logger.e('Error requesting storage permission: $e');
      return false;
    }
  }

  /// Request notification permission
  static Future<bool> requestNotifications() async {
    try {
      final status = await Permission.notification.request();
      if (status.isGranted) {
        _logger.i('Notification permission granted');
        return true;
      } else if (status.isPermanentlyDenied) {
        _logger.w('Notification permission permanently denied');
        await openAppSettings();
        return false;
      }
      _logger.w('Notification permission denied');
      return false;
    } catch (e) {
      _logger.e('Error requesting notification permission: $e');
      return false;
    }
  }

  /// Check if permission is granted
  static Future<bool> isGranted(Permission permission) async {
    final status = await permission.status;
    return status.isGranted;
  }

  /// Request multiple permissions
  static Future<Map<Permission, PermissionStatus>> requestMultiple(
    List<Permission> permissions,
  ) async {
    return await permissions.request();
  }

  /// Check all required permissions for KYC
  static Future<bool> checkKYCPermissions() async {
    final cameraGranted = await isGranted(Permission.camera);
    final photosGranted = await isGranted(Permission.photos);
    return cameraGranted && photosGranted;
  }

  /// Request all required permissions for KYC
  static Future<bool> requestKYCPermissions() async {
    final cameraGranted = await requestCamera();
    final photosGranted = await requestPhotos();
    return cameraGranted && photosGranted;
  }
}
