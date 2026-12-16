import 'package:flutter/material.dart';

import '../../../app/theme/carbell_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../../shared/widgets/carbell_logo.dart';
import '../../../shared/widgets/privacy_banner.dart';
import '../../activity/application/activity_controller.dart';
import '../../activity/data/activity_item.dart';
import '../../activity/data/activity_repository.dart';
import '../../auth/application/auth_scope.dart';
import '../../requests/application/contact_requests_controller.dart';
import '../../requests/presentation/requests_tab.dart';
import '../application/vehicles_controller.dart';
import '../data/vehicle.dart';
import '../data/vehicles_repository.dart';
import 'vehicle_detail_screen.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({
    super.key,
    required this.requests,
    required this.onRequests,
    required this.onSeeAllActivity,
  });

  final ContactRequestsController requests;
  final VoidCallback onRequests;
  final VoidCallback onSeeAllActivity;

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  late final VehiclesController _controller;
  late final ActivityController _activityController;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;

    final auth = AuthScope.of(context);
    _controller = VehiclesController(VehiclesApiRepository(auth.api));
    _activityController = ActivityController(ActivityApiRepository(auth.api));
    _initialized = true;
    _controller.load();
    _activityController.load();
  }

  @override
  void dispose() {
    if (_initialized) {
      _controller.dispose();
      _activityController.dispose();
    }
    super.dispose();
  }

  Future<void> _showAddVehicle() async {
    final vehicle = await showModalBottomSheet<Vehicle>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => _AddVehicleSheet(controller: _controller),
    );
    if (vehicle != null && mounted) {
      _activityController.load();
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('${vehicle.displayName} was added.')),
        );
    }
  }

  Future<void> _openVehicle(Vehicle vehicle) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => VehicleDetailScreen(
          vehicle: vehicle,
          vehiclesController: _controller,
        ),
      ),
    );
    await _activityController.load();
  }

  Future<void> _refresh() async {
    await Future.wait([
      _controller.load(),
      _activityController.load(),
      widget.requests.load(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: CarBellLogo(compact: true),
        ),
        actions: [
          IconButton(
            onPressed: widget.onRequests,
            tooltip: 'Notifications',
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              children: [
                const SizedBox(height: 16),
                Text(_greeting(), style: Theme.of(context).textTheme.bodyLarge),
                Text(
                  'Your vehicles',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 22),
                if (_controller.message != null &&
                    _controller.vehicles.isNotEmpty) ...[
                  _InlineError(
                    message: _controller.message!,
                    onRetry: _controller.load,
                  ),
                  const SizedBox(height: 12),
                ],
                switch (_controller.status) {
                  VehiclesStatus.initial ||
                  VehiclesStatus.loading => const _LoadingVehicles(),
                  VehiclesStatus.error => _LoadError(
                    message: _controller.message!,
                    onRetry: _controller.load,
                  ),
                  VehiclesStatus.ready when _controller.vehicles.isEmpty =>
                    _EmptyVehicles(onAdd: _showAddVehicle),
                  VehiclesStatus.ready => Column(
                    children: [
                      for (var i = 0; i < _controller.vehicles.length; i++) ...[
                        _VehicleCard(
                          vehicle: _controller.vehicles[i],
                          onTap: () => _openVehicle(_controller.vehicles[i]),
                        ),
                        if (i < _controller.vehicles.length - 1)
                          const SizedBox(height: 12),
                      ],
                    ],
                  ),
                },
                if (_controller.status == VehiclesStatus.ready &&
                    _controller.vehicles.isNotEmpty) ...[
                  ListenableBuilder(
                    listenable: widget.requests,
                    builder: (context, _) {
                      final request = widget.requests.active.firstOrNull;
                      if (request == null) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: CarBellColors.navy,
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Awaiting reply · ${request.vehicleDisplayName}',
                                  style: const TextStyle(
                                    color: CarBellColors.amber,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  request.reasonDisplayText,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(color: Colors.white),
                                ),
                                const SizedBox(height: 16),
                                FilledButton.icon(
                                  icon: const Icon(Icons.reply_rounded),
                                  label: const Text('Respond'),
                                  onPressed: () async {
                                    await Navigator.of(context).push<void>(
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            ContactRequestDetailScreen(
                                              request: request,
                                              controller: widget.requests,
                                            ),
                                      ),
                                    );
                                    if (mounted) { await _activityController.load(); }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Recent activity',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: widget.onSeeAllActivity,
                        child: const Text('See all'),
                      ),
                    ],
                  ),
                  _RecentActivity(controller: _activityController),
                  const SizedBox(height: 20),
                  FilledButton.icon(
                    onPressed: _showAddVehicle,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add vehicle'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.vehicle, required this.onTap});

  final Vehicle vehicle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 70,
                height: 64,
                decoration: BoxDecoration(
                  color: CarBellColors.mint,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.directions_car_filled_rounded,
                  color: CarBellColors.primary,
                  size: 38,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      vehicle.displayName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      vehicle.description,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 8),
                    _StatusPill(
                      label: vehicle.hasActiveQr
                          ? 'Active QR'
                          : 'QR not set up',
                      active: vehicle.hasActiveQr,
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyVehicles extends StatelessWidget {
  const _EmptyVehicles({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 88,
              height: 88,
              decoration: const BoxDecoration(
                color: CarBellColors.mint,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.directions_car_filled_rounded,
                color: CarBellColors.primary,
                size: 46,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Add your first vehicle',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Give it a private nickname. You can create its CarBell QR code next.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 22),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add vehicle'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingVehicles extends StatelessWidget {
  const _LoadingVehicles();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(
        2,
        (index) => Padding(
          padding: EdgeInsets.only(bottom: index == 0 ? 12 : 0),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const _Skeleton(width: 70, height: 64),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        _Skeleton(width: 150, height: 18),
                        SizedBox(height: 10),
                        _Skeleton(width: 110, height: 14),
                        SizedBox(height: 12),
                        _Skeleton(width: 90, height: 24),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({required this.width, required this.height});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: CarBellColors.muted,
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 44,
              color: CarBellColors.secondaryText,
            ),
            const SizedBox(height: 14),
            Text(
              'Your vehicles could not be loaded',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),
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

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFEBEB),
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        leading: const Icon(
          Icons.wifi_off_rounded,
          color: CarBellColors.danger,
        ),
        title: Text(message),
        trailing: TextButton(onPressed: onRetry, child: const Text('Retry')),
      ),
    );
  }
}

class _RecentActivity extends StatelessWidget {
  const _RecentActivity({required this.controller});

  final ActivityController controller;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final items = controller.items.take(2).toList(growable: false);
        return switch (controller.status) {
          ActivityStatus.loading => const Card(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Center(
                child: SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
              ),
            ),
          ),
          ActivityStatus.error => Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: const Icon(Icons.cloud_off_outlined),
              title: Text(controller.message!),
              trailing: TextButton(
                onPressed: controller.load,
                child: const Text('Retry'),
              ),
            ),
          ),
          ActivityStatus.ready when items.isEmpty => const Card(
            child: ListTile(
              contentPadding: EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: CarBellColors.muted,
                child: Icon(
                  Icons.history_rounded,
                  color: CarBellColors.secondaryText,
                ),
              ),
              title: Text('No activity yet'),
              subtitle: Text('Your CarBell events will appear here.'),
            ),
          ),
          ActivityStatus.ready => Card(
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  _RecentActivityTile(item: items[i]),
                  if (i < items.length - 1)
                    const Divider(height: 1, indent: 72),
                ],
              ],
            ),
          ),
        };
      },
    );
  }
}

class _RecentActivityTile extends StatelessWidget {
  const _RecentActivityTile({required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final request = item.category == 'request';
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: request
            ? const Color(0xFFFFF1D5)
            : const Color(0xFFEAF2FF),
        child: Icon(
          item.category == 'qr'
              ? Icons.qr_code_2_rounded
              : request
              ? Icons.notifications_none_rounded
              : Icons.directions_car_outlined,
          color: request ? const Color(0xFFB66C00) : CarBellColors.primary,
        ),
      ),
      title: Text(item.text),
      subtitle: Text(_homeRelativeTime(item.occurredAt)),
    );
  }
}

String _homeRelativeTime(DateTime value) {
  final difference = DateTime.now().toUtc().difference(value);
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
  if (difference.inHours < 24) return '${difference.inHours} hr ago';
  return '${difference.inDays} d ago';
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.active});

  final String label;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: active ? const Color(0xFFEAF2FF) : CarBellColors.muted,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? CarBellColors.primary : CarBellColors.secondaryText,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _AddVehicleSheet extends StatefulWidget {
  const _AddVehicleSheet({required this.controller});

  final VehiclesController controller;

  @override
  State<_AddVehicleSheet> createState() => _AddVehicleSheetState();
}

class _AddVehicleSheetState extends State<_AddVehicleSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _makeController = TextEditingController();
  final _modelController = TextEditingController();
  bool _saving = false;
  String? _error;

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
      final vehicle = await widget.controller.createVehicle(
        displayName: _nameController.text,
        make: _makeController.text,
        model: _modelController.text,
      );
      if (mounted) Navigator.pop(context, vehicle);
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = error.message;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'The vehicle could not be added. Please try again.';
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
                'Add a vehicle',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Use a nickname you will recognize. Make and model are optional.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 22),
              TextFormField(
                controller: _nameController,
                enabled: !_saving,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Vehicle nickname',
                  hintText: 'Family car',
                  prefixIcon: Icon(Icons.directions_car_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a nickname for this vehicle.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _makeController,
                enabled: !_saving,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                maxLength: 100,
                decoration: const InputDecoration(
                  labelText: 'Make (optional)',
                  hintText: 'Toyota',
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _modelController,
                enabled: !_saving,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.done,
                maxLength: 100,
                onFieldSubmitted: (_) => _save(),
                decoration: const InputDecoration(
                  labelText: 'Model (optional)',
                  hintText: 'Corolla',
                ),
              ),
              const SizedBox(height: 8),
              const PrivacyBanner(
                message:
                    'The nickname, make, and model stay private. People who scan your QR only see approved contact options.',
              ),
              if (_error != null) ...[
                const SizedBox(height: 14),
                Text(
                  _error!,
                  style: const TextStyle(
                    color: CarBellColors.danger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _saving ? null : _save,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text('Save vehicle'),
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
