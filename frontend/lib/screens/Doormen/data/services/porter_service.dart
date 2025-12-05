import '../models/porter.dart';
import '../../core/api_endpoints.dart';
import 'api_client.dart';

class PorterService {
  final ApiClient _apiClient = ApiClient();

  Future<Porter> getMe() async {
    final json = await _apiClient.getAuthorized(
      ApiEndpoints.mePortero,
    );
    return Porter.fromJson(json);
  }
}
