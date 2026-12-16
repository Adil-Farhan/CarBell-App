import 'package:flutter/material.dart';

import '../../../app/carbell_app.dart';
import '../../../app/theme/carbell_colors.dart';
import '../../../shared/widgets/mutexia_credit.dart';
import '../../../shared/widgets/carbell_logo.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: CarBellLogo(compact: true),
                      ),
                      const Spacer(),
                      const _WelcomeIllustration(),
                      const SizedBox(height: 36),
                      Text(
                        'A kinder way\nto reach a driver',
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'No phone numbers. No awkward notes. Just a helpful nudge.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const Spacer(),
                      FilledButton(
                        onPressed: () => Navigator.pushNamed(
                          context,
                          CarBellRoutes.register,
                        ),
                        child: const Text('Get started'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () =>
                            Navigator.pushNamed(context, CarBellRoutes.signIn),
                        child: const Text('I already have an account'),
                      ),
                      const MutexiaCredit(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _WelcomeIllustration extends StatelessWidget {
  const _WelcomeIllustration();

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.65,
      child: Container(
        decoration: BoxDecoration(
          color: CarBellColors.mint,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 28,
              bottom: 32,
              child: Icon(
                Icons.directions_car_filled_rounded,
                size: 112,
                color: Colors.blue.shade800,
              ),
            ),
            Positioned(
              right: 32,
              top: 28,
              child: Container(
                width: 92,
                height: 130,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: CarBellColors.border),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      backgroundColor: CarBellColors.primary,
                      child: Icon(
                        Icons.notifications_rounded,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 10),
                    Icon(Icons.qr_code_2_rounded, size: 42),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
