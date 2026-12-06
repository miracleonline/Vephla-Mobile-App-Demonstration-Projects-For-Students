import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../errors/api_exception.dart';

class ApiService {
  final http.Client client;

  String? _accessToken;

  Future<bool> Function()? _refreshTokenHandler;

  Future<bool>? _refreshing;

  ApiService(this.client);

  bool get hasAccessToken => _accessToken != null;

  // Store the current access token in memory.
  void setAccessToken(String? token) {
    _accessToken = token;
  }

  // Register the callback that refreshes expired sessions.
  void setRefreshTokenHandler(
    Future<bool> Function() handler,
  ) {
    _refreshTokenHandler = handler;
  }

  // Build common request headers.
  Map<String, String> _buildHeaders({
    required bool requiresAuth,
  }) {
    final headers = <String, String>{
      'Accept': 'application/json',
    };

    if (requiresAuth && _accessToken != null) {
      headers['Authorization'] = 'Bearer $_accessToken';
    }

    return headers;
  }

  // Reusable GET request.
  Future<Map<String, dynamic>> get(
    String endpoint, {
    bool requiresAuth = false,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}$endpoint',
    );

    return _send(
      () => client.get(
        uri,
        headers: _buildHeaders(
          requiresAuth: requiresAuth,
        ),
      ),
      requiresAuth: requiresAuth,
    );
  }

  // Reusable POST request.
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool requiresAuth = false,
  }) async {
    final uri = Uri.parse(
      '${ApiConstants.baseUrl}$endpoint',
    );

    return _send(
      () => client.post(
        uri,
        headers: {
          ..._buildHeaders(
            requiresAuth: requiresAuth,
          ),
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      ),
      requiresAuth: requiresAuth,
    );
  }

  // Execute a request and refresh the access token once
  // when an authenticated request receives HTTP 401.
  Future<Map<String, dynamic>> _send(
    Future<http.Response> Function() request, {
    required bool requiresAuth,
  }) async {
    try {
      var response = await request().timeout(
        const Duration(seconds: 15),
      );

      if (
        response.statusCode == 401 &&
        requiresAuth &&
        _refreshTokenHandler != null
      ) {
        final refreshed = await _refreshOnce();

        if (refreshed) {
          // Retry the original request once using
          // the new access token.
          response = await request().timeout(
            const Duration(seconds: 15),
          );
        }
      }

      return _handleResponse(response);
    } on TimeoutException {
      throw ApiException(
        message: 'The request timed out. Please try again.',
      );
    } on FormatException {
      throw ApiException(
        message: 'The server returned an invalid response.',
      );
    } on http.ClientException {
      throw ApiException(
        message: 'Unable to connect to the server.',
      );
    }
  }

  // Prevent multiple requests from refreshing at the
  // same time.
  Future<bool> _refreshOnce() {
    if (_refreshing != null) {
      return _refreshing!;
    }

    final handler = _refreshTokenHandler;

    if (handler == null) {
      return Future.value(false);
    }

    final refreshFuture = handler();

    _refreshing = refreshFuture;

    return refreshFuture.whenComplete(() {
      _refreshing = null;
    });
  }

  // Process successful and unsuccessful HTTP responses.
  Map<String, dynamic> _handleResponse(
    http.Response response,
  ) {
    final isSuccessful =
        response.statusCode >= 200 &&
        response.statusCode < 300;

    if (response.body.trim().isEmpty) {
      if (isSuccessful) {
        return {};
      }

      throw ApiException(
        message: 'The request could not be completed.',
        statusCode: response.statusCode,
      );
    }

    dynamic decoded;

    try {
      decoded = jsonDecode(response.body);
    } on FormatException {
      if (!isSuccessful) {
        throw ApiException(
          message: 'The request could not be completed.',
          statusCode: response.statusCode,
        );
      }

      rethrow;
    }

    if (decoded is! Map) {
      throw ApiException(
        message: 'Invalid response format from server.',
        statusCode: response.statusCode,
      );
    }

    final data = Map<String, dynamic>.from(decoded);

    if (!isSuccessful) {
      throw ApiException(
        message: data['message']?.toString() ??
            'The request could not be completed.',
        statusCode: response.statusCode,
      );
    }

    return data;
  }
}