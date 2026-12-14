import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SavedQrSecret {
  const SavedQrSecret({required this.qrCodeId, required this.publicUrl});

  final String qrCodeId;
  final String publicUrl;
}

abstract interface class QrSecretStore {
  Future<SavedQrSecret?> read(String vehicleId);

  Future<void> write(
    String vehicleId, {
    required String qrCodeId,
    required String publicUrl,
  });

  Future<void> deletePublicUrl(String vehicleId);
}

class SecureQrSecretStore implements QrSecretStore {
  SecureQrSecretStore({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  @override
  Future<SavedQrSecret?> read(String vehicleId) async {
    final value = await _storage.read(key: _key(vehicleId));
    if (value == null) return null;
    try {
      final json = jsonDecode(value) as Map<String, dynamic>;
      return SavedQrSecret(
        qrCodeId: json['qrCodeId'] as String,
        publicUrl: json['publicUrl'] as String,
      );
    } on FormatException {
      await deletePublicUrl(vehicleId);
      return null;
    } on TypeError {
      await deletePublicUrl(vehicleId);
      return null;
    }
  }

  @override
  Future<void> write(
    String vehicleId, {
    required String qrCodeId,
    required String publicUrl,
  }) => _storage.write(
    key: _key(vehicleId),
    value: jsonEncode({'qrCodeId': qrCodeId, 'publicUrl': publicUrl}),
  );

  @override
  Future<void> deletePublicUrl(String vehicleId) =>
      _storage.delete(key: _key(vehicleId));

  static String _key(String vehicleId) => 'vehicle_qr_public_url_$vehicleId';
}
