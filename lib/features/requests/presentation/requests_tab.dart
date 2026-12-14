import 'package:flutter/material.dart';

import '../../../app/theme/carbell_colors.dart';
import '../../../core/network/api_exception.dart';
import '../../auth/application/auth_scope.dart';
import '../application/contact_requests_controller.dart';
import '../data/contact_request.dart';
import '../data/contact_requests_repository.dart';

class RequestsTab extends StatefulWidget {
  const RequestsTab({super.key});

  @override
  State<RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<RequestsTab> {
  late final ContactRequestsController _controller;
  bool _initialized = false;
  int _segment = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _controller = ContactRequestsController(
      ContactRequestsApiRepository(AuthScope.of(context).api),
    );
    _initialized = true;
    _controller.load();
  }

  @override
  void dispose() {
    if (_initialized) _controller.dispose();
    super.dispose();
  }

  Future<void> _open(ContactRequest request) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (context) => ContactRequestDetailScreen(
          request: request,
          controller: _controller,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Requests')),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final visible = _segment == 0
              ? _controller.active
              : _controller.history;
          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Active')),
                    ButtonSegment(value: 1, label: Text('History')),
                  ],
                  selected: {_segment},
                  onSelectionChanged: (selection) {
                    setState(() => _segment = selection.single);
                  },
                ),
                const SizedBox(height: 20),
                switch (_controller.status) {
                  ContactRequestsStatus.loading => const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  ContactRequestsStatus.error => _RequestsError(
                    message: _controller.message!,
                    onRetry: _controller.load,
                  ),
                  ContactRequestsStatus.ready when visible.isEmpty =>
                    _RequestsEmpty(active: _segment == 0),
                  ContactRequestsStatus.ready => Column(
                    children: [
                      for (var i = 0; i < visible.length; i++) ...[
                        _RequestCard(
                          request: visible[i],
                          onTap: () => _open(visible[i]),
                        ),
                        if (i < visible.length - 1) const SizedBox(height: 12),
                      ],
                    ],
                  ),
                },
                if (_controller.status == ContactRequestsStatus.ready &&
                    _controller.hasMore) ...[
                  const SizedBox(height: 18),
                  OutlinedButton(
                    onPressed: _controller.loadingMore
                        ? null
                        : _controller.loadMore,
                    child: Text(
                      _controller.loadingMore ? 'Loading…' : 'Load more',
                    ),
                  ),
                  if (_controller.paginationMessage case final message?) ...[
                    const SizedBox(height: 8),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({required this.request, required this.onTap});

  final ContactRequest request;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pending = request.isPending;
    return Card(
      color: pending ? const Color(0xFFFFFAF0) : null,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 12,
                    color: pending
                        ? CarBellColors.amber
                        : CarBellColors.secondaryText,
                  ),
                  const Spacer(),
                  Text(
                    _relativeTime(request.requestedAt),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                request.reasonDisplayText,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.directions_car_outlined, size: 20),
                  const SizedBox(width: 8),
                  Expanded(child: Text(request.vehicleDisplayName)),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: 14),
              _RequestStatus(request: request),
            ],
          ),
        ),
      ),
    );
  }
}

class ContactRequestDetailScreen extends StatefulWidget {
  const ContactRequestDetailScreen({
    super.key,
    required this.request,
    required this.controller,
  });

  final ContactRequest request;
  final ContactRequestsController controller;

  @override
  State<ContactRequestDetailScreen> createState() =>
      _ContactRequestDetailScreenState();
}

class _ContactRequestDetailScreenState
    extends State<ContactRequestDetailScreen> {
  late ContactRequest _request;

  @override
  void initState() {
    super.initState();
    _request = widget.request;
  }

  Future<void> _respond() async {
    final response = await showModalBottomSheet<_ResponseOption>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => const _ResponseSheet(),
    );
    if (response == null || !mounted) return;

    try {
      final updated = await widget.controller.respond(
        _request.id,
        response.code,
      );
      if (mounted) {
        setState(() => _request = updated);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Response sent: ${response.label}.')),
        );
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
      if (error.statusCode == 409) {
        await widget.controller.load();
        if (mounted) Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Card(
            color: _request.isPending ? const Color(0xFFFFFAF0) : null,
            child: Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _RequestStatus(request: _request),
                  const SizedBox(height: 18),
                  Text(
                    _request.reasonDisplayText,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 18),
                  _DetailRow(
                    icon: Icons.directions_car_outlined,
                    label: 'Vehicle',
                    value: _request.vehicleDisplayName,
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.schedule_rounded,
                    label: 'Received',
                    value: _dateTime(_request.requestedAt),
                  ),
                  const SizedBox(height: 14),
                  _DetailRow(
                    icon: Icons.timer_outlined,
                    label: _request.isPending ? 'Expires' : 'Closed',
                    value: _request.isPending
                        ? _dateTime(_request.expiresAt)
                        : _request.responseDisplayText ?? 'Request expired',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Material(
            color: Color(0xFFEAF2FF),
            borderRadius: BorderRadius.all(Radius.circular(18)),
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: CarBellColors.primary),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'The sender cannot see your identity or contact details. Choose only a predefined response.',
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_request.isPending) ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _respond,
              icon: const Icon(Icons.reply_rounded),
              label: const Text('Respond'),
            ),
          ],
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: CarBellColors.secondaryText),
        const SizedBox(width: 12),
        SizedBox(
          width: 76,
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ResponseSheet extends StatelessWidget {
  const _ResponseSheet();

  static const options = [
    _ResponseOption('on_my_way', 'On my way', Icons.directions_walk_rounded),
    _ResponseOption('resolved', 'Resolved', Icons.check_circle_outline),
    _ResponseOption(
      'unable_to_respond',
      'Unable to respond',
      Icons.schedule_outlined,
    ),
    _ResponseOption(
      'not_my_vehicle',
      'This is not my vehicle',
      Icons.wrong_location_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Choose a response',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Text(
            'The scanner sees only the response you choose.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 18),
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton.icon(
                onPressed: () => Navigator.pop(context, option),
                icon: Icon(option.icon),
                label: Text(option.label),
              ),
            ),
        ],
      ),
    );
  }
}

class _ResponseOption {
  const _ResponseOption(this.code, this.label, this.icon);

  final String code;
  final String label;
  final IconData icon;
}

class _RequestStatus extends StatelessWidget {
  const _RequestStatus({required this.request});

  final ContactRequest request;

  @override
  Widget build(BuildContext context) {
    final status = request.effectiveStatus;
    final (label, background, foreground) = switch (status) {
      'pending' => (
        'Waiting for you',
        const Color(0xFFFFEDC8),
        const Color(0xFFA15D00),
      ),
      'responded' => (
        request.responseDisplayText ?? 'Responded',
        const Color(0xFFE5F6EF),
        CarBellColors.success,
      ),
      _ => ('Expired', CarBellColors.muted, CarBellColors.secondaryText),
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: foreground,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _RequestsEmpty extends StatelessWidget {
  const _RequestsEmpty({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(
              Icons.notifications_none_rounded,
              size: 54,
              color: CarBellColors.secondaryText,
            ),
            const SizedBox(height: 14),
            Text(
              active ? 'No active requests' : 'No request history',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              active
                  ? 'You are all caught up. New CarBell requests will appear here.'
                  : 'Completed and expired requests will appear here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestsError extends StatelessWidget {
  const _RequestsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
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

String _relativeTime(DateTime value) {
  final difference = DateTime.now().toUtc().difference(value);
  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inMinutes < 60) return '${difference.inMinutes} min ago';
  if (difference.inHours < 24) return '${difference.inHours} hr ago';
  return '${difference.inDays} d ago';
}

String _dateTime(DateTime value) {
  final local = value.toLocal();
  final hour = local.hour == 0
      ? 12
      : local.hour > 12
      ? local.hour - 12
      : local.hour;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour >= 12 ? 'PM' : 'AM';
  return '${local.day}/${local.month}/${local.year} · $hour:$minute $period';
}
