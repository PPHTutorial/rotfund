import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:camera/camera.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import '../services/firebase_service.dart';
import '../services/permission_service.dart';

/// KYC Service for handling selfie, ID, and document verification
class KYCService {
  static final Logger _logger = Logger();
  static final ImagePicker _imagePicker = ImagePicker();

  /// Capture selfie using camera
  static Future<XFile?> captureSelfie() async {
    try {
      final hasPermission = await PermissionService.requestCamera();
      if (!hasPermission) {
        _logger.w('Camera permission denied');
        return null;
      }

      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 85,
      );

      if (image != null) {
        _logger.i('Selfie captured successfully');
        return image;
      }

      return null;
    } catch (e) {
      _logger.e('Error capturing selfie: $e');
      return null;
    }
  }

  /// Pick ID document from gallery
  static Future<XFile?> pickIDDocument() async {
    try {
      final hasPermission = await PermissionService.requestPhotos();
      if (!hasPermission) {
        _logger.w('Photos permission denied');
        return null;
      }

      final image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (image != null) {
        _logger.i('ID document picked successfully');
        return image;
      }

      return null;
    } catch (e) {
      _logger.e('Error picking ID document: $e');
      return null;
    }
  }

  /// Capture ID document using camera
  static Future<XFile?> captureIDDocument() async {
    try {
      final hasPermission = await PermissionService.requestCamera();
      if (!hasPermission) {
        _logger.w('Camera permission denied');
        return null;
      }

      final image = await _imagePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        imageQuality: 90,
      );

      if (image != null) {
        _logger.i('ID document captured successfully');
        return image;
      }

      return null;
    } catch (e) {
      _logger.e('Error capturing ID document: $e');
      return null;
    }
  }

  /// Upload KYC document to Firebase Storage
  static Future<String?> uploadKYCDocument({
    required XFile file,
    required String documentType, // 'selfie', 'id_front', 'id_back'
  }) async {
    try {
      final user = FirebaseService.auth.currentUser;
      if (user == null) {
        _logger.e('User not authenticated');
        return null;
      }

      final fileName =
          '${user.uid}_${documentType}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final ref = FirebaseService.storage
          .ref()
          .child('kyc')
          .child(user.uid)
          .child(fileName);

      final uploadTask = ref.putFile(File(file.path));
      final snapshot = await uploadTask;
      final downloadUrl = await snapshot.ref.getDownloadURL();

      _logger.i('KYC document uploaded: $documentType');
      return downloadUrl;
    } catch (e) {
      _logger.e('Error uploading KYC document: $e');
      return null;
    }
  }

  /// Submit KYC verification
  static Future<bool> submitKYC({
    required String selfieUrl,
    required String idFrontUrl,
    String? idBackUrl,
    Map<String, dynamic>? additionalData,
  }) async {
    try {
      final user = FirebaseService.auth.currentUser;
      if (user == null) {
        _logger.e('User not authenticated');
        return false;
      }

      final kycData = {
        'userId': user.uid,
        'selfieUrl': selfieUrl,
        'idFrontUrl': idFrontUrl,
        'idBackUrl': idBackUrl,
        'status': 'pending',
        'submittedAt': FieldValue.serverTimestamp(),
        'additionalData': additionalData ?? {},
      };

      await FirebaseService.firestore
          .collection('kyc_verifications')
          .doc(user.uid)
          .set(kycData, SetOptions(merge: true));

      // Update user document
      await FirebaseService.firestore.collection('users').doc(user.uid).update({
        'kycStatus': 'pending',
        'kycSubmittedAt': FieldValue.serverTimestamp(),
      });

      _logger.i('KYC verification submitted successfully');
      return true;
    } catch (e) {
      _logger.e('Error submitting KYC: $e');
      return false;
    }
  }

  /// Get KYC status
  static Future<Map<String, dynamic>?> getKYCStatus() async {
    try {
      final user = FirebaseService.auth.currentUser;
      if (user == null) {
        _logger.e('User not authenticated');
        return null;
      }

      final doc = await FirebaseService.firestore
          .collection('kyc_verifications')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        return doc.data();
      }

      return null;
    } catch (e) {
      _logger.e('Error getting KYC status: $e');
      return null;
    }
  }
}
