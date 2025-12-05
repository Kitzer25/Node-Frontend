class LoginResponse {
  final String accessToken;
  final String correo;
  final String rol;

  LoginResponse({
    required this.accessToken,
    required this.correo,
    required this.rol,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    final result = json['result'] ?? {};
    final user = result['user'] ?? {};
    return LoginResponse(
      accessToken: result['accessToken'],
      correo: user['correo'],
      rol: user['rol'],
    );
  }
}
