import 'package:flutter/foundation.dart';

import '../../../core/network/api_exception.dart';
import '../data/qr_code.dart';
import '../data/qr_codes_repository.dart';
import '../data/qr_secret_store.dart';

enum QrCodesStatus { loading, ready, error }

class QrCodesController extends ChangeNotifier {
  QrCodesController({
    required String vehicleId,
    required QrCodesRepository repository,
    required void Function(bool hasActiveQr) onStatusChanged,
  }) : _vehicleId = vehicleId,
       _repository = repository,
       _onStatusChanged = onStatusChanged;

  final String _vehicleId;
  final QrCodesRepository _repository;
  final void Function(bool hasActiveQr) _onStatusChanged;

  QrCodesStatus _status = QrCodesStatus.loading;
  QrCodesStatus get status => _status;

  VehicleQrCode? _active;
  VehicleQrCode? get active => _active;

  String? _publicUrl;
  String? get publicUrl => _publicUrl;

  List<VehicleQrCode> _history = const [];
  List<VehicleQrCode> get history => _history;

  String? _message;
  String? get message => _message;

  bool _busy = false;
  bool get busy => _busy;

  Future<void> load() async {
    _status = QrCodesStatus.loading;
    _message = null;
    notifyListeners();

    try {
      final results = await Future.wait<Object?>([
        _repository.getActive(_vehicleId),
        _repository.getHistory(_vehicleId),
        _repository.getSavedSecret(_vehicleId),
      ]);
      _active = results[0] as VehicleQrCode?;
      _history = results[1] as List<VehicleQrCode>;
      final secret = results[2] as SavedQrSecret?;
      _publicUrl = _active != null && secret?.qrCodeId == _active!.id
          ? secret?.publicUrl
          : null;
      _status = QrCodesStatus.ready;
      _onStatusChanged(_active != null);
    } on ApiException catch (error) {
      _message = error.message;
      _status = QrCodesStatus.error;
    } catch (_) {
      _message = 'The QR details could not be loaded. Please try again.';
      _status = QrCodesStatus.error;
    }
    notifyListeners();
  }

  Future<void> generate() => _issue(regenerate: false);

  Future<void> regenerate() => _issue(regenerate: true);

  Future<void> _issue({required bool regenerate}) async {
    if (_busy) return;
    _setBusy(true);
    try {
      final issued = regenerate
          ? await _repository.regenerate(_vehicleId)
          : await _repository.generate(_vehicleId);
      _active = issued.qrCode;
      _publicUrl = issued.publicUrl;
      _history = [
        issued.qrCode,
        ..._history.where((item) => item.id != issued.qrCode.id),
      ];
      _message = null;
      _status = QrCodesStatus.ready;
      _onStatusChanged(true);
    } finally {
      _setBusy(false);
    }
  }

  Future<void> revoke() async {
    if (_busy) return;
    _setBusy(true);
    try {
      await _repository.revoke(_vehicleId);
      final revokedAt = DateTime.now().toUtc();
      final current = _active;
      _history = [
        for (final item in _history)
          if (item.id == current?.id)
            VehicleQrCode(
              id: item.id,
              vehicleId: item.vehicleId,
              activatedAt: item.activatedAt,
              revokedAt: revokedAt,
              isActive: false,
            )
          else
            item,
      ];
      _active = null;
      _publicUrl = null;
      _onStatusChanged(false);
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    _busy = value;
    notifyListeners();
  }
}
