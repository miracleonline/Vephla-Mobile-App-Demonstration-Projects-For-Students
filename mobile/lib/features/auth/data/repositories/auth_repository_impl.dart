import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/api_exception.dart';
import '../../../../core/network/api_service.dart';

import '../models/register_request.dart';
import '../models/login_request.dart';
import '../models/auth_response_model.dart';
import '../models/auth_user_model.dart';

class AuthRepositoryImpl {
  final ApiService apiService;
  final FlutterSecureStorage secureStorage;

  static const String _refreshTokenKey =
      'taskflow_refresh_token';

  AuthRepositoryImpl({
    required this.apiService,
    required this.secureStorage,
  });

  bool get isAuthenticated =>
      apiService.hasAccessToken;

  // Register a new user.
  Future<AuthResponseModel> register(
    RegisterRequest request,
  ) async {
    final response = await apiService.post(
      ApiConstants.registerEndpoint,
      request.toJson(),
    );

    return AuthResponseModel.fromJson(response);
  }

  // Log in and save the authentication tokens.
  Future<AuthResponseModel> login(
    LoginRequest request,
  ) async {
    final response = await apiService.post(
      ApiConstants.loginEndpoint,
      request.toJson(),
    );

    final result = AuthResponseModel.fromJson(response);

    if (
      !result.success ||
      result.accessToken == null ||
      result.refreshToken == null ||
      result.user == null
    ) {
      throw ApiException(
        message: 'The server returned an incomplete login response.',
      );
    }

    await _saveTokens(result);

    return result;
  }

  // Restore an existing session when the app starts.
  Future<AuthUserModel?> restoreSession() async {
    final refreshToken = await secureStorage.read(
      key: _refreshTokenKey,
    );

    if (refreshToken == null || refreshToken.isEmpty) {
      apiService.setAccessToken(null);
      return null;
    }

    try {
      final result = await _requestRefresh(refreshToken);

      return result.user;
    } on ApiException catch (error) {
      if (
        error.statusCode == 401 ||
        error.statusCode == 403
      ) {
        await _clearSession();
        return null;
      }

      // Preserve the stored refresh token when the
      // problem is a temporary network/server failure.
      rethrow;
    }
  }

  // Refresh the current session.
  Future<AuthResponseModel> _requestRefresh(
    String refreshToken,
  ) async {
    final response = await apiService.post(
      ApiConstants.refreshEndpoint,
      {
        'refreshToken': refreshToken,
      },
    );

    final result = AuthResponseModel.fromJson(response);

    if (
      !result.success ||
      result.accessToken == null ||
      result.refreshToken == null ||
      result.user == null
    ) {
      throw ApiException(
        message: 'Unable to refresh the authentication session.',
      );
    }

    await _saveTokens(result);

    return result;
  }

  // Callback used by ApiService when an access token expires.
  Future<bool> refreshAccessToken() async {
    final refreshToken = await secureStorage.read(
      key: _refreshTokenKey,
    );

    if (refreshToken == null || refreshToken.isEmpty) {
      apiService.setAccessToken(null);
      return false;
    }

    try {
      await _requestRefresh(refreshToken);

      return true;
    } on ApiException catch (error) {
      if (
        error.statusCode == 401 ||
        error.statusCode == 403
      ) {
        await _clearSession();
      }

      return false;
    } catch (_) {
      return false;
    }
  }

  // Retrieve the authenticated user from Express.
  Future<AuthUserModel> getCurrentUser() async {
    final response = await apiService.get(
      ApiConstants.meEndpoint,
      requiresAuth: true,
    );

    final data = response['data'];

    if (data is! Map || data['user'] is! Map) {
      throw const FormatException(
        'Invalid authenticated user response.',
      );
    }

    return AuthUserModel.fromJson(
      Map<String, dynamic>.from(data['user'] as Map),
    );
  }

  // Revoke the backend session and clear local credentials.
  Future<void> logout() async {
    final refreshToken = await secureStorage.read(
      key: _refreshTokenKey,
    );

    try {
      if (refreshToken != null) {
        await apiService.post(
          ApiConstants.logoutEndpoint,
          {
            'refreshToken': refreshToken,
          },
        );
      }
    } catch (_) {
      // Local logout must still complete when the
      // backend is temporarily unreachable.
    } finally {
      await _clearSession();
    }
  }

  // Save the new refresh token securely and keep
  // the access token in memory.
  Future<void> _saveTokens(
    AuthResponseModel response,
  ) async {
    final accessToken = response.accessToken;
    final refreshToken = response.refreshToken;

    if (accessToken == null || refreshToken == null) {
      throw ApiException(
        message: 'Authentication tokens are missing.',
      );
    }

    await secureStorage.write(
      key: _refreshTokenKey,
      value: refreshToken,
    );

    apiService.setAccessToken(accessToken);
  }

  // Remove local authentication credentials.
  Future<void> _clearSession() async {
    apiService.setAccessToken(null);

    await secureStorage.delete(
      key: _refreshTokenKey,
    );
  }
}