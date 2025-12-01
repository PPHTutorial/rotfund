import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:logger/logger.dart';
import '../../firebase_options.dart';

/// Firebase service for initializing and managing Firebase services
class FirebaseService {
  static final Logger _logger = Logger();
  static bool _initialized = false;

  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;
  static FirebaseStorage get storage => FirebaseStorage.instance;
  static FirebaseFunctions get functions => FirebaseFunctions.instance;
  static FirebaseMessaging get messaging => FirebaseMessaging.instance;

  /// Initialize Firebase
  static Future<void> initialize() async {
    if (_initialized) {
      _logger.i('Firebase already initialized');
      return;
    }

    // Check if Firebase is already initialized
    if (Firebase.apps.isNotEmpty) {
      _logger.i('Firebase already initialized (found existing app)');
      _initialized = true;
      return;
    }

    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _initialized = true;
      _logger.i('Firebase initialized successfully');

      // Configure Firestore settings
      firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );

      // Request notification permissions
      await _setupMessaging();
    } on FirebaseException catch (e) {
      // Handle duplicate app error gracefully
      if (e.code == 'duplicate-app' ||
          e.message?.contains('already exists') == true) {
        _logger.i('Firebase already initialized (duplicate app detected)');
        _initialized = true;
        // Continue with setup even if app already exists
        try {
          firestore.settings = const Settings(
            persistenceEnabled: true,
            cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
          );
          await _setupMessaging();
        } catch (setupError) {
          _logger.w(
            'Error in Firebase setup after duplicate detection: $setupError',
          );
        }
        return;
      }
      _logger.e('Error initializing Firebase: $e');
      rethrow;
    } catch (e) {
      // Handle other errors, including string-based duplicate errors
      if (e.toString().contains('duplicate-app') ||
          e.toString().contains('already exists')) {
        _logger.i('Firebase already initialized (duplicate app detected)');
        _initialized = true;
        // Continue with setup even if app already exists
        try {
          firestore.settings = const Settings(
            persistenceEnabled: true,
            cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
          );
          await _setupMessaging();
        } catch (setupError) {
          _logger.w(
            'Error in Firebase setup after duplicate detection: $setupError',
          );
        }
        return;
      }
      _logger.e('Error initializing Firebase: $e');
      rethrow;
    }
  }

  /// Setup Firebase Cloud Messaging
  static Future<void> _setupMessaging() async {
    try {
      // Request permission for iOS
      final settings = await messaging.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        _logger.i('User granted notification permission');
      } else {
        _logger.w('User declined notification permission');
      }

      // Get FCM token
      final token = await messaging.getToken();
      if (token != null) {
        _logger.i('FCM Token: $token');
        // Store token in Firestore for the current user
        await _saveFCMToken(token);
      }

      // Listen for token refresh
      messaging.onTokenRefresh.listen((newToken) {
        _logger.i('FCM Token refreshed: $newToken');
        _saveFCMToken(newToken);
      });
    } catch (e) {
      _logger.e('Error setting up messaging: $e');
    }
  }

  /// Save FCM token to Firestore
  static Future<void> _saveFCMToken(String token) async {
    try {
      final user = auth.currentUser;
      if (user != null) {
        await firestore.collection('users').doc(user.uid).update({
          'fcmToken': token,
          'fcmTokenUpdatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      _logger.e('Error saving FCM token: $e');
    }
  }

  /// Sign out user
  static Future<void> signOut() async {
    try {
      await auth.signOut();
      _logger.i('User signed out successfully');
    } catch (e) {
      _logger.e('Error signing out: $e');
      rethrow;
    }
  }
}
