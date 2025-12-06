import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart';
import '../services/firebase_service.dart';
import '../services/sms_service.dart';
import '../utils/security_utils.dart';

/// User Management Service - Handles registration, login, profile, KYC, MoMo verification
class UserManagementService {
  static final Logger _logger = Logger();
  static final FirebaseAuth _auth = FirebaseService.auth;
  static final FirebaseFirestore _firestore = FirebaseService.firestore;

  /// Register user with phone or email
  static Future<Map<String, dynamic>?> register({
    String? email,
    String? phoneNumber,
    required String password,
    String? fullName,
    Map<String, dynamic>? locationData,
  }) async {
    try {
      UserCredential? userCredential;

      if (email != null) {
        // Email registration
        userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else if (phoneNumber != null) {
        // Phone registration - send OTP first
        // For now, we'll use email/password, but phone auth can be added
        throw UnimplementedError('Phone registration requires OTP flow');
      } else {
        throw ArgumentError('Either email or phoneNumber must be provided');
      }

      final user = userCredential.user;
      if (user == null) {
        throw Exception('User creation failed');
      }

      // Create user document with location data
      final userModel = UserModel(
        uid: user.uid,
        email: email,
        phoneNumber: phoneNumber,
        fullName: fullName,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        ipAddress: locationData?['ip'],
        isEu: locationData?['is_eu'],
        city: locationData?['city'],
        region: locationData?['region'],
        regionCode: locationData?['region_code'],
        regionType: locationData?['region_type'],
        countryName: locationData?['country_name'],
        countryCode: locationData?['country_code'],
        continentName: locationData?['continent_name'],
        continentCode: locationData?['continent_code'],
        latitude: locationData?['latitude']?.toDouble(),
        longitude: locationData?['longitude']?.toDouble(),
        postal: locationData?['postal'],
        callingCode: locationData?['calling_code'],
        flag: locationData?['flag'],
        emojiFlag: locationData?['emoji_flag'],
        emojiUnicode: locationData?['emoji_unicode'],
        languages: locationData?['languages'] != null
            ? List<Map<String, dynamic>>.from(locationData!['languages'])
            : null,
        currency: locationData?['currency'] as Map<String, dynamic>?,
        timeZone: locationData?['time_zone'] as Map<String, dynamic>?,
        residence: locationData?['residence'] as Map<String, dynamic>?,
        accuracyRadius: locationData?['accuracy_radius'] != null
            ? (locationData!['accuracy_radius'] as num).toDouble()
            : null,
      );

      await _firestore
          .collection('users')
          .doc(user.uid)
          .set(userModel.toFirestore());

      _logger.i('User registered successfully: uid=${user.uid}');

      return {'user': userModel, 'uid': user.uid};
    } catch (e) {
      _logger.e('Error registering user: $e');
      rethrow;
    }
  }

  /// Login with email/password or OTP
  static Future<Map<String, dynamic>?> login({
    String? email,
    String? phoneNumber,
    String? password,
    String? otp,
  }) async {
    try {
      UserCredential? userCredential;

      if (email != null && password != null) {
        // Email/password login
        userCredential = await _auth.signInWithEmailAndPassword(
          email: email,
          password: password,
        );
      } else if (phoneNumber != null && otp != null) {
        // OTP login - verify OTP
        // This requires Firebase Phone Auth setup
        throw UnimplementedError('OTP login requires phone auth setup');
      } else {
        throw ArgumentError('Invalid login credentials');
      }

      final user = userCredential.user;
      if (user == null) {
        throw Exception('Login failed');
      }

      // Update last login
      await _firestore.collection('users').doc(user.uid).update({
        'lastLoginAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Get user data
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userModel = UserModel.fromFirestore(userDoc);

      _logger.i('User logged in successfully: uid=${user.uid}');

      return {'user': userModel, 'uid': user.uid};
    } catch (e) {
      _logger.e('Error logging in: $e');
      rethrow;
    }
  }

  /// Send OTP for phone login
  static Future<bool> sendOTP(String phoneNumber) async {
    try {
      // Generate 6-digit OTP
      final otp = _generateOTP();

      // Store OTP in Firestore with expiration (5 minutes)
      await _firestore.collection('otp_verifications').doc(phoneNumber).set({
        'otp': SecurityUtils.hashString(otp), // Hash for security
        'expiresAt': Timestamp.fromDate(
          DateTime.now().add(const Duration(minutes: 5)),
        ),
        'attempts': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // Send SMS
      final success = await SMSService.sendOTP(
        phoneNumber: phoneNumber,
        otp: otp,
      );

      if (success) {
        _logger.i('OTP sent successfully: phoneNumber=$phoneNumber');
      }

      return success;
    } catch (e) {
      _logger.e('Error sending OTP: $e');
      return false;
    }
  }

  /// Verify OTP
  static Future<bool> verifyOTP(String phoneNumber, String otp) async {
    try {
      final otpDoc = await _firestore
          .collection('otp_verifications')
          .doc(phoneNumber)
          .get();

      if (!otpDoc.exists) {
        return false;
      }

      final data = otpDoc.data()!;
      final storedHash = data['otp'] as String;
      final expiresAt = (data['expiresAt'] as Timestamp).toDate();
      final attempts = data['attempts'] as int;

      // Check expiration
      if (DateTime.now().isAfter(expiresAt)) {
        await otpDoc.reference.delete();
        return false;
      }

      // Check attempts
      if (attempts >= 5) {
        await otpDoc.reference.delete();
        return false;
      }

      // Verify OTP
      final otpHash = SecurityUtils.hashString(otp);
      if (otpHash != storedHash) {
        await otpDoc.reference.update({'attempts': FieldValue.increment(1)});
        return false;
      }

      // OTP verified - delete it
      await otpDoc.reference.delete();
      return true;
    } catch (e) {
      _logger.e('Error verifying OTP: $e');
      return false;
    }
  }

  /// Verify MoMo number
  static Future<bool> verifyMoMoNumber({
    required String userId,
    required String momoNumber,
    required String provider, // MTN, Vodafone, AirtelTigo
  }) async {
    try {
      // Send verification SMS
      final success = await SMSService.sendSMS(
        phoneNumber: momoNumber,
        message:
            'Your Rotfund MoMo number verification code: ${_generateOTP()}. Valid for 5 minutes.',
      );

      if (success) {
        // Update user MoMo number (pending verification)
        await _firestore.collection('users').doc(userId).update({
          'momoNumber': momoNumber,
          'momoProvider': provider,
          'momoVerified': false, // Will be set to true after OTP verification
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      return success;
    } catch (e) {
      _logger.e('Error verifying MoMo number: $e');
      return false;
    }
  }

  /// Update user profile
  static Future<bool> updateProfile({
    required String userId,
    String? fullName,
    String? profilePictureUrl,
  }) async {
    try {
      final updates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (fullName != null) updates['fullName'] = fullName;
      if (profilePictureUrl != null)
        updates['profilePictureUrl'] = profilePictureUrl;

      await _firestore.collection('users').doc(userId).update(updates);

      _logger.i('Profile updated: userId=$userId');
      return true;
    } catch (e) {
      _logger.e('Error updating profile: $e');
      return false;
    }
  }

  /// Calculate and update trust score
  static Future<double> calculateTrustScore(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      if (!userDoc.exists) return 50.0;

      final user = UserModel.fromFirestore(userDoc);
      double score = 50.0; // Base score

      // Contribution streak bonus (max +30 points)
      score += (user.contributionStreak * 0.5).clamp(0, 30);

      // Default history penalty (max -40 points)
      if (user.hasDefaultHistory) {
        score -= 40;
      }

      // KYC bonus (+10 points)
      if (user.kycStatus == 'approved') {
        score += 10;
      }

      // MoMo verification bonus (+5 points)
      if (user.momoNumber != null) {
        score += 5;
      }

      // Clamp between 0 and 100
      score = score.clamp(0, 100);

      // Update user
      await _firestore.collection('users').doc(userId).update({
        'trustScore': score,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return score;
    } catch (e) {
      _logger.e('Error calculating trust score: $e');
      return 50.0;
    }
  }

  /// Update contribution streak
  static Future<void> updateContributionStreak(
    String userId,
    bool paidOnTime,
  ) async {
    try {
      if (paidOnTime) {
        await _firestore.collection('users').doc(userId).update({
          'contributionStreak': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Reset streak on default
        await _firestore.collection('users').doc(userId).update({
          'contributionStreak': 0,
          'hasDefaultHistory': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      // Recalculate trust score
      await calculateTrustScore(userId);
    } catch (e) {
      _logger.e('Error updating contribution streak: $e');
    }
  }

  /// Sign in with Google using Firebase Auth credentials
  static Future<Map<String, dynamic>?> signInWithGoogle() async {
    try {
      // Step 1: Get Google account using google_sign_in package
      final googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

      final googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        // User cancelled sign-in
        _logger.w('Google sign-in cancelled by user');
        return null;
      }

      // Step 2: Get authentication tokens from Google account
      final googleAuth = await googleUser.authentication;

      if (googleAuth.accessToken == null || googleAuth.idToken == null) {
        _logger.e('Failed to get Google authentication tokens');
        throw Exception('Failed to get Google authentication tokens');
      }

      // Step 3: Create Firebase credential using Google tokens
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Step 4: Sign in to Firebase using the credential
      final userCredential = await _auth.signInWithCredential(credential);
      final user = userCredential.user;

      if (user == null) {
        _logger.e('Google sign-in failed: user is null');
        throw Exception(
          'Google sign-in failed: No user returned from Firebase',
        );
      }

      _logger.i(
        'Firebase authentication successful: uid=${user.uid}, email=${user.email}',
      );

      // Check if user exists, if not create user document
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        // Create new user
        final userModel = UserModel(
          uid: user.uid,
          email: user.email,
          fullName: user.displayName,
          profilePictureUrl: user.photoURL,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userModel.toFirestore());

        _logger.i('New user created via Google sign-in: uid=${user.uid}');
      } else {
        // Update last login
        await _firestore.collection('users').doc(user.uid).update({
          'lastLoginAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      final updatedUserDoc = await _firestore
          .collection('users')
          .doc(user.uid)
          .get();
      final userModel = UserModel.fromFirestore(updatedUserDoc);

      _logger.i('User signed in with Google: uid=${user.uid}');

      return {
        'user': userModel,
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName,
      };
    } on FirebaseAuthException catch (e) {
      _logger.e(
        'Firebase Auth error during Google sign-in: ${e.code} - ${e.message}',
      );
      // Re-throw with more specific error message
      throw Exception('Google sign-in failed: ${e.message ?? e.code}');
    } catch (e) {
      _logger.e('Error signing in with Google: $e');
      // Provide more context about the error
      if (e.toString().contains('network')) {
        throw Exception(
          'Network error. Please check your internet connection.',
        );
      } else if (e.toString().contains('cancelled')) {
        throw Exception('Sign-in was cancelled');
      } else {
        rethrow;
      }
    }
  }

  static String _generateOTP() {
    final random = DateTime.now().millisecondsSinceEpoch;
    return (random % 1000000).toString().padLeft(6, '0');
  }
}
