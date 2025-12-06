import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/user_management_service.dart';
import '../utils/api_client.dart';
import '../utils/error_handler.dart';
import 'package:logger/logger.dart';

/// Auth state
class AuthState {
  final bool isLoading;
  final String? error;
  final bool isAuthenticated;

  AuthState({this.isLoading = false, this.error, this.isAuthenticated = false});

  AuthState copyWith({bool? isLoading, String? error, bool? isAuthenticated}) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

/// Auth notifier
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState());

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await UserManagementService.login(
        email: email,
        password: password,
      );

      if (result != null) {
        Logger().i('Login successful: ${result['user']?.email}');

        // Update state first
        state = state.copyWith(isLoading: false, isAuthenticated: true);

        // Get backend token in background (non-blocking)
        await _getBackendToken(email: email, password: password)
            .catchError((e) {
              // Backend token optional, continue with Firebase auth
              // Log but don't block authentication
            });

        return true; // Return success
      } else {
        state = state.copyWith(isLoading: false);
        return false; // Return failure
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.getErrorMessage(e),
      );
      return false; // Return failure
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    String? fullName,
    String? phoneNumber,
    Map<String, dynamic>? locationData,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await UserManagementService.register(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
        locationData: locationData,
      );

      if (result != null) {
        Logger().i('Registration successful: ${result['user']?.email}');

        // Update state first
        state = state.copyWith(isLoading: false, isAuthenticated: true);

        // Get token from backend API (optional - non-blocking)
        // Firebase auth is sufficient for authentication
        _getBackendTokenForRegister(
          email: email,
          password: password,
          fullName: fullName,
          phoneNumber: phoneNumber,
          locationData: locationData,
        ).catchError((e) {
          // Backend token optional, continue with Firebase auth
          // Log but don't block authentication
        });

        return true; // Return success
      } else {
        state = state.copyWith(isLoading: false);
        return false; // Return failure
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.getErrorMessage(e),
      );
      return false; // Return failure
    }
  }

  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await UserManagementService.signInWithGoogle();

      if (result != null) {
        Logger().i('Google sign-in successful: ${result['email']}');

        // Update state first
        state = state.copyWith(isLoading: false, isAuthenticated: true);

        // Get token from backend API (optional - non-blocking)
        // Firebase auth is sufficient for authentication
        _getBackendTokenForGoogle(
          uid: result['uid'],
          email: result['email'],
          displayName: result['displayName'],
        ).catchError((e) {
          // Backend token optional, continue with Firebase auth
          // Log but don't block authentication
        });

        return true; // Return success
      } else {
        state = state.copyWith(isLoading: false);
        return false; // Return failure (user cancelled)
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.getErrorMessage(e),
      );
      return false; // Return failure
    }
  }

  Future<void> logout() async {
    state = state.copyWith(isLoading: true);

    try {
      await ApiClient.clearToken();
      // Firebase logout handled by auth state changes
      state = state.copyWith(isLoading: false, isAuthenticated: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.getErrorMessage(e),
      );
    }
  }

  /// Get backend token for email/password login (non-blocking)
  Future<void> _getBackendToken({
    required String email,
    required String password,
  }) async {
    try {
      final response =
          await ApiClient.post(
            '/api/auth/login',
            data: {'email': email, 'password': password},
          ).timeout(
            const Duration(seconds: 2),
            onTimeout: () {
              throw Exception('Backend token request timeout');
            },
          );

      if (response.data['success'] == true &&
          response.data['data']?['token'] != null) {
        await ApiClient.saveToken(response.data['data']['token']);
      }
    } catch (e) {
      // Silently fail - backend token is optional
      // Firebase auth is sufficient
    }
  }

  /// Get backend token for Google sign-in (non-blocking)
  Future<void> _getBackendTokenForGoogle({
    required String uid,
    required String? email,
    required String? displayName,
  }) async {
    try {
      final response =
          await ApiClient.post(
            '/api/auth/google',
            data: {'uid': uid, 'email': email, 'displayName': displayName},
          ).timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Backend token request timeout');
            },
          );

      if (response.data['success'] == true &&
          response.data['data']?['token'] != null) {
        await ApiClient.saveToken(response.data['data']['token']);
      }
    } catch (e) {
      // Silently fail - backend token is optional
      // Firebase auth is sufficient
    }
  }

  /// Get backend token for registration (non-blocking)
  Future<void> _getBackendTokenForRegister({
    required String email,
    required String password,
    String? fullName,
    String? phoneNumber,
    Map<String, dynamic>? locationData,
  }) async {
    try {
      final registerData = <String, dynamic>{
        'email': email,
        'password': password,
        'fullName': fullName,
        'phoneNumber': phoneNumber,
      };

      // Add location data if available (excluding asn, company, threat)
      if (locationData != null) {
        final locationCopy = Map<String, dynamic>.from(locationData);
        locationCopy.remove('asn');
        locationCopy.remove('company');
        locationCopy.remove('threat');
        registerData['locationData'] = locationCopy;
      }

      final response =
          await ApiClient.post(
            '/api/auth/register',
            data: registerData,
          ).timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              throw Exception('Backend token request timeout');
            },
          );

      if (response.data['success'] == true &&
          response.data['data']?['token'] != null) {
        await ApiClient.saveToken(response.data['data']['token']);
      }
    } catch (e) {
      // Silently fail - backend token is optional
      // Firebase auth is sufficient
    }
  }
}

/// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
