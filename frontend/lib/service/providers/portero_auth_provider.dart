import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PorteroAuthProvider extends ChangeNotifier {
  static const _tokenKey = "token_portero";
  final FlutterSecureStorage _secure = const FlutterSecureStorage();

  String? _token;
  String? get token => _token;

  bool get isLoggedIn => _token != null && _token!.isNotEmpty;

  PorteroAuthProvider() {
    _loadToken();
  }

  Future<void> _loadToken() async {
    _token = await _secure.read(key: _tokenKey);
    notifyListeners();
  }

  Future<bool> login(String correo, String password) async {
    final url = Uri.parse("https://proyectoiot.site/park/auth/login/portero");

    final res = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"correo": correo, "password": password}),
    );

    if (res.statusCode == 201) {
      final json = jsonDecode(res.body);
      final token = json["result"]["accessToken"];

      _token = token;
      await _secure.write(key: _tokenKey, value: token);

      notifyListeners();
      return true;
    }

    return false;
  }

  Future<void> logout() async {
    _token = null;
    await _secure.delete(key: _tokenKey);
    notifyListeners();
  }
}
