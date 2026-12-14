import 'package:carbell_app/app/carbell_app.dart';
import 'package:carbell_app/features/auth/data/auth_store.dart';
import 'package:carbell_app/features/auth/data/auth_tokens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('welcome routes to sign in', (tester) async {
    await tester.pumpWidget(CarBellApp(authStore: _MemoryAuthStore()));
    await tester.pumpAndSettle();

    expect(find.text('A kinder way\nto reach a driver'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);

    final signInButton = find.text('I already have an account');
    await tester.ensureVisible(signInButton);
    await tester.tap(signInButton);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
  });
}

class _MemoryAuthStore implements AuthStore {
  AuthTokens? tokens;

  @override
  Future<void> clear() async => tokens = null;

  @override
  Future<AuthTokens?> read() async => tokens;

  @override
  Future<void> write(AuthTokens value) async => tokens = value;
}
