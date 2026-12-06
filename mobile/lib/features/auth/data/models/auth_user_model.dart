class AuthUserModel {
  final String id;
  final String name;
  final String email;

  AuthUserModel({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AuthUserModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return AuthUserModel(
      id: json['id']?.toString() ??
          json['_id']?.toString() ??
          '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}