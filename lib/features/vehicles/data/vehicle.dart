class Vehicle {
  const Vehicle({
    required this.id,
    required this.displayName,
    required this.make,
    required this.model,
    required this.hasActiveQr,
    required this.activatedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      displayName: json['displayName'] as String,
      make: _nullableText(json['make']),
      model: _nullableText(json['model']),
      hasActiveQr: json['hasActiveQr'] as bool? ?? false,
      activatedAt: DateTime.parse(json['activatedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  final String id;
  final String displayName;
  final String? make;
  final String? model;
  final bool hasActiveQr;
  final DateTime activatedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get description {
    final details = [
      make,
      model,
    ].whereType<String>().where((value) => value.isNotEmpty).join(' ');
    return details.isEmpty ? 'Vehicle details optional' : details;
  }

  Vehicle copyWith({
    String? displayName,
    String? make,
    String? model,
    bool? hasActiveQr,
  }) {
    return Vehicle(
      id: id,
      displayName: displayName ?? this.displayName,
      make: make ?? this.make,
      model: model ?? this.model,
      hasActiveQr: hasActiveQr ?? this.hasActiveQr,
      activatedAt: activatedAt,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  static String? _nullableText(Object? value) {
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }
}
