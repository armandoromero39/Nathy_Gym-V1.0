import 'package:flutter/material.dart';

class GradientBackground extends StatelessWidget {
  final Widget child;

  const GradientBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF8D4EF), // rosa claro (el que ya usabas)
            Color(0xFFE3B7E8), // violeta suave
            Color(0xFFD1A3E0), // violeta más profundo
          ],
        ),
      ),
      child: child,
    );
  }
}
