import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/parking_lot.dart';

class UnauthenticatedException implements Exception {}

class ParkingPorteroService {
  final _secure = const FlutterSecureStorage();
  static const _tokenKey = "token_portero";

  Future<List<ParkingLot>> getEstacionamientos() async {
    final token = await _secure.read(key: _tokenKey);
    if (token == null) throw UnauthenticatedException();

    final url = Uri.parse("https://proyectoiot.site/park/estacionamientos");

    final res = await http.get(url, headers: {
      "Authorization": "Bearer $token",
      "Content-Type": "application/json",
    });

    if (res.statusCode == 401) throw UnauthenticatedException();

    final body = jsonDecode(res.body);

    // --- Error del backend (403, permisos, etc)
    if (body is Map && body.containsKey("message")) {
      throw Exception(body["message"]);
    }

    if (body is Map && body.containsKey("estacionamientos")) {
      final raw = body["estacionamientos"];

      // Si el backend envía null o {}
      if (raw == null) return [];

      // Si NO es una lista → error en backend
      if (raw is! List) {
        throw Exception("Error: 'estacionamientos' debe ser una lista");
      }

      // Convertir a List<ParkingLot>
      return raw.map((e) => ParkingLot.fromJson(e)).toList();
    }

    throw Exception("Formato de API no válido: $body");
  }
}
