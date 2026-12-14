import 'package:flutter/material.dart';

import '../features/auth/application/auth_controller.dart';
import '../features/auth/application/auth_scope.dart';
import '../features/auth/data/auth_api_client.dart';
import '../features/auth/data/auth_store.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/home/presentation/owner_shell.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../shared/widgets/carbell_logo.dart';
import 'theme/carbell_theme.dart';

abstract final class CarBellRoutes {
  static const signIn = '/sign-in';
  static const register = '/register';
}

class CarBellApp extends StatefulWidget {
  const CarBellApp({super.key, this.authStore});

  final AuthStore? authStore;

  @override
  State<CarBellApp> createState() => _CarBellAppState();
}

class _CarBellAppState extends State<CarBellApp> {
  late final AuthController _authController;

  @override
  void initState() {
    super.initState();
    final store = widget.authStore ?? SecureAuthStore();
    _authController = AuthController(api: AuthApiClient(store), store: store);
    _authController.restoreSession();
  }

  @override
  void dispose() {
    _authController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      controller: _authController,
      child: AnimatedBuilder(
        animation: _authController,
        builder: (context, _) {
          final home = switch (_authController.status) {
            AuthStatus.initializing => const _SessionSplash(),
            AuthStatus.signedOut => const WelcomeScreen(),
            AuthStatus.authenticated => const OwnerShell(),
          };

          return MaterialApp(
            key: ValueKey(_authController.status),
            title: 'CarBell',
            debugShowCheckedModeBanner: false,
            theme: CarBellTheme.light(),
            home: home,
            routes: {
              CarBellRoutes.signIn: (_) =>
                  const AuthScreen(mode: AuthMode.signIn),
              CarBellRoutes.register: (_) =>
                  const AuthScreen(mode: AuthMode.register),
            },
          );
        },
      ),
    );
  }
}

class _SessionSplash extends StatelessWidget {
  const _SessionSplash();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CarBellLogo(),
              SizedBox(height: 18),
              Text('A doorbell for your car.'),
              SizedBox(height: 28),
              SizedBox.square(
                dimension: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
