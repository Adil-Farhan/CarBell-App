import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../app/theme/carbell_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/privacy_banner.dart';
import '../../auth/application/auth_scope.dart';
import '../../qr_codes/application/qr_codes_controller.dart';
import '../../qr_codes/presentation/share_qr_screen.dart';
import '../../qr_codes/data/qr_code.dart';
import '../../qr_codes/data/qr_codes_repository.dart';
import '../../qr_codes/data/qr_secret_store.dart';
import '../application/vehicles_controller.dart';
import '../data/vehicle.dart';

class VehicleDetailScreen extends StatefulWidget {
  const VehicleDetailScreen({
    super.key,
    required this.vehicle,
    required this.vehiclesController,
  });

  final Vehicle vehicle;
  final VehiclesController vehiclesController;

  @override
  State<VehicleDetailScreen> createState() => _VehicleDetailScreenState();
}

class _VehicleDetailScreenState extends State<VehicleDetailScreen> {
  late Vehicle _vehicle;
  late final QrCodesController _qrController;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _vehicle = widget.vehicle;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    _qrController = QrCodesController(
      vehicleId: _vehicle.id,
      repository: QrCodesApiRepository(
        AuthScope.of(context).api,
        SecureQrSecretStore(),
      ),
      onStatusChanged: (hasActiveQr) {
        widget.vehiclesController.updateQrStatus(_vehicle.id, hasActiveQr);
        if (mounted) {
          setState(() {
            _vehicle = _vehicle.copyWith(hasActiveQr: hasActiveQr);
          });
        }
      },
    );
    _initialized = true;
    _qrController.load();
  }

  @override
  void dispose() {
    if (_initialized) _qrController.dispose();
    super.dispose();
  }

  Future<void> _editVehicle() async {
    final updated = await showModalBottomSheet<Vehicle>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => _EditVehicleSheet(
        vehicle: _vehicle,
        controller: widget.vehiclesController,
      ),
    );
    if (updated != null && mounted) {
      setState(() => _vehicle = updated);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Vehicle details updated.')));
    }
  }

  Future<void> _archiveVehicle() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Archive this vehicle?'),
        content: const Text(
          'It will leave your active vehicle list and its QR code will stop accepting new requests.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: CarBellColors.danger,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Archive vehicle'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await widget.vehiclesController.archiveVehicle(_vehicle.id);
      if (mounted) Navigator.pop(context);
    } on ApiException catch (error) {
      if (mounted) _showError(error.message);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vehicle'),
        actions: [
          IconButton(
            onPressed: _editVehicle,
            tooltip: 'Edit vehicle',
            icon: const Icon(Icons.edit_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          _VehicleSummary(vehicle: _vehicle),
          const SizedBox(height: 24),
          Text('CarBell QR', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: _qrController,
            builder: (context, _) => switch (_qrController.status) {
              QrCodesStatus.loading => const _QrLoading(),
              QrCodesStatus.error => _QrError(
                message: _qrController.message!,
                onRetry: _qrController.load,
              ),
              QrCodesStatus.ready => _QrReady(
                controller: _qrController,
                vehicleName: _vehicle.displayName,
                showError: _showError,
              ),
            },
          ),
          const SizedBox(height: 24),
          const PrivacyBanner(
            message:
                'People who scan your QR never see your identity, phone number, vehicle nickname, make, or model.',
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: CarBellColors.danger,
              side: const BorderSide(color: CarBellColors.danger),
            ),
            onPressed: _archiveVehicle,
            icon: const Icon(Icons.archive_outlined),
            label: const Text('Archive vehicle'),
          ),
        ],
      ),
    );
  }
}

class _VehicleSummary extends StatelessWidget {
  const _VehicleSummary({required this.vehicle});

  final Vehicle vehicle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: CarBellColors.mint,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                color: CarBellColors.primary,
                size: 42,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicle.displayName,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    vehicle.description,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    vehicle.hasActiveQr ? 'Active QR' : 'QR not set up',
                    style: TextStyle(
                      color: vehicle.hasActiveQr
                          ? CarBellColors.success
                          : CarBellColors.secondaryText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QrReady extends StatelessWidget {
  const _QrReady({
    required this.controller,
    required this.vehicleName,
    required this.showError,
  });

  final QrCodesController controller;
  final String vehicleName;
  final ValueChanged<String> showError;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on ApiException catch (error) {
      showError(error.message);
    } catch (_) {
      showError('The QR action could not be completed. Please try again.');
    }
  }

  Future<void> _regenerate(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Replace this QR code?'),
        content: const Text(
          'The current printed QR will stop working immediately. Print and place the new QR on your vehicle.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Replace QR'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _run(context, controller.regenerate);
    }
  }

  Future<void> _revoke(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        scrollable: true,
        title: const Text('Deactivate this QR?'),
        content: const Text(
          'The printed QR will stop accepting new requests. You can generate another one later.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: CarBellColors.danger,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Deactivate'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await _run(context, controller.revoke);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = controller.active;
    if (active == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: [
              const Icon(
                Icons.qr_code_2_rounded,
                size: 64,
                color: CarBellColors.secondaryText,
              ),
              const SizedBox(height: 14),
              Text(
                'No active QR code',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Generate a private QR code to place on $vehicleName.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: controller.busy
                    ? null
                    : () => _run(context, controller.generate),
                icon: const Icon(Icons.qr_code_2_rounded),
                label: Text(
                  controller.busy ? 'Generating…' : 'Generate QR code',
                ),
              ),
            ],
          ),
        ),
      );
    }

    final publicUrl = controller.publicUrl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                if (publicUrl != null) ...[
                  Semantics(
                    label: 'Active QR code for $vehicleName',
                    image: true,
                    child: Container(
                      color: Colors.white,
                      padding: const EdgeInsets.all(12),
                      child: QrImageView(
                        data: publicUrl,
                        version: QrVersions.auto,
                        size: 220,
                        padding: const EdgeInsets.all(22),
                        eyeStyle: const QrEyeStyle(
                          eyeShape: QrEyeShape.square,
                          color: CarBellColors.ink,
                        ),
                        dataModuleStyle: const QrDataModuleStyle(
                          dataModuleShape: QrDataModuleShape.square,
                          color: CarBellColors.ink,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Active QR for $vehicleName',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    onPressed: controller.busy
                        ? null
                        : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ShareQrScreen(publicUrl: publicUrl),
                            ),
                          ),
                    icon: const Icon(Icons.ios_share_rounded),
                    label: const Text('Share & print QR'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: publicUrl));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('QR link copied.')),
                        );
                      }
                    },
                    icon: const Icon(Icons.copy_rounded),
                    label: const Text('Copy QR link'),
                  ),
                ] else ...[
                  const Icon(
                    Icons.phonelink_lock_outlined,
                    size: 54,
                    color: CarBellColors.secondaryText,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'QR is active on another installation',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'For security, its private token cannot be downloaded again. Replace it to create a printable copy on this device.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  'Activated ${_date(active.activatedAt)}',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                OutlinedButton.icon(
                  onPressed: controller.busy
                      ? null
                      : () => _regenerate(context),
                  icon: const Icon(Icons.refresh_rounded),
                  label: Text(controller.busy ? 'Working…' : 'Replace QR'),
                ),
                const SizedBox(height: 10),
                TextButton.icon(
                  onPressed: controller.busy ? null : () => _revoke(context),
                  icon: const Icon(Icons.block_rounded),
                  label: const Text('Deactivate QR'),
                ),
              ],
            ),
          ),
        ),
        if (controller.history.isNotEmpty) ...[
          const SizedBox(height: 22),
          Text('QR history', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (var i = 0; i < controller.history.length; i++) ...[
                  _QrHistoryTile(qrCode: controller.history[i]),
                  if (i < controller.history.length - 1)
                    const Divider(height: 1, indent: 64),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _QrHistoryTile extends StatelessWidget {
  const _QrHistoryTile({required this.qrCode});

  final VehicleQrCode qrCode;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: CircleAvatar(
        backgroundColor: qrCode.isActive
            ? const Color(0xFFEAF2FF)
            : CarBellColors.muted,
        child: Icon(
          Icons.qr_code_2_rounded,
          color: qrCode.isActive
              ? CarBellColors.primary
              : CarBellColors.secondaryText,
        ),
      ),
      title: Text(qrCode.isActive ? 'Active QR' : 'Previous QR'),
      subtitle: Text(
        [
          'Activated ${_date(qrCode.activatedAt)}',
          if (qrCode.revokedAt != null) 'Ended ${_date(qrCode.revokedAt!)}',
        ].join('\n'),
      ),
      trailing: qrCode.isActive
          ? const Icon(Icons.check_circle, color: CarBellColors.success)
          : null,
    );
  }
}

class _QrLoading extends StatelessWidget {
  const _QrLoading();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(36),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}

class _QrError extends StatelessWidget {
  const _QrError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditVehicleSheet extends StatefulWidget {
  const _EditVehicleSheet({required this.vehicle, required this.controller});

  final Vehicle vehicle;
  final VehiclesController controller;

  @override
  State<_EditVehicleSheet> createState() => _EditVehicleSheetState();
}

class _EditVehicleSheetState extends State<_EditVehicleSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _makeController;
  late final TextEditingController _modelController;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.vehicle.displayName);
    _makeController = TextEditingController(text: widget.vehicle.make);
    _modelController = TextEditingController(text: widget.vehicle.model);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _makeController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final updated = await widget.controller.updateVehicle(
        id: widget.vehicle.id,
        displayName: _nameController.text,
        make: _makeController.text,
        model: _modelController.text,
      );
      if (mounted) Navigator.pop(context, updated);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        4,
        24,
        24 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Edit vehicle',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameController,
                enabled: !_saving,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Vehicle nickname',
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Enter a nickname for this vehicle.'
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _makeController,
                enabled: !_saving,
                maxLength: 100,
                decoration: const InputDecoration(labelText: 'Make (optional)'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _modelController,
                enabled: !_saving,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Model (optional)',
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: const TextStyle(color: CarBellColors.danger),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'Saving…' : 'Save changes'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _saving ? null : () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _date(DateTime value) {
  final local = value.toLocal();
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${local.day} ${months[local.month - 1]} ${local.year}';
}
