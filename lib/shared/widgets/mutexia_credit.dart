import 'package:flutter/material.dart';

import '../../app/theme/carbell_colors.dart';

class MutexiaCredit extends StatelessWidget {
  const MutexiaCredit({super.key});

  static const label = 'Powered by Mutexia';

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.only(top: 18),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: CarBellColors.secondaryText,
      ),
    ),
  );
}
