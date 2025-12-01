import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/user_management_service.dart';
import '../utils/api_client.dart';
import '../utils/error_handler.dart';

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

  Future<void> login({required String email, required String password}) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await UserManagementService.login(
        email: email,
        password: password,
      );

      if (result != null) {
        // Get token from backend API
        try {
          final response = await ApiClient.post(
            '/api/auth/login',
            data: {'email': email, 'password': password},
          );

          if (response.data['success'] == true &&
              response.data['data']?['token'] != null) {
            await ApiClient.saveToken(response.data['data']['token']);
          }
        } catch (e) {
          // Backend token optional, continue with Firebase auth
        }

        state = state.copyWith(isLoading: false, isAuthenticated: true);
      } else {
        throw Exception('Login failed');
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.getErrorMessage(e),
      );
      rethrow;
    }
  }

  Future<void> register({
    required String email,
    required String password,
    String? fullName,
    String? phoneNumber,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await UserManagementService.register(
        email: email,
        password: password,
        fullName: fullName,
        phoneNumber: phoneNumber,
      );

      if (result != null) {
        // Get token from backend API
        try {
          final response = await ApiClient.post(
            '/api/auth/register',
            data: {
              'email': email,
              'password': password,
              'fullName': fullName,
              'phoneNumber': phoneNumber,
            },
          );

          if (response.data['success'] == true &&
              response.data['data']?['token'] != null) {
            await ApiClient.saveToken(response.data['data']['token']);
          }
        } catch (e) {
          // Backend token optional, continue with Firebase auth
        }

        state = state.copyWith(isLoading: false, isAuthenticated: true);
      } else {
        throw Exception('Registration failed');
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: ErrorHandler.getErrorMessage(e),
      );
      rethrow;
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
}

/// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
