import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthProvider extends ChangeNotifier {
  String? _token;
  final _secure = const FlutterSecureStorage();

  AuthProvider({String? initialToken}) {
    _token = initialToken;
  }

  String? get token => _token;
  String? errorMessage;

  bool get isLoggedIn => _token != null;

  Future<bool> login(String correo, String password) async {
    try {
      final res = await http.post(
        Uri.parse("https://proyectoiot.site/park/auth/login"),

        headers: {"Content-Type": "application/json"},
        body: json.encode({
          "correo": correo,
          "password": password,
        }),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);

        final accessToken = data["result"]["accessToken"];
        if (accessToken == null) {
          errorMessage = "Error: el servidor no envió token.";
          return false;
        }

        _token = accessToken;

        await _secure.write(key: "token", value: accessToken);

        errorMessage = null;
        notifyListeners();
        return true;
      } else {
        final data = jsonDecode(res.body);
        errorMessage = data["message"] ?? "Credenciales incorrectas";
        return false;
      }
    } catch (e) {
      print("ERROR EN AuthProvider: $e");
      errorMessage = "No hay conexión con el servidor";
      return false;
    }
  }

  
  Future<void> loadToken() async {
    final savedToken = await _secure.read(key: "token");

    if (savedToken != null) {
      _token = savedToken;
      notifyListeners();
    }
  }

  
  Future<void> logout() async {
    _token = null;

    await _secure.delete(key: "token");

    notifyListeners();
  }
}