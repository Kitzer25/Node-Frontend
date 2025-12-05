import '../models/login_response.dart';
import '../../core/api_endpoints.dart';
import 'api_client.dart';
import 'token_storage.dart';

class AuthService {
  final ApiClient _apiClient = ApiClient();
  final TokenStorage _tokenStorage = TokenStorage();

  Future<LoginResponse> loginPortero({
    required String correo,
    required String password,
  }) async {
    final json = await _apiClient.post(
      ApiEndpoints.loginPortero,
      body: {
        'correo': correo,
        'password': password,
      },
    );

    final loginResponse = LoginResponse.fromJson(json);
    await _tokenStorage.saveToken(loginResponse.accessToken);
    return loginResponse;
  }

  Future<void> logout() async {
    await _tokenStorage.clearToken();
  }
}
