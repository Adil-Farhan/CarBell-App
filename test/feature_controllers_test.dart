import 'package:carbell_app/features/activity/application/activity_controller.dart';
import 'package:carbell_app/features/activity/data/activity_item.dart';
import 'package:carbell_app/features/activity/data/activity_repository.dart';
import 'package:carbell_app/features/qr_codes/application/qr_codes_controller.dart';
import 'package:carbell_app/features/qr_codes/data/qr_code.dart';
import 'package:carbell_app/features/qr_codes/data/qr_codes_repository.dart';
import 'package:carbell_app/features/qr_codes/data/qr_secret_store.dart';
import 'package:carbell_app/features/requests/application/contact_requests_controller.dart';
import 'package:carbell_app/features/requests/data/contact_request.dart';
import 'package:carbell_app/features/requests/data/contact_requests_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'QR generation exposes the active code and notifies the vehicle',
    () async {
      final repository = _FakeQrRepository();
      bool? activeStatus;
      final controller = QrCodesController(
        vehicleId: 'vehicle-1',
        repository: repository,
        onStatusChanged: (value) => activeStatus = value,
      );
      await controller.load();

      await controller.generate();

      expect(controller.active?.isActive, isTrue);
      expect(controller.publicUrl, 'https://carbell.test/qr/token');
      expect(activeStatus, isTrue);
    },
  );

  test('respond moves a pending request into history', () async {
    final request = _request(status: 'pending');
    final repository = _FakeRequestsRepository(request);
    final controller = ContactRequestsController(repository);
    await controller.load();

    await controller.respond(request.id, 'on_my_way');

    expect(controller.active, isEmpty);
    expect(controller.history.single.responseCode, 'on_my_way');
  });

  test('activity controller exposes human-readable audit items', () async {
    final item = ActivityItem(
      id: 'activity-1',
      eventCode: 'vehicle.created',
      category: 'vehicle',
      text: '“Family car” was added to your vehicles.',
      vehicleId: 'vehicle-1',
      occurredAt: DateTime.now().toUtc(),
    );
    final controller = ActivityController(_FakeActivityRepository(item));

    await controller.load();

    expect(controller.status, ActivityStatus.ready);
    expect(controller.items.single.text, contains('Family car'));
  });
}

class _FakeQrRepository implements QrCodesRepository {
  VehicleQrCode? active;

  @override
  Future<IssuedQrCode> generate(String vehicleId) async {
    active = _qr(vehicleId);
    return IssuedQrCode(
      qrCode: active!,
      publicUrl: 'https://carbell.test/qr/token',
    );
  }

  @override
  Future<VehicleQrCode?> getActive(String vehicleId) async => active;

  @override
  Future<List<VehicleQrCode>> getHistory(String vehicleId) async => [?active];

  @override
  Future<SavedQrSecret?> getSavedSecret(String vehicleId) async => null;

  @override
  Future<IssuedQrCode> regenerate(String vehicleId) => generate(vehicleId);

  @override
  Future<void> revoke(String vehicleId) async => active = null;
}

class _FakeRequestsRepository implements ContactRequestsRepository {
  _FakeRequestsRepository(this.request);

  ContactRequest request;

  @override
  Future<ContactRequestPage> list({String? cursor}) async =>
      ContactRequestPage(items: [request], nextCursor: null);

  @override
  Future<ContactRequest> respond(String requestId, String responseCode) async {
    request = _request(status: 'responded', responseCode: responseCode);
    return request;
  }
}

class _FakeActivityRepository implements ActivityRepository {
  _FakeActivityRepository(this.item);

  final ActivityItem item;

  @override
  Future<ActivityPage> list({String? cursor}) async =>
      ActivityPage(items: [item], nextCursor: null);
}

VehicleQrCode _qr(String vehicleId) {
  return VehicleQrCode(
    id: 'qr-1',
    vehicleId: vehicleId,
    activatedAt: DateTime.now().toUtc(),
    revokedAt: null,
    isActive: true,
  );
}

ContactRequest _request({required String status, String? responseCode}) {
  final now = DateTime.now().toUtc();
  return ContactRequest(
    id: 'request-1',
    vehicleId: 'vehicle-1',
    vehicleDisplayName: 'Family car',
    reasonCode: 'blocking_vehicle',
    reasonDisplayText: 'Please move your vehicle',
    status: status,
    responseCode: responseCode,
    responseDisplayText: responseCode == null ? null : 'On my way',
    requestedAt: now,
    expiresAt: now.add(const Duration(minutes: 20)),
    respondedAt: responseCode == null ? null : now,
    expiredAt: null,
  );
}
