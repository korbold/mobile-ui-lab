import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'login.dart';
import 'painters.dart';
import 'theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 4200));
  late final AnimationController loop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();

  @override
  void initState() {
    super.initState();
    c.forward().whenComplete(() {
      if (mounted) Navigator.of(context).pushReplacement(zRoute(const LoginScreen()));
    });
  }

  @override
  void dispose() {
    c.dispose();
    loop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1745),
      body: AnimatedBuilder(
        animation: Listenable.merge([c, loop]),
        builder: (context, _) {
          final t = c.value;
          final size = MediaQuery.sizeOf(context);
          final roads = seg(t, 0, .3);
          final ride = seg(t, .12, .55, Curves.easeInOutCubic);
          final reveal = seg(t, .55, .72, Curves.easeInCubic);
          final mapSize = Size(size.width, size.height);
          final courierPos = MapPainter.pointAt(mapSize, ride);
          final angle = MapPainter.angleAt(mapSize, ride);
          final maxR = math.sqrt(size.width * size.width + size.height * size.height);

          return Stack(children: [
            // map layer zooms slightly while riding
            Transform.scale(
              scale: 1.15 - .15 * seg(t, 0, .55),
              child: CustomPaint(
                size: mapSize,
                painter: MapPainter(progress: ride, roadsReveal: roads, dark: true, pulse: loop.value),
              ),
            ),
            if (t < .7)
              Positioned(
                left: courierPos.dx - 23,
                top: courierPos.dy - 23,
                child: Transform.rotate(
                  angle: ride > 0 ? (angle.abs() > math.pi / 2 ? 0 : 0) : 0,
                  child: Transform.scale(
                    scale: seg(t, .08, .18, Curves.elasticOut),
                    child: const Courier(),
                  ),
                ),
              ),
            // orange circle reveal from destination
            if (reveal > 0)
              Positioned.fill(
                child: ClipPath(
                  clipper: _CircleClip(MapPainter.pointAt(mapSize, 1), maxR * reveal),
                  child: Container(decoration: const BoxDecoration(gradient: Z.hot)),
                ),
              ),
            if (t > .66) _Logo(t: t),
          ]);
        },
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.t});
  final double t;
  @override
  Widget build(BuildContext context) {
    const word = 'zippy';
    final tag = seg(t, .86, 1);
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Transform.scale(
          scale: seg(t, .66, .8, Curves.elasticOut),
          child: Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 30, offset: const Offset(0, 14))],
            ),
            child: ShaderMask(
              shaderCallback: (r) => Z.hot.createShader(r),
              child: const Icon(Icons.delivery_dining_rounded, size: 58, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Row(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < word.length; i++)
            Builder(builder: (_) {
              final p = seg(t, .72 + i * .03, .84 + i * .03, Curves.elasticOut);
              return Opacity(
                opacity: p.clamp(0, 1),
                child: Transform.translate(
                  offset: Offset(0, -40 * (1 - p)),
                  child: Text(word[i],
                      style: const TextStyle(
                          fontSize: 54, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -1.5)),
                ),
              );
            }),
        ]),
        Opacity(
          opacity: tag,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - tag)),
            child: Text('Deliveries at the speed of now',
                style: TextStyle(fontSize: 15, color: Colors.white.withValues(alpha: .9), fontWeight: FontWeight.w500)),
          ),
        ),
      ]),
    );
  }
}

class _CircleClip extends CustomClipper<Path> {
  _CircleClip(this.center, this.r);
  final Offset center;
  final double r;
  @override
  Path getClip(Size size) => Path()..addOval(Rect.fromCircle(center: center, radius: r));
  @override
  bool shouldReclip(_CircleClip o) => o.r != r;
}
