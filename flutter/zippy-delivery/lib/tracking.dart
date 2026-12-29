import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'painters.dart';
import 'theme.dart';

class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key});
  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> with TickerProviderStateMixin {
  late final AnimationController enter =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();
  late final AnimationController loop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat();
  late final AnimationController ride =
      AnimationController(vsync: this, duration: const Duration(seconds: 6))..forward();

  @override
  void dispose() {
    enter.dispose();
    loop.dispose();
    ride.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final mapH = size.height * .58;
    return Scaffold(
      backgroundColor: Z.bg,
      body: AnimatedBuilder(
        animation: Listenable.merge([enter, loop, ride]),
        builder: (context, _) {
          final e = enter.value;
          final p = .2 + .7 * Curves.easeInOutCubic.transform(ride.value);
          final s = Size(size.width, mapH);
          final pos = MapPainter.pointAt(s, p, 120);
          final sheet = seg(e, .25, .75, Curves.easeOutBack);
          return Stack(fit: StackFit.expand, children: [
            Positioned(top: 0, left: 0, right: 0, child: Hero(
              tag: 'map',
              child: SizedBox(
                height: mapH,
                width: size.width,
                child: Stack(children: [
                  CustomPaint(size: s, painter: MapPainter(progress: p, pulse: loop.value, inset: 120)),
                  Positioned(left: pos.dx - 26, top: pos.dy - 26, child: const Courier(size: 52)),
                  // floating eta bubble above courier
                  Positioned(
                    left: pos.dx - 46,
                    top: pos.dy - 68 + math.sin(loop.value * 2 * math.pi) * 3,
                    child: Opacity(
                      opacity: seg(e, .5, .8),
                      child: Container(
                        width: 92,
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: Z.navy,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .2), blurRadius: 10)],
                        ),
                        child: Text('${(12 - 9 * ride.value).ceil()} min away',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 12, decoration: TextDecoration.none)),
                      ),
                    ),
                  ),
                ]),
              ),
            )),
            // top bar
            Positioned(top: 0, left: 0, right: 0, child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Opacity(
                  opacity: seg(e, .2, .5),
                  child: Row(children: [
                    _circleBtn(Icons.arrow_back_ios_new_rounded),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: const Text('#ZP-4821', style: TextStyle(fontWeight: FontWeight.w800, color: Z.ink)),
                    ),
                    const Spacer(),
                    _circleBtn(Icons.more_horiz_rounded),
                  ]),
                ),
              ),
            )),
            // bottom sheet
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Transform.translate(
                offset: Offset(0, 420 * (1 - sheet)),
                child: Container(
                  height: size.height * .47,
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(34)),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: .08), blurRadius: 30, offset: const Offset(0, -10))],
                  ),
                  child: Column(children: [
                    Container(width: 44, height: 5, decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(3))),
                    const SizedBox(height: 18),
                    _courierRow(),
                    const SizedBox(height: 20),
                    for (var i = 0; i < _steps.length; i++) _step(i, e),
                    const SizedBox(height: 14),
                    Opacity(
                      opacity: seg(e, .7, 1),
                      child: Transform.translate(
                        offset: Offset(0, 20 * (1 - seg(e, .7, 1))),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(color: Z.bg, borderRadius: BorderRadius.circular(20)),
                          child: const Row(children: [
                            ParcelBox(size: 44),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text('Sneakers · 1.2 kg', style: TextStyle(fontWeight: FontWeight.w800, color: Z.ink, fontSize: 15)),
                                SizedBox(height: 2),
                                Text('Express · Paid with wallet', style: TextStyle(color: Z.muted, fontSize: 13)),
                              ]),
                            ),
                            Text('\$12.40', style: TextStyle(fontWeight: FontWeight.w900, color: Z.ink, fontSize: 18)),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ]);
        },
      ),
    );
  }

  static const _steps = [
    ('Order picked up', '9:41 AM'),
    ('On the way', '9:52 AM'),
    ('Arriving soon', '10:04 AM'),
  ];

  Widget _circleBtn(IconData i) => Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Icon(i, size: 18, color: Z.ink),
      );

  Widget _courierRow() => Row(children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(gradient: Z.night, shape: BoxShape.circle),
          child: const Center(child: Text('MJ', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18))),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Maya Johnson', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17, color: Z.ink)),
            const SizedBox(height: 3),
            Row(children: [
              for (var i = 0; i < 5; i++)
                Transform.scale(
                  scale: seg(enter.value, .5 + i * .06, .75 + i * .06, Curves.elasticOut),
                  child: const Icon(Icons.star_rounded, color: Z.yellow, size: 17),
                ),
              const SizedBox(width: 4),
              const Text('4.9', style: TextStyle(color: Z.muted, fontWeight: FontWeight.w700)),
            ]),
          ]),
        ),
        _action(Icons.chat_bubble_rounded, const Color(0xFFE9E4FF), Z.purple, false),
        const SizedBox(width: 10),
        _action(Icons.call_rounded, Z.orange, Colors.white, true),
      ]);

  Widget _action(IconData i, Color bg, Color fg, bool pulse) => SizedBox(
        width: 50,
        height: 50,
        child: Stack(clipBehavior: Clip.none, alignment: Alignment.center, children: [
          if (pulse)
            Transform.scale(
              scale: 1 + .45 * loop.value,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Z.orange.withValues(alpha: .3 * (1 - loop.value))),
              ),
            ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle, gradient: pulse ? Z.hot : null),
            child: Icon(i, color: fg, size: 22),
          ),
        ]),
      );

  Widget _step(int i, double e) {
    final appear = seg(e, .45 + i * .1, .75 + i * .1);
    final done = ride.value > [0.0, .35, .85][i];
    final last = i == _steps.length - 1;
    return Opacity(
      opacity: appear,
      child: Transform.translate(
        offset: Offset(30 * (1 - appear), 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Column(children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeOutBack,
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: done ? Z.hot : null,
                color: done ? null : const Color(0xFFF0EEF8),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: done
                    ? const Icon(Icons.check_rounded, key: ValueKey(1), color: Colors.white, size: 17)
                    : const SizedBox(key: ValueKey(0)),
              ),
            ),
            if (!last)
              Container(
                width: 3,
                height: 30,
                margin: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: done ? Z.orange : const Color(0xFFF0EEF8),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ]),
          const SizedBox(width: 14),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(_steps[i].$1,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: done ? Z.ink : Z.muted)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(_steps[i].$2, style: const TextStyle(color: Z.muted, fontSize: 13)),
          ),
        ]),
      ),
    );
  }
}
