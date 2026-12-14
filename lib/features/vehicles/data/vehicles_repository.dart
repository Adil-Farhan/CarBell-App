import '../../auth/data/auth_api_client.dart';
import 'vehicle.dart';

abstract interface class VehiclesRepository {
  Future<List<Vehicle>> listVehicles();

  Future<Vehicle> createVehicle({
    required String displayName,
    String? make,
    String? model,
  });

  Future<Vehicle> updateVehicle({
    required String id,
    required String displayName,
    String? make,
    String? model,
  });

  Future<void> archiveVehicle(String id);
}

class VehiclesApiRepository implements VehiclesRepository {
  const VehiclesApiRepository(this._api);

  final AuthApiClient _api;

  @override
  Future<List<Vehicle>> listVehicles() async {
    final json = await _api.getJson('/api/v1/vehicles');
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((item) => Vehicle.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<Vehicle> createVehicle({
    required String displayName,
    String? make,
    String? model,
  }) async {
    final json = await _api.postJson(
      '/api/v1/vehicles',
      data: {
        'displayName': displayName.trim(),
        'make': _nullIfBlank(make),
        'model': _nullIfBlank(model),
      },
    );
    return Vehicle.fromJson(json);
  }

  @override
  Future<Vehicle> updateVehicle({
    required String id,
    required String displayName,
    String? make,
    String? model,
  }) async {
    final json = await _api.putJson(
      '/api/v1/vehicles/$id',
      data: {
        'displayName': displayName.trim(),
        'make': _nullIfBlank(make),
        'model': _nullIfBlank(model),
      },
    );
    return Vehicle.fromJson(json);
  }

  @override
  Future<void> archiveVehicle(String id) => _api.delete('/api/v1/vehicles/$id');

  static String? _nullIfBlank(String? value) {
    final text = value?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
