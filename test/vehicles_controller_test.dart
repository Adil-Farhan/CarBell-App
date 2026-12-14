import 'package:carbell_app/core/network/api_exception.dart';
import 'package:carbell_app/features/vehicles/application/vehicles_controller.dart';
import 'package:carbell_app/features/vehicles/data/vehicle.dart';
import 'package:carbell_app/features/vehicles/data/vehicles_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('load exposes vehicles returned by the repository', () async {
    final repository = _FakeVehiclesRepository(items: [_vehicle('Existing')]);
    final controller = VehiclesController(repository);

    await controller.load();

    expect(controller.status, VehiclesStatus.ready);
    expect(controller.vehicles.single.displayName, 'Existing');
    expect(controller.message, isNull);
  });

  test('load exposes a friendly API error for an empty list', () async {
    final repository = _FakeVehiclesRepository(
      listError: const ApiException(
        code: 'offline',
        message: 'The server is unavailable.',
      ),
    );
    final controller = VehiclesController(repository);

    await controller.load();

    expect(controller.status, VehiclesStatus.error);
    expect(controller.vehicles, isEmpty);
    expect(controller.message, 'The server is unavailable.');
  });

  test('create prepends the newly created vehicle', () async {
    final repository = _FakeVehiclesRepository(items: [_vehicle('Existing')]);
    final controller = VehiclesController(repository);
    await controller.load();

    await controller.createVehicle(
      displayName: 'Family car',
      make: 'Toyota',
      model: 'Corolla',
    );

    expect(controller.vehicles.map((vehicle) => vehicle.displayName), [
      'Family car',
      'Existing',
    ]);
    expect(controller.vehicles.first.description, 'Toyota Corolla');
  });
}

class _FakeVehiclesRepository implements VehiclesRepository {
  _FakeVehiclesRepository({this.items = const [], this.listError});

  final List<Vehicle> items;
  final Object? listError;

  @override
  Future<List<Vehicle>> listVehicles() async {
    if (listError != null) throw listError!;
    return items;
  }

  @override
  Future<Vehicle> createVehicle({
    required String displayName,
    String? make,
    String? model,
  }) async {
    return Vehicle(
      id: 'created-id',
      displayName: displayName,
      make: make,
      model: model,
      hasActiveQr: false,
      activatedAt: DateTime.utc(2026, 10, 15),
      createdAt: DateTime.utc(2026, 10, 15),
      updatedAt: DateTime.utc(2026, 10, 15),
    );
  }

  @override
  Future<Vehicle> updateVehicle({
    required String id,
    required String displayName,
    String? make,
    String? model,
  }) async {
    return Vehicle(
      id: id,
      displayName: displayName,
      make: make,
      model: model,
      hasActiveQr: false,
      activatedAt: DateTime.utc(2026, 10, 15),
      createdAt: DateTime.utc(2026, 10, 15),
      updatedAt: DateTime.utc(2026, 10, 15),
    );
  }

  @override
  Future<void> archiveVehicle(String id) async {}
}

Vehicle _vehicle(String displayName) {
  return Vehicle(
    id: displayName,
    displayName: displayName,
    make: null,
    model: null,
    hasActiveQr: false,
    activatedAt: DateTime.utc(2026, 10, 15),
    createdAt: DateTime.utc(2026, 10, 15),
    updatedAt: DateTime.utc(2026, 10, 15),
  );
}
