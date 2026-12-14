import '../../auth/data/auth_api_client.dart';
import 'contact_request.dart';

abstract interface class ContactRequestsRepository {
  Future<ContactRequestPage> list({String? cursor});

  Future<ContactRequest> respond(String requestId, String responseCode);
}

class ContactRequestsApiRepository implements ContactRequestsRepository {
  const ContactRequestsApiRepository(this._api);

  final AuthApiClient _api;

  @override
  Future<ContactRequestPage> list({String? cursor}) async {
    final encodedCursor = cursor == null
        ? ''
        : '&cursor=${Uri.encodeQueryComponent(cursor)}';
    final json = await _api.getJson(
      '/api/v1/requests?pageSize=25$encodedCursor',
    );
    final items = json['items'] as List<dynamic>? ?? const [];
    return ContactRequestPage(
      items: items
          .map((item) => ContactRequest.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
      nextCursor: json['nextCursor'] as String?,
    );
  }

  @override
  Future<ContactRequest> respond(String requestId, String responseCode) async {
    final json = await _api.postJson(
      '/api/v1/requests/$requestId/responses',
      data: {'responseCode': responseCode},
    );
    return ContactRequest.fromJson(json);
  }
}
