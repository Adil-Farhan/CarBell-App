class ContactRequest {
  const ContactRequest({
    required this.id,
    required this.vehicleId,
    required this.vehicleDisplayName,
    required this.reasonCode,
    required this.reasonDisplayText,
    required this.status,
    required this.responseCode,
    required this.responseDisplayText,
    required this.requestedAt,
    required this.expiresAt,
    required this.respondedAt,
    required this.expiredAt,
  });

  factory ContactRequest.fromJson(Map<String, dynamic> json) {
    return ContactRequest(
      id: json['id'] as String,
      vehicleId: json['vehicleId'] as String,
      vehicleDisplayName: json['vehicleDisplayName'] as String,
      reasonCode: json['reasonCode'] as String,
      reasonDisplayText: json['reasonDisplayText'] as String,
      status: json['status'] as String,
      responseCode: json['responseCode'] as String?,
      responseDisplayText: json['responseDisplayText'] as String?,
      requestedAt: DateTime.parse(json['requestedAt'] as String),
      expiresAt: DateTime.parse(json['expiresAt'] as String),
      respondedAt: _date(json['respondedAt']),
      expiredAt: _date(json['expiredAt']),
    );
  }

  final String id;
  final String vehicleId;
  final String vehicleDisplayName;
  final String reasonCode;
  final String reasonDisplayText;
  final String status;
  final String? responseCode;
  final String? responseDisplayText;
  final DateTime requestedAt;
  final DateTime expiresAt;
  final DateTime? respondedAt;
  final DateTime? expiredAt;

  bool get isPending =>
      status == 'pending' && DateTime.now().toUtc().isBefore(expiresAt);

  String get effectiveStatus => isPending
      ? 'pending'
      : status == 'pending'
      ? 'expired'
      : status;

  static DateTime? _date(Object? value) =>
      value == null ? null : DateTime.parse(value as String);
}

class ContactRequestPage {
  const ContactRequestPage({required this.items, required this.nextCursor});

  final List<ContactRequest> items;
  final String? nextCursor;
}
