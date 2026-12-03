import 'dart:math';

import 'package:flutter/material.dart';

/// Fondo de cielo estrellado (noche) o despejado (día). Puramente decorativo.
class SkyBackground extends StatelessWidget {
  final Widget child;
  final double radius;
  const SkyBackground({super.key, required this.child, this.radius = 0});

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: oscuro
                ? const [Color(0xFF050817), Color(0xFF1A2257), Color(0xFF3B2F6B)]
                : const [Color(0xFF2F6FC4), Color(0xFF6EA8E8), Color(0xFFBFDDF7)],
          ),
        ),
        child: CustomPaint(
          painter: _StarsPainter(oscuro),
          child: child,
        ),
      ),
    );
  }
}

class _StarsPainter extends CustomPainter {
  final bool noche;
  _StarsPainter(this.noche);

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(7);
    final paint = Paint();
    if (noche) {
      for (var i = 0; i < 70; i++) {
        final r = rnd.nextDouble() * 1.4 + 0.3;
        paint.color = Colors.white.withValues(alpha: 0.35 + rnd.nextDouble() * 0.6);
        canvas.drawCircle(
            Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height), r, paint);
      }
    } else {
      paint.color = Colors.white.withValues(alpha: 0.25);
      for (var i = 0; i < 4; i++) {
        final c = Offset(rnd.nextDouble() * size.width, rnd.nextDouble() * size.height * 0.7);
        canvas.drawOval(Rect.fromCenter(center: c, width: 90, height: 24), paint);
        canvas.drawOval(
            Rect.fromCenter(center: c.translate(18, -8), width: 50, height: 22), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StarsPainter old) => old.noche != noche;
}
