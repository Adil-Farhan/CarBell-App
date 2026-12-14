import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/vehicle.dart';
import '../data/vehicles_repository.dart';

enum VehiclesStatus { initial, loading, ready, error }

class VehiclesController extends ChangeNotifier {
  VehiclesController(this._repository);

  final VehiclesRepository _repository;

  VehiclesStatus _status = VehiclesStatus.initial;
  VehiclesStatus get status => _status;

  List<Vehicle> _vehicles = const [];
  List<Vehicle> get vehicles => _vehicles;

  String? _message;
  String? get message => _message;

  Future<void> load() async {
    if (_vehicles.isEmpty) {
      _status = VehiclesStatus.loading;
    }
    _message = null;
    notifyListeners();

    try {
      _vehicles = await _repository.listVehicles();
      _status = VehiclesStatus.ready;
    } on ApiException catch (error) {
      _message = error.message;
      _status = _vehicles.isEmpty ? VehiclesStatus.error : VehiclesStatus.ready;
    } catch (_) {
      _message = 'We could not load your vehicles. Please try again.';
      _status = _vehicles.isEmpty ? VehiclesStatus.error : VehiclesStatus.ready;
    }
    notifyListeners();
  }

  Future<Vehicle> createVehicle({
    required String displayName,
    String? make,
    String? model,
  }) async {
    final vehicle = await _repository.createVehicle(
      displayName: displayName,
      make: make,
      model: model,
    );
    _vehicles = [vehicle, ..._vehicles];
    _status = VehiclesStatus.ready;
    _message = null;
    notifyListeners();
    return vehicle;
  }

  Future<Vehicle> updateVehicle({
    required String id,
    required String displayName,
    String? make,
    String? model,
  }) async {
    final vehicle = await _repository.updateVehicle(
      id: id,
      displayName: displayName,
      make: make,
      model: model,
    );
    _vehicles = [
      for (final current in _vehicles)
        if (current.id == id) vehicle else current,
    ];
    notifyListeners();
    return vehicle;
  }

  void updateQrStatus(String id, bool hasActiveQr) {
    _vehicles = [
      for (final current in _vehicles)
        if (current.id == id)
          current.copyWith(hasActiveQr: hasActiveQr)
        else
          current,
    ];
    notifyListeners();
  }

  Future<void> archiveVehicle(String id) async {
    await _repository.archiveVehicle(id);
    _vehicles = _vehicles.where((vehicle) => vehicle.id != id).toList();
    notifyListeners();
  }
}
