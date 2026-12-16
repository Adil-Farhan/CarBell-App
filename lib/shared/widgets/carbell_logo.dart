import 'package:flutter/material.dart';

import '../../app/theme/carbell_colors.dart';

class CarBellLogo extends StatelessWidget {
  const CarBellLogo({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 36.0 : 76.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: CarBellColors.primary,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.notifications_rounded,
            color: Colors.white,
            size: size * .5,
          ),
        ),
        SizedBox(width: compact ? 10 : 14),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'CarBell',
              style: TextStyle(
                color: CarBellColors.ink,
                fontSize: compact ? 22 : 38,
                fontWeight: FontWeight.w900,
                letterSpacing: compact ? -.7 : -1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
