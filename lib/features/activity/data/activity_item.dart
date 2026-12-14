class ActivityItem {
  const ActivityItem({
    required this.id,
    required this.eventCode,
    required this.category,
    required this.text,
    required this.vehicleId,
    required this.occurredAt,
  });

  factory ActivityItem.fromJson(Map<String, dynamic> json) {
    return ActivityItem(
      id: json['id'] as String,
      eventCode: json['eventCode'] as String,
      category: json['category'] as String,
      text: json['text'] as String,
      vehicleId: json['vehicleId'] as String?,
      occurredAt: DateTime.parse(json['occurredAt'] as String),
    );
  }

  final String id;
  final String eventCode;
  final String category;
  final String text;
  final String? vehicleId;
  final DateTime occurredAt;
}

class ActivityPage {
  const ActivityPage({required this.items, required this.nextCursor});

  final List<ActivityItem> items;
  final String? nextCursor;
}
