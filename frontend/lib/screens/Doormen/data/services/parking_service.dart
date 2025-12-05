import '../models/parking_lot.dart';
import '../../core/api_endpoints.dart';
import 'api_client.dart';

class ParkingService {
  final ApiClient _apiClient = ApiClient();

  Future<List<ParkingLot>> getEstacionamientos() async {
    final list = await _apiClient.getListAuthorized(
      ApiEndpoints.estacionamientos,
    );

    return list.map((e) => ParkingLot.fromJson(e)).toList();
  }
}
