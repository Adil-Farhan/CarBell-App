import '../../auth/data/auth_api_client.dart';
import 'activity_item.dart';

abstract interface class ActivityRepository {
  Future<ActivityPage> list({String? cursor});
}

class ActivityApiRepository implements ActivityRepository {
  const ActivityApiRepository(this._api);

  final AuthApiClient _api;

  @override
  Future<ActivityPage> list({String? cursor}) async {
    final encodedCursor = cursor == null
        ? ''
        : '&cursor=${Uri.encodeQueryComponent(cursor)}';
    final json = await _api.getJson(
      '/api/v1/activity?pageSize=25$encodedCursor',
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return ActivityPage(
      items: items
          .map((item) => ActivityItem.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      nextCursor: json['nextCursor'] as String?,
    );
  }
}
