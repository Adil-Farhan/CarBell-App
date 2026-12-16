import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

import '../../../app/theme/carbell_colors.dart';
import '../../../core/network/api_exception.dart';
import '../application/contact_requests_controller.dart';
import '../data/contact_request.dart';

class RequestsTab extends StatefulWidget {
  const RequestsTab({super.key, required this.controller, this.showActive});
  final ContactRequestsController controller;

  final Listenable? showActive;
  @override
  State<RequestsTab> createState() => _RequestsTabState();
}

class _RequestsTabState extends State<RequestsTab> {
  ContactRequestsController get _controller => widget.controller;
  bool history = false;
  String filter = 'All';
  String? vehicle;
  String? query;
  final sending = <String>{};
  Timer? timer;
  bool ticking = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    ticking = TickerMode.of(context);
    schedule();
  }

  @override
  void initState() {
    super.initState();
    widget.showActive?.addListener(reset);
    widget.controller.addListener(schedule);
    schedule();
  }

  void reset() {
    setState(() {
      history = false;
      vehicle = null;
    });
    schedule();
  }

  void schedule() {
    timer?.cancel();
    if (!ticking) return;
    final pending = _controller.active;
    if (pending.isEmpty) return;
    final now = DateTime.now();
    final next = pending
        .map((r) => r.expiresAt.difference(now).inMilliseconds)
        .reduce((a, b) => a < b ? a : b);
    timer = Timer(
      Duration(milliseconds: next.clamp(1, history ? 60000 : 1000).toInt()),
      () {
        setState(() {});
        schedule();
      },
    );
  }

  @override
  void dispose() {
    widget.showActive?.removeListener(reset);
    widget.controller.removeListener(schedule);
    timer?.cancel();
    super.dispose();
  }

  Future<void> reply(ContactRequest r, _ResponseOption option) async {
    if (!r.isPending || !sending.add(r.id)) return;
    setState(() {});
    try {
      await _controller.respond(r.id, option.code);
      if (!mounted) return;
      HapticFeedback.lightImpact();
      feedback('Response sent: ${option.label}');
    } on ApiException catch (e) {
      if (!mounted) return;
      feedback(e.message);
      if (e.statusCode == 409) await _controller.load();
    } catch (_) {
      if (mounted) feedback('Could not send your reply. Please try again.');
    } finally {
      if (mounted) setState(() => sending.remove(r.id));
    }
  }

  void feedback(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void open(ContactRequest r) {
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            ContactRequestDetailScreen(request: r, controller: _controller),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) {
      final cars = {
        for (final r in _controller.items) r.vehicleId: r.vehicleDisplayName,
      };
      final selected = cars.containsKey(vehicle) ? vehicle : null;
      bool matches(ContactRequest r) =>
          selected == null || r.vehicleId == selected;
      final active = _controller.active.where(matches).toList()
        ..sort((a, b) => a.expiresAt.compareTo(b.expiresAt));
      final term = query?.trim().toLowerCase() ?? '';
      final past = !history
          ? <ContactRequest>[]
          : (_controller.history.where(matches).where((r) {
                if (filter == 'Answered' && r.effectiveStatus != 'responded') {
                  return false;
                }
                if (filter == 'Expired' && r.effectiveStatus != 'expired') {
                  return false;
                }
                return [
                  r.vehicleDisplayName,
                  r.reasonDisplayText,
                  r.responseDisplayText ?? '',
                  r.effectiveStatus,
                ].any((v) => v.toLowerCase().contains(term));
              }).toList()
              ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt)));
      final groups = <DateTime, List<ContactRequest>>{};
      for (final r in past) {
        (groups[DateUtils.dateOnly(r.requestedAt.toLocal())] ??= []).add(r);
      }
      final compact =
          MediaQuery.sizeOf(context).width < 360 ||
          MediaQuery.textScalerOf(context).scale(16) > 19;
      final picker = PopupMenuButton<String>(
        tooltip: 'Filter by vehicle',
        initialValue: selected ?? '',
        onSelected: (v) => setState(() => vehicle = v.isEmpty ? null : v),
        itemBuilder: (_) => [
          const PopupMenuItem(value: '', child: Text('All vehicles')),
          for (final car in cars.entries)
            PopupMenuItem(value: car.key, child: Text(car.value)),
        ],
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.directions_car_outlined, size: 18),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  cars[selected] ?? 'All vehicles',
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.expand_more, size: 18),
            ],
          ),
        ),
      );
      const title = Text(
        'Requests',
        style: TextStyle(fontSize: 29, fontWeight: FontWeight.w800),
      );
      Widget tab(String text, bool value) {
        final color = history == value
            ? CarBellColors.primary
            : CarBellColors.secondaryText;
        return Expanded(
          child: Semantics(
            selected: history == value,
            button: true,
            child: InkWell(
              onTap: () {
                FocusScope.of(context).unfocus();
                setState(() => history = value);
                schedule();
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      width: 3,
                      color: history == value ? color : CarBellColors.border,
                    ),
                  ),
                ),
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      text,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: color,
                        fontSize: 16,
                      ),
                    ),
                    if (!value)
                      Badge(
                        backgroundColor: color,
                        label: Text('${active.length}'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      }

      return Scaffold(
        backgroundColor: const Color(0xfff5f7fb),
        body: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: _controller.load,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
              children: [
                if (compact) ...[
                  title,
                  const SizedBox(height: 8),
                  Align(alignment: Alignment.centerLeft, child: picker),
                ] else
                  Row(
                    children: [
                      const Expanded(child: title),
                      Flexible(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: picker,
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 12),
                Row(children: [tab('Active', false), tab('History', true)]),
                const SizedBox(height: 16),
                if (history) ...[
                  Wrap(
                    spacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final label in ['All', 'Answered', 'Expired'])
                        ChoiceChip(
                          label: Text(label),
                          showCheckmark: false,
                          labelPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                          ),
                          side: BorderSide.none,
                          backgroundColor: Colors.white,
                          selectedColor: _navy,
                          labelStyle: TextStyle(
                            color: filter == label ? Colors.white : _navy,
                          ),
                          selected: filter == label,
                          onSelected: (_) => setState(() => filter = label),
                        ),
                      IconButton(
                        tooltip: query == null
                            ? 'Search history'
                            : 'Close search',
                        icon: Icon(query == null ? Icons.search : Icons.close),
                        onPressed: () =>
                            setState(() => query = query == null ? '' : null),
                      ),
                    ],
                  ),
                  if (query != null)
                    TextField(
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search vehicle, reason or reply',
                      ),
                      onChanged: (v) => setState(() => query = v),
                    ),
                  const SizedBox(height: 10),
                ],
                if (_controller.status == ContactRequestsStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else if (_controller.status == ContactRequestsStatus.error)
                  _RequestsError(
                    message: _controller.message!,
                    onRetry: _controller.load,
                  )
                else if (history ? past.isEmpty : active.isEmpty)
                  if (selected != null ||
                      (history && (filter != 'All' || term.isNotEmpty)))
                    const Center(child: Text('No matching requests'))
                  else
                    _RequestsEmpty(active: !history)
                else if (history)
                  for (final group in groups.entries) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _day(context, group.key),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          for (final r in group.value) ...[
                            if (r != group.value.first)
                              const Divider(height: 1, indent: 66),
                            _HistoryRow(r, () => open(r)),
                          ],
                        ],
                      ),
                    ),
                  ]
                else
                  for (final r in active)
                    _ActiveCard(
                      key: ValueKey(r.id),
                      request: r,
                      busy: sending.contains(r.id),
                      open: () => open(r),
                      reply: (option) => reply(r, option),
                    ),
                if (_controller.status == ContactRequestsStatus.ready &&
                    _controller.hasMore) ...[
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: _controller.loadingMore
                        ? null
                        : _controller.loadMore,
                    child: Text(
                      _controller.loadingMore ? 'Loading…' : 'Load more',
                    ),
                  ),
                  if (_controller.paginationMessage case final message?)
                    Text(message),
                ],
              ],
            ),
          ),
        ),
      );
    },
  );

  String _day(BuildContext context, DateTime day) {
    final today = DateUtils.dateOnly(DateTime.now());
    if (day == today) return 'Today';
    if (day == DateTime(today.year, today.month, today.day - 1)) {
      return 'Yesterday';
    }
    return MaterialLocalizations.of(context).formatMediumDate(day);
  }
}

const _navy = Color(0xff112745);

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({
    super.key,
    required this.request,
    required this.busy,
    required this.open,
    required this.reply,
  });
  final ContactRequest request;
  final bool busy;
  final VoidCallback open;
  final ValueChanged<_ResponseOption> reply;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final left = r.expiresAt.difference(DateTime.now());
    final seconds = (left.inMilliseconds / 1000).ceil();
    if (seconds <= 0) return const SizedBox.shrink();
    final urgent = seconds <= 120;
    final ink = urgent ? Colors.white : _navy;
    final muted = urgent
        ? const Color(0xffc0cfe5)
        : CarBellColors.secondaryText;
    final accent = urgent ? const Color(0xffffc36a) : CarBellColors.primary;
    final soft = urgent ? const Color(0xff223d60) : const Color(0xffeaf2ff);
    final icon = switch (r.reasonCode) {
      'lights_on' => Icons.light_mode_outlined,
      'window_open' => Icons.window_outlined,
      'alarm_sounding' => Icons.notifications_active_outlined,
      'vehicle_damage' => Icons.warning_amber_rounded,
      _ => Icons.directions_car_outlined,
    };
    Widget button(
      _ResponseOption option, {
      bool primary = false,
      String? label,
    }) => FilledButton(
      style: FilledButton.styleFrom(
        backgroundColor: primary
            ? (urgent ? Colors.white : CarBellColors.primary)
            : soft,
        foregroundColor: primary ? (urgent ? _navy : Colors.white) : ink,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      onPressed: busy ? null : () => reply(option),
      child: Text(
        label ?? option.label,
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
    );
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: urgent ? _navy : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x110e2850),
            offset: Offset(0, 3),
            blurRadius: 6,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: busy ? null : open,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 19,
                    backgroundColor: soft,
                    child: Icon(icon, color: accent, size: 21),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.reasonDisplayText,
                          style: TextStyle(
                            color: ink,
                            fontSize: 19,
                            height: 1.2,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${r.vehicleDisplayName}  ·  ${_relativeTime(r.requestedAt)}',
                          style: TextStyle(color: muted, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 19, color: muted),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Icon(Icons.timer_outlined, color: accent, size: 18),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')} left',
                  style: TextStyle(color: accent, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: LinearProgressIndicator(
                  value: busy
                      ? null
                      : (left.inMilliseconds /
                                r.expiresAt
                                    .difference(r.requestedAt)
                                    .inMilliseconds)
                            .clamp(0.0, 1.0),
                  backgroundColor: soft,
                  color: accent,
                  borderRadius: BorderRadius.circular(6),
                  minHeight: 5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, c) {
              final narrow =
                  c.maxWidth < 290 ||
                  MediaQuery.textScalerOf(context).scale(14) > 16;
              final now = button(ResponseSheet.coming, primary: true);
              final resolved = button(ResponseSheet.resolved);
              final eta = Row(
                children: [
                  for (final n in [2, 5, 15]) ...[
                    if (n != 2) const SizedBox(width: 6),
                    Expanded(
                      child: button(
                        _ResponseOption(
                          'eta_$n',
                          '$n minutes',
                          Icons.timer_outlined,
                        ),
                        label: '$n min',
                      ),
                    ),
                  ],
                ],
              );
              final label = Text(
                'Arriving in',
                style: TextStyle(color: muted, fontSize: 14),
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (narrow) ...[
                    now,
                    const SizedBox(height: 8),
                    resolved,
                  ] else
                    Row(
                      children: [
                        Expanded(flex: 3, child: now),
                        const SizedBox(width: 8),
                        Expanded(flex: 2, child: resolved),
                      ],
                    ),
                  const SizedBox(height: 8),
                  if (narrow) ...[
                    label,
                    const SizedBox(height: 6),
                    eta,
                  ] else
                    Row(
                      children: [
                        label,
                        const SizedBox(width: 10),
                        Expanded(child: eta),
                      ],
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow(this.r, this.open);
  final ContactRequest r;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    final (color, icon, label) = r.effectiveStatus == 'expired'
        ? (
            CarBellColors.secondaryText,
            Icons.schedule,
            'Expired without a reply',
          )
        : r.responseCode == 'resolved'
        ? (CarBellColors.success, Icons.check_circle_outline, 'Resolved')
        : (
            CarBellColors.primary,
            Icons.reply,
            r.responseDisplayText == null
                ? 'Answered'
                : 'You replied · ${r.responseDisplayText}',
          );
    final time = MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(r.requestedAt.toLocal()),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
    return InkWell(
      onTap: open,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withValues(alpha: .10),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.reasonDisplayText,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${r.vehicleDisplayName}  ·  $time',
                    style: const TextStyle(
                      fontSize: 13,
                      color: CarBellColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    style: TextStyle(
                      color: color,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: CarBellColors.secondaryText,
            ),
          ],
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
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const ResponseSheet(),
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

class ResponseSheet extends StatelessWidget {
  const ResponseSheet({super.key});

  static const coming = _ResponseOption(
    'on_my_way',
    'Coming now',
    Icons.directions_walk_rounded,
  );
  static const resolved = _ResponseOption(
    'resolved',
    'Resolved',
    Icons.check_circle_outline,
  );
  static const other = [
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
    void choose(_ResponseOption option) => Navigator.pop(context, option);
    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose a response',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            const Text(
              'Only your reply is shared with the person who scanned your QR.',
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => choose(coming),
              icon: const Icon(Icons.directions_walk_rounded),
              label: const Text('Coming now'),
            ),
            const SizedBox(height: 18),
            Text(
              'I’ll be there in',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, c) {
                final wide =
                    c.maxWidth >= 268 &&
                    MediaQuery.textScalerOf(context).scale(16) <= 19;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final n in [2, 5, 15])
                      SizedBox(
                        width: wide ? (c.maxWidth - 16) / 3 : c.maxWidth,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 12,
                            ),
                          ),
                          onPressed: () => choose(
                            _ResponseOption(
                              'eta_$n',
                              '$n minutes',
                              Icons.timer_outlined,
                            ),
                          ),
                          child: Text('$n min'),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => choose(resolved),
              icon: Icon(resolved.icon),
              label: Text(resolved.label),
            ),
            ExpansionTile(
              title: const Text('More responses'),
              children: [
                for (final o in other)
                  ListTile(
                    leading: Icon(o.icon),
                    title: Text(o.label),
                    onTap: () => choose(o),
                  ),
              ],
            ),
          ],
        ),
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
