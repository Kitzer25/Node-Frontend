import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class VehiculosProvider extends ChangeNotifier {
  List<dynamic> _vehiculos = [];
  bool loading = false;

  List<dynamic> get vehiculos => _vehiculos;

  // ==========================================================
  // 1. Cargar mis vehículos
  // ==========================================================
  Future<void> loadVehiculos(String token) async {
    loading = true;
    notifyListeners();

    final res = await http.get(
      Uri.parse("https://proyectoiot.site/park/vehiculos/misvehiculos"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      _vehiculos = jsonDecode(res.body);
    }

    loading = false;
    notifyListeners();
  }

  // ==========================================================
  // 2. Registrar vehículo
  // ==========================================================
  Future<Map<String, dynamic>?> createVehiculo(
      String token, Map<String, dynamic> data) async {
    final res = await http.post(
      Uri.parse("https://proyectoiot.site/park/vehiculos/"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(data),
    );

    if (res.statusCode == 200 || res.statusCode == 201) {
      await loadVehiculos(token);
      return jsonDecode(res.body);
    }

    return jsonDecode(res.body);
  }

  // ==========================================================
  // 3. Actualizar vehículo
  // ==========================================================
  Future<bool> updateVehiculo(
      String token, int idVehiculo, Map<String, dynamic> data) async {
    final res = await http.patch(
      Uri.parse("https://proyectoiot.site/park/vehiculos/$idVehiculo"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode(data),
    );

    if (res.statusCode == 200) {
      await loadVehiculos(token);
      return true;
    }

    return false;
  }

  // ==========================================================
  // 4. Eliminar vehículo
  // ==========================================================
  Future<bool> deleteVehiculo(String token, int idVehiculo) async {
    final res = await http.delete(
      Uri.parse("https://proyectoiot.site/park/vehiculos/$idVehiculo"),
      headers: {"Authorization": "Bearer $token"},
    );

    if (res.statusCode == 200) {
      _vehiculos.removeWhere((v) => v["id_vehiculo"] == idVehiculo);
      notifyListeners();
      return true;
    }

    return false;
  }

  // ==========================================================
  // 5. Seleccionar vehículo activo
  // ==========================================================
  Future<bool> selectVehiculo(String token, int idVehiculo) async {
    final res = await http.patch(
      Uri.parse("https://proyectoiot.site/park/conductores/me"),
      headers: {
        "Authorization": "Bearer $token",
        "Content-Type": "application/json"
      },
      body: jsonEncode({"id_vehiculo": idVehiculo}),
    );

    return res.statusCode == 200;
  }
}
