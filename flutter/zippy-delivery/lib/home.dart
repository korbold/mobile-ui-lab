import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'painters.dart';
import 'theme.dart';
import 'tracking.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late final AnimationController enter =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..forward();
  late final AnimationController loop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();
  late final AnimationController ride =
      AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();
  late final AnimationController tap =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  final cardKey = GlobalKey();
  Offset? tapAt;
  int tab = 0;
  bool pressCard = false;

  @override
  void initState() {
    super.initState();
    _autopilot();
  }

  Future<void> _wait(int ms) => Future.delayed(Duration(milliseconds: ms));

  Future<void> _autopilot() async {
    await _wait(3400);
    if (!mounted) return;
    final box = cardKey.currentContext!.findRenderObject() as RenderBox;
    setState(() {
      tapAt = box.localToGlobal(box.size.center(Offset.zero));
      pressCard = true;
    });
    tap.forward(from: 0);
    await _wait(160);
    setState(() => pressCard = false);
    await _wait(120);
    if (mounted) await Navigator.of(context).push(zRoute(const TrackingScreen()));
  }

  @override
  void dispose() {
    enter.dispose();
    loop.dispose();
    ride.dispose();
    tap.dispose();
    super.dispose();
  }

  Widget _in(int i, Widget child, {double dy = 30}) => AnimatedBuilder(
        animation: enter,
        builder: (_, __) {
          final p = seg(enter.value, i * .07, .45 + i * .07);
          return Opacity(opacity: p, child: Transform.translate(offset: Offset(0, dy * (1 - p)), child: child));
        },
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Z.bg,
      body: Stack(children: [
        SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(22, 10, 22, 120),
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _in(0, _header()),
              const SizedBox(height: 18),
              _in(1, _search()),
              const SizedBox(height: 18),
              _in(2, _BalanceCard(enter: enter, loop: loop)),
              const SizedBox(height: 20),
              _actions(),
              const SizedBox(height: 22),
              _in(6, const Row(children: [
                Text('Active delivery', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Z.ink)),
                Spacer(),
                Text('See all', style: TextStyle(color: Z.orange, fontWeight: FontWeight.w700)),
              ])),
              const SizedBox(height: 12),
              _in(7, AnimatedScale(
                scale: pressCard ? .96 : 1,
                duration: const Duration(milliseconds: 140),
                child: Hero(tag: 'map', child: _ActiveCard(key: cardKey, ride: ride, loop: loop)),
              )),
            ],
          ),
        ),
        Positioned(left: 22, right: 22, bottom: 30, child: _in(8, _NavBar(tab: tab, onTap: (i) => setState(() => tab = i)), dy: 60)),
        if (tapAt != null)
          AnimatedBuilder(
            animation: tap,
            builder: (_, __) {
              final v = tap.value;
              if (v == 0 || v == 1) return const SizedBox.shrink();
              final r = 22 + 18 * v;
              return Positioned(
                left: tapAt!.dx - r,
                top: tapAt!.dy - r,
                child: Container(
                  width: r * 2,
                  height: r * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: .14 * (1 - v)),
                    border: Border.all(color: Colors.white.withValues(alpha: .8 * (1 - v)), width: 2),
                  ),
                ),
              );
            },
          ),
      ]),
    );
  }

  Widget _header() => Row(children: [
        Container(
          width: 50,
          height: 50,
          decoration: const BoxDecoration(gradient: Z.hot, shape: BoxShape.circle),
          child: const Center(child: Text('A', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900))),
        ),
        const SizedBox(width: 12),
        const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Good morning', style: TextStyle(color: Z.muted, fontSize: 13)),
          Text('Alex Rivera 👋', style: TextStyle(color: Z.ink, fontSize: 19, fontWeight: FontWeight.w800)),
        ]),
        const Spacer(),
        AnimatedBuilder(
          animation: loop,
          builder: (_, __) => Transform.rotate(
            angle: math.sin(loop.value * 2 * math.pi * 3) * .25 * (loop.value < .3 ? 1 : 0),
            child: Stack(clipBehavior: Clip.none, children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
                child: const Icon(Icons.notifications_rounded, color: Z.ink),
              ),
              Positioned(
                right: 10,
                top: 10,
                child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: Z.pink, shape: BoxShape.circle)),
              ),
            ]),
          ),
        ),
      ]);

  Widget _search() => Container(
        height: 54,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
        child: Row(children: [
          const Icon(Icons.search_rounded, color: Z.muted),
          const SizedBox(width: 10),
          const Expanded(child: Text('Track a parcel number', style: TextStyle(color: Z.muted, fontSize: 15))),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(gradient: Z.hot, borderRadius: BorderRadius.circular(12)),
            child: const Icon(Icons.qr_code_scanner_rounded, color: Colors.white, size: 18),
          ),
        ]),
      );

  Widget _actions() {
    const items = [
      (Icons.send_rounded, 'Send', Color(0xFFFFE6DA), Z.orange),
      (Icons.local_shipping_rounded, 'Track', Color(0xFFE9E4FF), Z.purple),
      (Icons.account_balance_wallet_rounded, 'Pay', Color(0xFFD9F7EE), Color(0xFF12B886)),
      (Icons.card_giftcard_rounded, 'Rewards', Color(0xFFFFF1D6), Color(0xFFF59F00)),
    ];
    return AnimatedBuilder(
      animation: enter,
      builder: (_, __) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (var i = 0; i < items.length; i++)
            Transform.scale(
              scale: seg(enter.value, .3 + i * .07, .65 + i * .07, Curves.elasticOut),
              child: Column(children: [
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(color: items[i].$3, borderRadius: BorderRadius.circular(22)),
                  child: Icon(items[i].$1, color: items[i].$4, size: 28),
                ),
                const SizedBox(height: 8),
                Text(items[i].$2, style: const TextStyle(fontWeight: FontWeight.w700, color: Z.ink, fontSize: 13)),
              ]),
            ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.enter, required this.loop});
  final AnimationController enter, loop;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([enter, loop]),
      builder: (_, __) {
        final n = 2480.50 * seg(enter.value, .2, .8, Curves.easeOutExpo);
        final whole = n.floor().toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]},');
        final cents = ((n - n.floor()) * 100).round().toString().padLeft(2, '0');
        final shine = (loop.value * 1.6) - .3;
        return Container(
          height: 190,
          decoration: BoxDecoration(
            gradient: Z.night,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [BoxShadow(color: Z.purple.withValues(alpha: .45), blurRadius: 30, offset: const Offset(0, 16))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(children: [
              Positioned(right: -40, top: -40, child: Container(width: 170, height: 170, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .08)))),
              Positioned(right: 40, bottom: -70, child: Container(width: 150, height: 150, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: .06)))),
              // moving shine
              Positioned.fill(
                child: Transform.translate(
                  offset: Offset(shine * 420, 0),
                  child: Transform.rotate(
                    angle: .35,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 150),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [
                          Colors.white.withValues(alpha: 0),
                          Colors.white.withValues(alpha: .18),
                          Colors.white.withValues(alpha: 0),
                        ]),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Text('Zippy wallet', style: TextStyle(color: Colors.white.withValues(alpha: .8), fontWeight: FontWeight.w600)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: Z.mint.withValues(alpha: .25), borderRadius: BorderRadius.circular(20)),
                      child: const Row(children: [
                        Icon(Icons.trending_up_rounded, color: Z.mint, size: 15),
                        SizedBox(width: 4),
                        Text('+12.4%', style: TextStyle(color: Z.mint, fontWeight: FontWeight.w800, fontSize: 12)),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('\$$whole',
                        style: const TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w900, letterSpacing: -1.5)),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 7, left: 2),
                      child: Text('.$cents', style: TextStyle(color: Colors.white.withValues(alpha: .7), fontSize: 20, fontWeight: FontWeight.w800)),
                    ),
                  ]),
                  const Spacer(),
                  Row(children: [
                    Text('••••  4821', style: TextStyle(color: Colors.white.withValues(alpha: .85), letterSpacing: 2, fontWeight: FontWeight.w600)),
                    const Spacer(),
                    _pill(Icons.add_rounded, 'Top up'),
                  ]),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }

  Widget _pill(IconData i, String t) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
        child: Row(children: [
          Icon(i, size: 17, color: Z.purple),
          const SizedBox(width: 4),
          Text(t, style: const TextStyle(color: Z.purple, fontWeight: FontWeight.w800)),
        ]),
      );
}

class _ActiveCard extends StatelessWidget {
  const _ActiveCard({super.key, required this.ride, required this.loop});
  final AnimationController ride, loop;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(26)),
        child: Column(children: [
          SizedBox(
            height: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: LayoutBuilder(builder: (context, cons) {
                final s = Size(cons.maxWidth, 120);
                return AnimatedBuilder(
                  animation: Listenable.merge([ride, loop]),
                  builder: (_, __) {
                    final p = Curves.easeInOutSine.transform(ride.value);
                    final pos = MapPainter.pointAt(s, p);
                    return Stack(children: [
                      CustomPaint(size: s, painter: MapPainter(progress: p, pulse: loop.value)),
                      Positioned(left: pos.dx - 17, top: pos.dy - 17, child: const Courier(size: 34)),
                    ]);
                  },
                );
              }),
            ),
          ),
          const SizedBox(height: 12),
          Row(children: [
            const ParcelBox(size: 40),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Sneakers · #ZP-4821', style: TextStyle(fontWeight: FontWeight.w800, color: Z.ink, fontSize: 15)),
                SizedBox(height: 2),
                Text('On the way to Brooklyn', style: TextStyle(color: Z.muted, fontSize: 13)),
              ]),
            ),
            AnimatedBuilder(
              animation: loop,
              builder: (_, __) => Transform.scale(
                scale: 1 + .06 * math.sin(loop.value * 2 * math.pi),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(gradient: Z.hot, borderRadius: BorderRadius.circular(14)),
                  child: const Text('12 min', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                ),
              ),
            ),
          ]),
          const SizedBox(height: 12),
          AnimatedBuilder(
            animation: ride,
            builder: (_, __) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Stack(children: [
                Container(height: 8, color: const Color(0xFFF0EEF8)),
                FractionallySizedBox(
                  widthFactor: .2 + .75 * Curves.easeInOutSine.transform(ride.value),
                  child: Container(height: 8, decoration: const BoxDecoration(gradient: Z.hot)),
                ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar({required this.tab, required this.onTap});
  final int tab;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    const icons = [Icons.home_rounded, Icons.map_rounded, Icons.receipt_long_rounded, Icons.person_rounded];
    return Container(
      height: 74,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Z.navy,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Z.navy.withValues(alpha: .35), blurRadius: 24, offset: const Offset(0, 12))],
      ),
      child: LayoutBuilder(builder: (_, cons) {
        final w = cons.maxWidth / icons.length;
        return Stack(children: [
          AnimatedPositioned(
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutBack,
            left: tab * w + (w - 56) / 2,
            top: 9,
            child: Container(width: 56, height: 56, decoration: BoxDecoration(gradient: Z.hot, borderRadius: BorderRadius.circular(20))),
          ),
          Row(children: [
            for (var i = 0; i < icons.length; i++)
              Expanded(
                child: GestureDetector(
                  onTap: () => onTap(i),
                  child: SizedBox(
                    height: 74,
                    child: Icon(icons[i], color: i == tab ? Colors.white : Colors.white.withValues(alpha: .45), size: 26),
                  ),
                ),
              ),
          ]),
        ]);
      }),
    );
  }
}
