class ApiConstants {
  // TaskFlow Express backend URL.
  static const String baseUrl =
      'http://localhost:5000/api';

  // Backend health endpoint.
  static const String healthEndpoint = '/health';

  // Authentication endpoints.
  static const String registerEndpoint = '/auth/register';
  static const String loginEndpoint = '/auth/login';
  static const String refreshEndpoint = '/auth/refresh';
  static const String logoutEndpoint = '/auth/logout';
  static const String meEndpoint = '/auth/me';
}