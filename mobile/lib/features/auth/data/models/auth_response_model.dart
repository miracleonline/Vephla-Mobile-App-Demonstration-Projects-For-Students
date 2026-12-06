import 'auth_user_model.dart';

class AuthResponseModel {
  final bool success;
  final String message;

  final String? accessToken;
  final String? refreshToken;

  final AuthUserModel? user;

  AuthResponseModel({
    required this.success,
    required this.message,
    this.accessToken,
    this.refreshToken,
    this.user,
  });

  factory AuthResponseModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawData = json['data'];

    final Map<String, dynamic> data =
        rawData is Map
            ? Map<String, dynamic>.from(rawData)
            : json;

    final rawUser = data['user'] ?? json['user'];

    return AuthResponseModel(
      success: json['success'] == true,

      message: json['message']?.toString() ??
          'The request could not be completed.',

      accessToken: data['accessToken']?.toString() ??
          json['accessToken']?.toString() ??
          json['token']?.toString(),

      refreshToken: data['refreshToken']?.toString() ??
          json['refreshToken']?.toString(),

      user: rawUser is Map
          ? AuthUserModel.fromJson(
              Map<String, dynamic>.from(rawUser),
            )
          : null,
    );
  }
}