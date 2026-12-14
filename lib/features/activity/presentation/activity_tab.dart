import 'package:flutter/material.dart';

import '../../../app/theme/carbell_colors.dart';
import '../../auth/application/auth_scope.dart';
import '../application/activity_controller.dart';
import '../data/activity_item.dart';
import '../data/activity_repository.dart';

enum _ActivityFilter { all, requests, qr, account }

class ActivityTab extends StatefulWidget {
  const ActivityTab({super.key});

  @override
  State<ActivityTab> createState() => _ActivityTabState();
}

class _ActivityTabState extends State<ActivityTab> {
  late final ActivityController _controller;
  bool _initialized = false;
  _ActivityFilter _filter = _ActivityFilter.all;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _controller = ActivityController(
      ActivityApiRepository(AuthScope.of(context).api),
    );
    _initialized = true;
    _controller.load();
  }

  @override
  void dispose() {
    if (_initialized) _controller.dispose();
    super.dispose();
  }

  List<ActivityItem> _visibleItems() {
    return _controller.items
        .where((item) {
          return switch (_filter) {
            _ActivityFilter.all => true,
            _ActivityFilter.requests => item.category == 'request',
            _ActivityFilter.qr => item.category == 'qr',
            _ActivityFilter.account => const {
              'identity',
              'security',
              'notification',
            }.contains(item.category),
          };
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Activity')),
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final items = _visibleItems();
          return RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: SegmentedButton<_ActivityFilter>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: _ActivityFilter.all,
                        label: Text('All'),
                      ),
                      ButtonSegment(
                        value: _ActivityFilter.requests,
                        label: Text('Requests'),
                      ),
                      ButtonSegment(
                        value: _ActivityFilter.qr,
                        label: Text('QR'),
                      ),
                      ButtonSegment(
                        value: _ActivityFilter.account,
                        label: Text('Account'),
                      ),
                    ],
                    selected: {_filter},
                    onSelectionChanged: (selection) {
                      setState(() => _filter = selection.single);
                    },
                  ),
                ),
                const SizedBox(height: 18),
                switch (_controller.status) {
                  ActivityStatus.loading => const Padding(
                    padding: EdgeInsets.all(48),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  ActivityStatus.error => _ActivityError(
                    message: _controller.message!,
                    onRetry: _controller.load,
                  ),
                  ActivityStatus.ready when items.isEmpty =>
                    const _ActivityEmpty(),
                  ActivityStatus.ready => Card(
                    child: Column(
                      children: [
                        for (var i = 0; i < items.length; i++) ...[
                          _ActivityTile(item: items[i]),
                          if (i < items.length - 1)
                            const Divider(height: 1, indent: 72),
                        ],
                      ],
                    ),
                  ),
                },
                if (_controller.status == ActivityStatus.ready &&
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

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({required this.item});

  final ActivityItem item;

  @override
  Widget build(BuildContext context) {
    final (icon, background, foreground) = switch (item.category) {
      'request' => (
        Icons.notifications_none_rounded,
        const Color(0xFFFFF1D5),
        const Color(0xFFB66C00),
      ),
      'qr' => (
        Icons.qr_code_2_rounded,
        const Color(0xFFEAF2FF),
        CarBellColors.primary,
      ),
      'vehicle' => (
        Icons.directions_car_outlined,
        CarBellColors.mint,
        CarBellColors.success,
      ),
      'security' => (
        Icons.shield_outlined,
        const Color(0xFFFFEBEB),
        CarBellColors.danger,
      ),
      _ => (
        Icons.person_outline_rounded,
        CarBellColors.muted,
        CarBellColors.secondaryText,
      ),
    };
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: CircleAvatar(
        backgroundColor: background,
        child: Icon(icon, color: foreground),
      ),
      title: Text(item.text),
      subtitle: Text(_dateTime(item.occurredAt)),
    );
  }
}

class _ActivityEmpty extends StatelessWidget {
  const _ActivityEmpty();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          children: [
            const Icon(
              Icons.history_rounded,
              size: 54,
              color: CarBellColors.secondaryText,
            ),
            const SizedBox(height: 14),
            Text(
              'No activity yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'CarBell will record account, vehicle, QR, and request events here.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

class _ActivityError extends StatelessWidget {
  const _ActivityError({required this.message, required this.onRetry});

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
