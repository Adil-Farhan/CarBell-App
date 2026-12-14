class VehicleQrCode {
  const VehicleQrCode({
    required this.id,
    required this.vehicleId,
    required this.activatedAt,
    required this.revokedAt,
    required this.isActive,
  });

  factory VehicleQrCode.fromJson(Map<String, dynamic> json) {
    return VehicleQrCode(
      id: json['id'] as String,
      vehicleId: json['vehicleId'] as String,
      activatedAt: DateTime.parse(json['activatedAt'] as String),
      revokedAt: json['revokedAt'] == null
          ? null
          : DateTime.parse(json['revokedAt'] as String),
      isActive: json['isActive'] as bool,
    );
  }

  final String id;
  final String vehicleId;
  final DateTime activatedAt;
  final DateTime? revokedAt;
  final bool isActive;
}

class IssuedQrCode {
  const IssuedQrCode({required this.qrCode, required this.publicUrl});

  factory IssuedQrCode.fromJson(Map<String, dynamic> json) {
    return IssuedQrCode(
      qrCode: VehicleQrCode.fromJson(json['qrCode'] as Map<String, dynamic>),
      publicUrl: json['publicUrl'] as String,
    );
  }

  final VehicleQrCode qrCode;
  final String publicUrl;
}
