import 'package:flutter/material.dart';

import '../../../app/theme/carbell_colors.dart';
import '../../../shared/widgets/mutexia_credit.dart';
import '../../../shared/widgets/privacy_banner.dart';
import '../../activity/presentation/activity_tab.dart';
import '../../auth/application/auth_scope.dart';
import '../../notifications/push_session.dart';
import '../../requests/application/contact_requests_controller.dart';
import '../../requests/data/contact_requests_repository.dart';
import '../../requests/presentation/requests_tab.dart';
import '../../vehicles/presentation/home_tab.dart';

class OwnerShell extends StatefulWidget {
  const OwnerShell({super.key});

  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> with WidgetsBindingObserver {
  PushSession? _push;
  final _showActive = ValueNotifier<int>(0);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _push?.sync();
      _requests.load();
    }
  }

  void _showRequests() {
    if (!mounted) return;
    Navigator.of(context).popUntil((route) => route.isFirst);
    _showActive.value++;
    setState(() => _index = 1);
  }

  void _onPush(bool opened) {
    if (!mounted) return;
    _requests.load();
    if (opened) {
      _showRequests();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('New vehicle contact request'),
          action: SnackBarAction(label: 'View', onPressed: _showRequests),
        ),
      );
    }
  }

  int _index = 0;
  late final List<Widget> _pages;

  late final ContactRequestsController _requests;
  bool _initialized = false;

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _showActive.dispose();
    _push?.dispose();
    if (_initialized) _requests.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _requests = ContactRequestsController(
      ContactRequestsApiRepository(AuthScope.of(context).api),
    );
    _initialized = true;
    WidgetsBinding.instance.addObserver(this);
    _push = PushSession(AuthScope.of(context).api, _onPush)..start();
    _requests.load();
    _pages = [
      HomeTab(
        requests: _requests,
        onRequests: _showRequests,
        onSeeAllActivity: () => setState(() => _index = 2),
      ),
      RequestsTab(controller: _requests, showActive: _showActive),
      const ActivityTab(),
      const _SettingsTab(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _pages.length; i++)
            TickerMode(enabled: i == _index, child: _pages[i]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        labelBehavior:
            MediaQuery.sizeOf(context).width < 350 ||
                MediaQuery.textScalerOf(context).scale(12) > 15
            ? NavigationDestinationLabelBehavior.onlyShowSelected
            : NavigationDestinationLabelBehavior.alwaysShow,
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Requests',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule_outlined),
            selectedIcon: Icon(Icons.schedule_rounded),
            label: 'Activity',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(top: false, child: child),
    );
  }
}

class _SettingsTab extends StatelessWidget {
  const _SettingsTab();

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sign out?',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 10),
              Text(
                'You’ll need to sign in again to manage your vehicles.',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => Navigator.pop(sheetContext, true),
                child: const Text('Sign out'),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: () => Navigator.pop(sheetContext, false),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true && context.mounted) {
      await AuthScope.of(context).logout();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _Page(
      title: 'Settings',
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Column(
              children: const [
                _Setting(
                  icon: Icons.person_outline_rounded,
                  title: 'Account',
                  subtitle: 'Profile, email, preferences',
                ),
                Divider(height: 1, indent: 64),
                _Setting(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notification devices',
                  subtitle: 'Manage your devices',
                ),
                Divider(height: 1, indent: 64),
                _Setting(
                  icon: Icons.shield_outlined,
                  title: 'Privacy & security',
                  subtitle: 'Data, security, controls',
                ),
                Divider(height: 1, indent: 64),
                _Setting(
                  icon: Icons.help_outline_rounded,
                  title: 'Help',
                  subtitle: 'FAQs, support, feedback',
                ),
                Divider(height: 1, indent: 64),
                _Setting(
                  icon: Icons.info_outline_rounded,
                  title: 'About CarBell',
                  subtitle: 'Version 1.0.0',
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const PrivacyBanner(
            message:
                'Your identity and contact details are never shown to people who scan your QR.',
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: CarBellColors.danger,
              side: const BorderSide(color: CarBellColors.danger),
            ),
            onPressed: () => _confirmSignOut(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Sign out'),
          ),
          const MutexiaCredit(),
        ],
      ),
    );
  }
}

class _Setting extends StatelessWidget {
  const _Setting({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      leading: Icon(icon, color: CarBellColors.ink),
      title: Text(title, style: Theme.of(context).textTheme.titleMedium),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {},
    );
  }
}
