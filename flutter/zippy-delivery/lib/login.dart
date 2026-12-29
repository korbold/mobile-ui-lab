import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import 'home.dart';
import 'painters.dart';
import 'theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum BtnState { idle, loading, done }

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  late final AnimationController enter =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..forward();
  late final AnimationController float =
      AnimationController(vsync: this, duration: const Duration(seconds: 4))..repeat();
  late final AnimationController tap =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 500));

  final email = TextEditingController();
  final pass = TextEditingController();
  final emailFocus = FocusNode();
  final passFocus = FocusNode();
  final emailKey = GlobalKey();
  final passKey = GlobalKey();
  final btnKey = GlobalKey();

  Offset? tapAt;
  BtnState btn = BtnState.idle;
  bool pressed = false;
  bool overlay = false;
  bool showPass = false;

  @override
  void initState() {
    super.initState();
    emailFocus.addListener(() => setState(() {}));
    passFocus.addListener(() => setState(() {}));
    _autopilot();
  }

  Future<void> _wait(int ms) => Future.delayed(Duration(milliseconds: ms));

  Future<void> _tapOn(GlobalKey k) async {
    final box = k.currentContext!.findRenderObject() as RenderBox;
    final p = box.localToGlobal(box.size.center(Offset.zero));
    setState(() => tapAt = p);
    tap.forward(from: 0);
    await _wait(180);
  }

  Future<void> _type(TextEditingController c, String s) async {
    for (final ch in s.split('')) {
      c.text += ch;
      c.selection = TextSelection.collapsed(offset: c.text.length);
      await _wait(55 + math.Random().nextInt(45));
    }
  }

  Future<void> _autopilot() async {
    await _wait(1900);
    if (!mounted) return;
    await _tapOn(emailKey);
    emailFocus.requestFocus();
    await _wait(250);
    await _type(email, 'alex@zippy.app');
    await _wait(350);
    await _tapOn(passKey);
    passFocus.requestFocus();
    await _wait(250);
    await _type(pass, 'zippy2026');
    await _wait(300);
    setState(() => showPass = true);
    await _wait(700);
    setState(() => showPass = false);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    await _wait(300);
    await _tapOn(btnKey);
    setState(() => pressed = true);
    await _wait(140);
    setState(() {
      pressed = false;
      btn = BtnState.loading;
    });
    await _wait(500);
    setState(() => overlay = true);
    await _wait(2600);
    setState(() {
      overlay = false;
      btn = BtnState.done;
    });
    await _wait(700);
    if (mounted) Navigator.of(context).pushReplacement(zRoute(const HomeScreen()));
  }

  @override
  void dispose() {
    enter.dispose();
    float.dispose();
    tap.dispose();
    email.dispose();
    pass.dispose();
    emailFocus.dispose();
    passFocus.dispose();
    super.dispose();
  }

  Widget _stagger(int i, Widget child) => AnimatedBuilder(
        animation: enter,
        builder: (_, __) {
          final p = seg(enter.value, .25 + i * .08, .65 + i * .08);
          return Opacity(
            opacity: p,
            child: Transform.translate(offset: Offset(0, 28 * (1 - p)), child: child),
          );
        },
      );

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      body: Stack(children: [
        Column(children: [
          _Hero(enter: enter, float: float, width: w),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 6, 26, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _stagger(0, const Text('Welcome back 👋',
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, color: Z.ink, letterSpacing: -.8))),
                const SizedBox(height: 6),
                _stagger(1, const Text('Track, send and receive in seconds.',
                    style: TextStyle(fontSize: 15, color: Z.muted))),
                const SizedBox(height: 24),
                _stagger(2, _Field(
                  key: emailKey,
                  controller: email,
                  focus: emailFocus,
                  icon: Icons.alternate_email_rounded,
                  hint: 'Email address',
                )),
                const SizedBox(height: 14),
                _stagger(3, _Field(
                  key: passKey,
                  controller: pass,
                  focus: passFocus,
                  icon: Icons.lock_rounded,
                  hint: 'Password',
                  obscure: !showPass,
                  trailing: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    transitionBuilder: (c, a) => RotationTransition(turns: a, child: FadeTransition(opacity: a, child: c)),
                    child: Icon(showPass ? Icons.visibility_rounded : Icons.visibility_off_rounded,
                        key: ValueKey(showPass), color: Z.muted, size: 20),
                  ),
                )),
                const SizedBox(height: 12),
                _stagger(4, Row(children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(gradient: Z.hot, borderRadius: BorderRadius.circular(6)),
                    child: const Icon(Icons.check_rounded, color: Colors.white, size: 15),
                  ),
                  const SizedBox(width: 8),
                  const Text('Remember me', style: TextStyle(color: Z.ink, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  const Text('Forgot password?', style: TextStyle(color: Z.orange, fontWeight: FontWeight.w700)),
                ])),
                const SizedBox(height: 26),
                _stagger(5, Center(child: _MorphButton(key: btnKey, state: btn, pressed: pressed))),
                const SizedBox(height: 22),
                _stagger(6, Row(children: [
                  Expanded(child: Divider(color: Colors.grey.shade200)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Text('or continue with', style: TextStyle(color: Z.muted, fontSize: 13)),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade200)),
                ])),
                const SizedBox(height: 16),
                _stagger(7, const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  _Social(label: 'G', color: Color(0xFF4285F4)),
                  SizedBox(width: 16),
                  _Social(icon: Icons.apple_rounded, color: Colors.black),
                  SizedBox(width: 16),
                  _Social(icon: Icons.facebook_rounded, color: Color(0xFF1877F2)),
                ])),
              ]),
            ),
          ),
        ]),
        // loading overlay
        IgnorePointer(
          child: AnimatedOpacity(
            opacity: overlay ? 1 : 0,
            duration: const Duration(milliseconds: 400),
            child: overlay || btn == BtnState.loading ? const _SigningIn() : const SizedBox.shrink(),
          ),
        ),
        // touch indicator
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
                child: IgnorePointer(
                  child: Container(
                    width: r * 2,
                    height: r * 2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: .14 * (1 - v)),
                      border: Border.all(color: Colors.white.withValues(alpha: .8 * (1 - v)), width: 2),
                    ),
                  ),
                ),
              );
            },
          ),
      ]),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.enter, required this.float, required this.width});
  final AnimationController enter, float;
  final double width;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([enter, float]),
      builder: (_, __) {
        final e = seg(enter.value, 0, .55);
        final f = float.value * 2 * math.pi;
        Widget bob(double phase, Widget child, double amp) =>
            Transform.translate(offset: Offset(0, math.sin(f + phase) * amp), child: child);
        return ClipPath(
          clipper: _Wave(),
          child: Container(
            height: 330,
            width: width,
            decoration: const BoxDecoration(gradient: Z.hot),
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: -60, top: -40, child: BlurBlob(color: Z.yellow.withValues(alpha: .7), size: 200)),
              Positioned(right: -50, bottom: 10, child: BlurBlob(color: Z.purple.withValues(alpha: .55), size: 220)),
              // dotted route across hero
              Positioned.fill(child: CustomPaint(painter: _DashRoute(float.value, e))),
              Positioned(
                left: 34,
                top: 70,
                child: Opacity(
                  opacity: e,
                  child: Row(children: [
                    Container(
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                      child: ShaderMask(
                        shaderCallback: (r) => Z.hot.createShader(r),
                        child: const Icon(Icons.delivery_dining_rounded, color: Colors.white, size: 22),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('zippy',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: -.5)),
                  ]),
                ),
              ),
              Positioned(
                right: 40,
                top: 110 + 60 * (1 - e),
                child: Opacity(opacity: e, child: bob(0, Transform.rotate(angle: .2, child: const ParcelBox(size: 84)), 8)),
              ),
              Positioned(
                right: 140,
                top: 190 + 60 * (1 - e),
                child: Opacity(
                    opacity: e,
                    child: bob(1.8, Transform.rotate(angle: -.25, child: const ParcelBox(size: 54, color: Color(0xFFD98F4E))), 6)),
              ),
              Positioned(
                left: 50,
                top: 170 + 40 * (1 - e),
                child: Opacity(
                  opacity: e,
                  child: bob(3.2, Transform.scale(scale: seg(enter.value, .2, .6, Curves.elasticOut), child: const Courier(size: 58)), 10),
                ),
              ),
              // floating eta chip
              Positioned(
                left: 120,
                top: 120,
                child: Opacity(
                  opacity: seg(enter.value, .35, .7),
                  child: bob(.9, Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: .22),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: .4)),
                    ),
                    child: const Row(children: [
                      Icon(Icons.bolt_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text('12 min', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                    ]),
                  ), 5),
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

class _DashRoute extends CustomPainter {
  _DashRoute(this.t, this.reveal);
  final double t, reveal;
  @override
  void paint(Canvas canvas, Size s) {
    final path = Path()
      ..moveTo(70, 200)
      ..cubicTo(140, 280, 220, 120, s.width - 80, 160);
    final m = path.computeMetrics().first;
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .7 * reveal)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    const dash = 10.0, gap = 9.0;
    var d = -(t * (dash + gap) * 6) % (dash + gap);
    while (d < m.length * reveal) {
      final a = math.max(0.0, d), b = math.min(m.length * reveal, d + dash);
      if (b > a) canvas.drawPath(m.extractPath(a, b), paint..style = PaintingStyle.stroke);
      d += dash + gap;
    }
  }

  @override
  bool shouldRepaint(_DashRoute o) => true;
}

class _Wave extends CustomClipper<Path> {
  @override
  Path getClip(Size s) => Path()
    ..lineTo(0, s.height - 50)
    ..quadraticBezierTo(s.width * .25, s.height, s.width * .55, s.height - 30)
    ..quadraticBezierTo(s.width * .85, s.height - 55, s.width, s.height - 20)
    ..lineTo(s.width, 0)
    ..close();
  @override
  bool shouldReclip(_) => false;
}

class _Field extends StatelessWidget {
  const _Field({
    super.key,
    required this.controller,
    required this.focus,
    required this.icon,
    required this.hint,
    this.obscure = false,
    this.trailing,
  });
  final TextEditingController controller;
  final FocusNode focus;
  final IconData icon;
  final String hint;
  final bool obscure;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final on = focus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      height: 58,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: on ? Colors.white : const Color(0xFFF5F4FA),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: on ? Z.orange : Colors.transparent, width: 1.6),
        boxShadow: on
            ? [BoxShadow(color: Z.orange.withValues(alpha: .25), blurRadius: 18, offset: const Offset(0, 8))]
            : [],
      ),
      child: Row(children: [
        AnimatedScale(
          scale: on ? 1.15 : 1,
          duration: const Duration(milliseconds: 280),
          child: Icon(icon, color: on ? Z.orange : Z.muted, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focus,
            obscureText: obscure,
            readOnly: true,
            showCursor: true,
            enableInteractiveSelection: false,
            cursorColor: Z.orange,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Z.ink),
            decoration: InputDecoration(border: InputBorder.none, hintText: hint, hintStyle: const TextStyle(color: Z.muted)),
          ),
        ),
        if (trailing != null) trailing!,
      ]),
    );
  }
}

class _MorphButton extends StatelessWidget {
  const _MorphButton({super.key, required this.state, required this.pressed});
  final BtnState state;
  final bool pressed;
  @override
  Widget build(BuildContext context) {
    final compact = state != BtnState.idle;
    return AnimatedScale(
      scale: pressed ? .94 : 1,
      duration: const Duration(milliseconds: 120),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
        width: compact ? 58 : 340,
        height: 58,
        decoration: BoxDecoration(
          gradient: state == BtnState.done
              ? const LinearGradient(colors: [Z.mint, Color(0xFF12B886)])
              : Z.hot,
          borderRadius: BorderRadius.circular(29),
          boxShadow: [BoxShadow(color: Z.pink.withValues(alpha: .4), blurRadius: 22, offset: const Offset(0, 10))],
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: switch (state) {
              BtnState.idle => const Text('Log in',
                  key: ValueKey('t'), style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
              BtnState.loading => const SizedBox(
                  key: ValueKey('l'),
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 3, color: Colors.white),
                ),
              BtnState.done => const Icon(Icons.check_rounded, key: ValueKey('d'), color: Colors.white, size: 30),
            },
          ),
        ),
      ),
    );
  }
}

class _Social extends StatelessWidget {
  const _Social({this.icon, this.label, required this.color});
  final IconData? icon;
  final String? label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: 64,
        height: 54,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Center(
          child: icon != null
              ? Icon(icon, color: color, size: 26)
              : Text(label!, style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.w900)),
        ),
      );
}

/// Blurred overlay with a driving truck.
class _SigningIn extends StatefulWidget {
  const _SigningIn();
  @override
  State<_SigningIn> createState() => _SigningInState();
}

class _SigningInState extends State<_SigningIn> with SingleTickerProviderStateMixin {
  late final AnimationController c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
      child: Container(
        color: Colors.white.withValues(alpha: .35),
        alignment: Alignment.center,
        child: AnimatedBuilder(
          animation: c,
          builder: (_, __) {
            final v = c.value;
            final bounce = math.sin(v * 2 * math.pi * 2).abs() * 3;
            final dots = '.' * (1 + (v * 3).floor() % 3);
            return Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: 220,
                height: 120,
                child: Stack(alignment: Alignment.bottomCenter, children: [
                  // road dashes
                  Positioned(
                    bottom: 8,
                    left: 0,
                    right: 0,
                    child: ClipRect(
                      child: SizedBox(
                        height: 4,
                        child: Stack(children: [
                          for (var i = -1; i < 8; i++)
                            Positioned(
                              left: i * 34 - v * 34,
                              child: Container(
                                width: 18,
                                height: 4,
                                decoration: BoxDecoration(color: Z.muted.withValues(alpha: .5), borderRadius: BorderRadius.circular(2)),
                              ),
                            ),
                        ]),
                      ),
                    ),
                  ),
                  // speed lines
                  for (var i = 0; i < 3; i++)
                    Positioned(
                      left: 18 + ((v * 40 + i * 13) % 40),
                      top: 44 + i * 14.0,
                      child: Container(
                        width: 22 - i * 4.0,
                        height: 3,
                        decoration: BoxDecoration(color: Z.orange.withValues(alpha: .6), borderRadius: BorderRadius.circular(2)),
                      ),
                    ),
                  Positioned(bottom: 14 + bounce, child: const _Truck()),
                ]),
              ),
              const SizedBox(height: 14),
              Text('Signing you in$dots',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Z.ink)),
              const SizedBox(height: 4),
              const Text('Warming up your courier', style: TextStyle(color: Z.muted)),
            ]);
          },
        ),
      ),
    );
  }
}

class _Truck extends StatelessWidget {
  const _Truck();
  @override
  Widget build(BuildContext context) {
    Widget wheel() => Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: Z.ink,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
        );
    return SizedBox(
      width: 130,
      height: 76,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned(
          left: 0,
          top: 0,
          child: Container(
            width: 86,
            height: 58,
            decoration: BoxDecoration(gradient: Z.hot, borderRadius: BorderRadius.circular(12)),
            child: const Center(child: ParcelBox(size: 30, color: Color(0xFFF7D9AE))),
          ),
        ),
        Positioned(
          left: 84,
          top: 16,
          child: Container(
            width: 44,
            height: 42,
            decoration: const BoxDecoration(
              color: Z.purple,
              borderRadius: BorderRadius.only(topRight: Radius.circular(16), bottomRight: Radius.circular(8), topLeft: Radius.circular(6)),
            ),
            child: Align(
              alignment: const Alignment(.4, -.4),
              child: Container(
                width: 18,
                height: 13,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: .85), borderRadius: BorderRadius.circular(4)),
              ),
            ),
          ),
        ),
        Positioned(left: 12, bottom: 0, child: wheel()),
        Positioned(left: 92, bottom: 0, child: wheel()),
      ]),
    );
  }
}
