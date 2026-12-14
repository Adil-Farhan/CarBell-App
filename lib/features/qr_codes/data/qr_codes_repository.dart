import '../../../core/network/api_exception.dart';
import '../../auth/data/auth_api_client.dart';
import 'qr_code.dart';
import 'qr_secret_store.dart';

abstract interface class QrCodesRepository {
  Future<VehicleQrCode?> getActive(String vehicleId);

  Future<List<VehicleQrCode>> getHistory(String vehicleId);

  Future<SavedQrSecret?> getSavedSecret(String vehicleId);

  Future<IssuedQrCode> generate(String vehicleId);

  Future<IssuedQrCode> regenerate(String vehicleId);

  Future<void> revoke(String vehicleId);
}

class QrCodesApiRepository implements QrCodesRepository {
  const QrCodesApiRepository(this._api, this._store);

  final AuthApiClient _api;
  final QrSecretStore _store;

  @override
  Future<VehicleQrCode?> getActive(String vehicleId) async {
    try {
      final json = await _api.getJson(
        '/api/v1/vehicles/$vehicleId/qr-codes/active',
      );
      return VehicleQrCode.fromJson(json);
    } on ApiException catch (error) {
      if (error.statusCode == 404) {
        await _store.deletePublicUrl(vehicleId);
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<List<VehicleQrCode>> getHistory(String vehicleId) async {
    final json = await _api.getJson(
      '/api/v1/vehicles/$vehicleId/qr-codes?pageSize=25',
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return items
        .map((item) => VehicleQrCode.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  @override
  Future<SavedQrSecret?> getSavedSecret(String vehicleId) =>
      _store.read(vehicleId);

  @override
  Future<IssuedQrCode> generate(String vehicleId) =>
      _issue('/api/v1/vehicles/$vehicleId/qr-codes', vehicleId);

  @override
  Future<IssuedQrCode> regenerate(String vehicleId) =>
      _issue('/api/v1/vehicles/$vehicleId/qr-codes/regenerate', vehicleId);

  Future<IssuedQrCode> _issue(String path, String vehicleId) async {
    final json = await _api.postJson(path);
    final issued = IssuedQrCode.fromJson(json);
    await _store.write(
      vehicleId,
      qrCodeId: issued.qrCode.id,
      publicUrl: issued.publicUrl,
    );
    return issued;
  }

  @override
  Future<void> revoke(String vehicleId) async {
    await _api.delete('/api/v1/vehicles/$vehicleId/qr-codes/active');
    await _store.deletePublicUrl(vehicleId);
  }
}
