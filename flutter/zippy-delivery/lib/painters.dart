import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'theme.dart';

/// City map with roads, blocks and an animated delivery route.
class MapPainter extends CustomPainter {
  MapPainter({
    required this.progress,
    this.dark = false,
    this.roadsReveal = 1,
    this.pulse = 0,
    this.inset = 0,
  });

  final double inset; // top space reserved (route stays below it)

  final double progress; // 0..1 route drawn
  final double roadsReveal; // 0..1 road lines drawn
  final bool dark;
  final double pulse; // 0..1 looping

  // Street grid (fractions of width / usable height).
  static const vx = [.12, .38, .64, .88];
  static const hy = [.14, .36, .58, .80];
  // Route corners as (vertical street index, horizontal street index).
  static const corners = [(0, 3), (1, 3), (1, 2), (2, 2), (2, 1), (3, 1), (3, 0)];

  static double roadW(Size s) => (s.shortestSide * .045).clamp(7.0, 18.0);

  static Offset _pt(Size s, double inset, int i, int j) =>
      Offset(s.width * vx[i], inset + (s.height - inset) * hy[j]);

  static Path route(Size s, [double inset = 0]) {
    final pts = [for (final c in corners) _pt(s, inset, c.$1, c.$2)];
    final r = roadW(s) * 1.6;
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var k = 1; k < pts.length - 1; k++) {
      final a = pts[k - 1], c = pts[k], b = pts[k + 1];
      final inDir = (c - a) / (c - a).distance;
      final outDir = (b - c) / (b - c).distance;
      final p1 = c - inDir * r, p2 = c + outDir * r;
      path.lineTo(p1.dx, p1.dy);
      path.quadraticBezierTo(c.dx, c.dy, p2.dx, p2.dy);
    }
    path.lineTo(pts.last.dx, pts.last.dy);
    return path;
  }

  static Offset pointAt(Size s, double t, [double inset = 0]) {
    final m = route(s, inset).computeMetrics().first;
    return m.getTangentForOffset(m.length * t.clamp(0, 1))!.position;
  }

  static double angleAt(Size s, double t) {
    final m = route(s).computeMetrics().first;
    return m.getTangentForOffset(m.length * t.clamp(0.001, 1))!.angle;
  }

  @override
  void paint(Canvas canvas, Size s) {
    final bg = dark ? const Color(0xFF2E2A6B) : Colors.white; // streets color
    canvas.drawRect(Offset.zero & s, Paint()..color = bg);
    final w = roadW(s);
    double y(double f) => inset + (s.height - inset) * f;

    // blocks between streets (streets are the gaps)
    final xs = [-.2, ...vx, 1.2];
    final ys = [-1.0, ...hy, 1.4];
    final block = Paint()..color = dark ? const Color(0xFF1A1745) : const Color(0xFFEFEDFB);
    final park = Paint()..color = dark ? const Color(0xFF16544F) : const Color(0xFFCFF3E8);
    final bldg = Paint()..color = dark ? const Color(0xFF221E55) : const Color(0xFFE2DEF6);
    final reveal = roadsReveal.clamp(0.0, 1.0);
    for (var i = 0; i < xs.length - 1; i++) {
      for (var j = 0; j < ys.length - 1; j++) {
        final rect = Rect.fromLTRB(
          s.width * xs[i] + w / 2,
          (j == 0 ? -s.height : y(ys[j])) + w / 2,
          s.width * xs[i + 1] - w / 2,
          (j == ys.length - 2 ? s.height * 2 : y(ys[j + 1])) - w / 2,
        );
        final isPark = i == 3 && j == 3;
        final cell = RRect.fromRectAndRadius(rect, Radius.circular(w * .6));
        final k = (i * 5 + j * 3) % 7;
        final appear = seg(reveal, (k / 7) * .5, (k / 7) * .5 + .5);
        if (appear <= 0) continue;
        canvas.save();
        canvas.translate(rect.center.dx, rect.center.dy);
        canvas.scale(.85 + .15 * appear);
        canvas.translate(-rect.center.dx, -rect.center.dy);
        canvas.drawRRect(cell, isPark ? park : block);
        if (!isPark && rect.width > 40 && rect.height > 30) {
          // a couple of buildings inside each block
          final inner = rect.deflate(w * .5);
          final half = Rect.fromLTWH(inner.left, inner.top, inner.width * .55, inner.height * .5);
          canvas.drawRRect(RRect.fromRectAndRadius(half, Radius.circular(w * .4)), bldg);
          final other = Rect.fromLTWH(inner.left + inner.width * .62, inner.top + inner.height * .45,
              inner.width * .38, inner.height * .55);
          canvas.drawRRect(RRect.fromRectAndRadius(other, Radius.circular(w * .4)), bldg);
        }
        canvas.restore();
      }
    }

    // route along streets
    final metric = route(s, inset).computeMetrics().first;
    final cap = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(metric.extractPath(0, metric.length),
        Paint.from(cap)..color = Z.orange.withValues(alpha: .22)..strokeWidth = w * .45);
    if (progress > 0) {
      final drawn = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(drawn,
          Paint.from(cap)
            ..strokeWidth = w * 1.1
            ..color = Z.pink.withValues(alpha: .25)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
      canvas.drawPath(drawn,
          Paint.from(cap)..strokeWidth = w * .5..shader = Z.hot.createShader(Offset.zero & s));
    }

    // destination pin with pulse
    final dest = metric.getTangentForOffset(metric.length)!.position;
    for (var k = 0; k < 2; k++) {
      final p = (pulse + k * .5) % 1;
      canvas.drawCircle(dest, w * .7 + w * 1.8 * p, Paint()..color = Z.purple.withValues(alpha: .35 * (1 - p)));
    }
    canvas.drawCircle(dest, w * .75, Paint()..color = Colors.white);
    canvas.drawCircle(dest, w * .48, Paint()..color = Z.purple);

    final start = metric.getTangentForOffset(0)!.position;
    canvas.drawCircle(start, w * .55, Paint()..color = Colors.white);
    canvas.drawCircle(start, w * .35, Paint()..color = Z.orange);
  }

  @override
  bool shouldRepaint(MapPainter o) =>
      o.progress != progress || o.roadsReveal != roadsReveal || o.pulse != pulse;
}

/// Little courier bubble that rides along the route.
class Courier extends StatelessWidget {
  const Courier({super.key, this.size = 46});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: Z.hot,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(color: Z.pink.withValues(alpha: .5), blurRadius: 18, offset: const Offset(0, 6)),
          ],
        ),
        child: Icon(Icons.delivery_dining_rounded, color: Colors.white, size: size * .55),
      );
}

/// Cardboard box drawn with widgets.
class ParcelBox extends StatelessWidget {
  const ParcelBox({super.key, this.size = 56, this.color = const Color(0xFFE9A866)});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size * .82,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(size * .14),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: .18), blurRadius: 14, offset: const Offset(0, 8)),
          ],
        ),
        child: Stack(children: [
          Center(
            child: Container(
              width: size * .2,
              color: const Color(0xFFF7D9AE),
            ),
          ),
          Positioned(
            right: size * .1,
            bottom: size * .1,
            child: Container(
              width: size * .24,
              height: size * .12,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .85),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ]),
      );
}

class BlurBlob extends StatelessWidget {
  const BlurBlob({super.key, required this.color, required this.size});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      );
}
