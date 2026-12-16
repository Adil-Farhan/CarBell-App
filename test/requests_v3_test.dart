import 'package:carbell_app/app/theme/carbell_theme.dart';
import 'package:carbell_app/features/requests/application/contact_requests_controller.dart';
import 'package:carbell_app/features/requests/data/contact_request.dart';
import 'package:carbell_app/features/requests/data/contact_requests_repository.dart';
import 'package:carbell_app/features/requests/presentation/requests_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Repo implements ContactRequestsRepository {
  final sent = <String>[];
  ContactRequest item(String id, String status, [String? code]) {
    final now = DateTime.now();
    return ContactRequest(
      id: id,
      vehicleId: id,
      vehicleDisplayName: id == '1' ? 'Honda Civic' : 'Toyota Corolla',
      reasonCode: 'lights_on',
      reasonDisplayText: 'Your lights appear to be on',
      status: status,
      responseCode: code,
      responseDisplayText: code == 'resolved' ? 'Resolved' : code,
      requestedAt: now.subtract(const Duration(minutes: 9)),
      expiresAt: now.add(const Duration(minutes: 1)),
      respondedAt: null,
      expiredAt: null,
    );
  }

  @override
  Future<ContactRequestPage> list({String? cursor}) async => ContactRequestPage(
    items: [item('1', 'pending'), item('2', 'expired')],
    nextCursor: null,
  );
  @override
  Future<ContactRequest> respond(String requestId, String responseCode) async {
    sent.add(responseCode);
    return item(requestId, 'responded', responseCode);
  }
}

void main() {
  Future<_Repo> mount(WidgetTester t, {bool small = false}) async {
    final repo = _Repo();
    final c = ContactRequestsController(repo);
    await c.load();
    t.view.physicalSize = small ? const Size(320, 568) : const Size(393, 851);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(
        theme: CarBellTheme.light(),
        home: MediaQuery(
          data: MediaQueryData.fromView(
            t.view,
          ).copyWith(textScaler: TextScaler.linear(small ? 1.5 : 1)),
          child: RequestsTab(controller: c),
        ),
      ),
    );
    return repo;
  }

  for (final option in {
    'Coming now': 'on_my_way',
    'Resolved': 'resolved',
    '2 min': 'eta_2',
    '5 min': 'eta_5',
    '15 min': 'eta_15',
  }.entries) {
    testWidgets('Quick reply ${option.key}', (t) async {
      final repo = await mount(t, small: option.key == '15 min');
      await t.ensureVisible(find.text(option.key));
      await t.pumpAndSettle();
      await t.tap(find.text(option.key));
      await t.pumpAndSettle();
      expect(repo.sent, [option.value]);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }
  testWidgets('Filter history by reply, search and vehicle', (t) async {
    await mount(t);
    Future<void> tap(String label) async {
      await t.tap(find.text(label).first);
      await t.pumpAndSettle();
    }

    await tap('Resolved');
    await tap('History');
    expect(find.text('Expired without a reply'), findsOneWidget);
    await tap('Answered');
    expect(find.text('Expired without a reply'), findsNothing);
    await tap('All');
    await t.tap(find.byTooltip('Search history'));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField), 'civic');
    await t.pumpAndSettle();
    expect(find.text('Expired without a reply'), findsNothing);
    expect(find.text('Resolved'), findsOneWidget);
    await t.tap(find.byTooltip('Close search'));
    await t.pumpAndSettle();
    await tap('All vehicles');
    await tap('Toyota Corolla');
    expect(find.text('Expired without a reply'), findsOneWidget);
    expect(find.text('Resolved'), findsNothing);
    await t.pumpWidget(const SizedBox());
  });
}
