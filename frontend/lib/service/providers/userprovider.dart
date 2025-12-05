import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UserProvider extends ChangeNotifier {
  Map<String, dynamic>? _user;

  Map<String, dynamic>? get user => _user;

  // =====================================================
  // 1. CARGAR PERFIL ACTUAL (YA EXISTENTE)
  // =====================================================
  Future<bool> loadUser(String token) async {
    final url = Uri.parse("https://proyectoiot.site/park/conductores/me");

    final response = await http.get(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
    );

    if (response.statusCode == 200) {
      _user = jsonDecode(response.body);
      notifyListeners();
      return true;
    }

    return false;
  }

  // =====================================================
  // 2. ACTUALIZAR PERFIL (NUEVA FUNCIÓN)
  // =====================================================
  Future<bool> updateProfile(String token, Map<String, dynamic> data) async {
    final url = Uri.parse("https://proyectoiot.site/park/conductores/me");

    final response = await http.patch(
      url,
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json",
      },
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      final updated = jsonDecode(response.body);

      // Actualizar cache local sin romper tu lógica
      _user = updated;
      notifyListeners();
      return true;
    }

    return false;
  }

  // =====================================================
  // 3. ELIMINAR CUENTA (NUEVA FUNCIÓN)
  // =====================================================
  Future<bool> deleteAccount(String token) async {
    final url = Uri.parse("https://proyectoiot.site/park/conductores/me");

    final response = await http.delete(
      url,
      headers: {
        "Authorization": "Bearer $token",
      },
    );

    if (response.statusCode == 201) {
      _user = null;         // Limpiar usuario local
      notifyListeners();
      return true;
    }

    return false;
  }

  // =====================================================
  // 4. ACTUALIZAR CAMPOS LOCALES (YA EXISTENTE)
  // =====================================================
  void setUserValues(Map<String, dynamic> values) {
    if (_user == null) return;

    _user = {..._user!, ...values};
    notifyListeners();
  }
}
