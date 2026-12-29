import 'package:flutter/material.dart';

class Z {
  static const orange = Color(0xFFFF6B2C);
  static const pink = Color(0xFFFF3D7F);
  static const purple = Color(0xFF6C4DFF);
  static const navy = Color(0xFF15123B);
  static const ink = Color(0xFF1C1A33);
  static const muted = Color(0xFF8C8AA6);
  static const bg = Color(0xFFF6F4FF);
  static const mint = Color(0xFF1FD1A5);
  static const yellow = Color(0xFFFFC542);

  static const hot = LinearGradient(
    colors: [orange, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const night = LinearGradient(
    colors: [Color(0xFF2A1F7A), purple, Color(0xFF9A5BFF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Maps a controller value into a curved sub-interval.
double seg(double t, double a, double b, [Curve c = Curves.easeOutCubic]) {
  if (t <= a) return 0;
  if (t >= b) return 1;
  return c.transform((t - a) / (b - a));
}

Route<T> zRoute<T>(Widget page) => PageRouteBuilder<T>(
      transitionDuration: const Duration(milliseconds: 650),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: c,
          child: ScaleTransition(
            scale: Tween(begin: 1.06, end: 1.0).animate(c),
            child: child,
          ),
        );
      },
    );
