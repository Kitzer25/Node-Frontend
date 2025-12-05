import 'dart:convert';
import 'package:http/http.dart' as http;
import 'token_storage.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class UnauthenticatedException extends ApiException {
  UnauthenticatedException(String message) : super(message);
}

class ApiClient {
  final TokenStorage _tokenStorage = TokenStorage();

  Future<Map<String, dynamic>> post(
    String url, {
    Map<String, dynamic>? body,
  }) async {
    final response = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(body ?? {}),
    );

    return _handleResponse(response);
  }

  Future<List<dynamic>> getListAuthorized(String url) async {
    final token = await _tokenStorage.getToken();
    final valid = await _tokenStorage.isTokenValid();
    if (token == null || !valid) {
      throw UnauthenticatedException('Token expirado o no disponible');
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final data = _handleResponse(response);
    if (data is List) {
      return data;
    } else {
      throw ApiException('Respuesta inesperada del servidor');
    }
  }

  Future<Map<String, dynamic>> getAuthorized(String url) async {
    final token = await _tokenStorage.getToken();
    final valid = await _tokenStorage.isTokenValid();
    if (token == null || !valid) {
      throw UnauthenticatedException('Token expirado o no disponible');
    }

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Authorization': 'Bearer $token',
      },
    );

    final data = _handleResponse(response);
    if (data is Map<String, dynamic>) {
      return data;
    } else {
      throw ApiException('Respuesta inesperada del servidor');
    }
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final body = response.body.isNotEmpty ? jsonDecode(response.body) : null;

    if (statusCode >= 200 && statusCode < 300) {
      return body;
    }

    if (statusCode == 401) {
      throw UnauthenticatedException(
        body is Map && body['message'] != null
            ? body['message']
            : 'No autorizado',
      );
    }

    final message = body is Map && body['message'] != null
        ? body['message']
        : 'Error de servidor (${response.statusCode})';

    throw ApiException(message);
  }
}
