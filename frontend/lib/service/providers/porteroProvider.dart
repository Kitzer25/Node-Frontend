import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PorteroProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;
  Map<String, dynamic>? get user => _user;

  final _secure = const FlutterSecureStorage();
  static const _tokenKey = "token_portero";

  Future<bool> loadPortero() async {
    final token = await _secure.read(key: _tokenKey);
    if (token == null) return false;

    final url = Uri.parse("https://proyectoiot.site/park/porteros/me");

    final response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      _user = json;
      notifyListeners();
      return true;
    }

    // 🔥 Token expirado
    if (response.statusCode == 401) {
      clear();
      await _secure.delete(key: _tokenKey);
    }

    return false;
  }

  void clear() {
    _user = null;
    notifyListeners();
  }
}
