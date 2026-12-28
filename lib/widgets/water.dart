import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../theme.dart';
import 'stillness.dart';

/// Where the two sets of ripples are, and how close they have come.
@immutable
class Pose {
  const Pose({
    required this.you,
    required this.them,
    required this.reach,
    this.merged = 0,
    this.liveliness = 1,
  });

  /// Centres. Across, from 0 to 1. Down, in pixels.
  final Offset you, them;

  /// How far the ripples travel, as a share of the width.
  final double reach;

  /// 0 when blue and amber are apart, 1 when both have turned green.
  final double merged;

  /// How fast the water moves.
  final double liveliness;

  static Pose lerp(Pose a, Pose b, double t) {
    double mix(double x, double y) => x + (y - x) * t;
    return Pose(
      you: Offset.lerp(a.you, b.you, t)!,
      them: Offset.lerp(a.them, b.them, t)!,
      reach: mix(a.reach, b.reach),
      merged: mix(a.merged, b.merged),
      liveliness: mix(a.liveliness, b.liveliness),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Pose &&
      other.you == you &&
      other.them == them &&
      other.reach == reach &&
      other.merged == merged &&
      other.liveliness == liveliness;

  @override
  int get hashCode => Object.hash(you, them, reach, merged, liveliness);
}

/// A pool of water behind the whole app.
///
/// Two people make ripples in it: blue is the person holding the phone, amber
/// is the other person. Where they meet, the water turns green. It answers to
/// the voice, and to a touch.
class Water extends StatefulWidget {
  const Water({super.key, required this.pose, this.voice});

  final Pose pose;

  /// How loud the person is speaking, from 0 to 1.
  final ValueListenable<double>? voice;

  @override
  State<Water> createState() => _WaterState();
}

class _WaterState extends State<Water> with TickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );
  final _pool = _Pool();
  late Pose _from = Pose(
    you: widget.pose.you,
    them: widget.pose.them,
    reach: 0,
    liveliness: widget.pose.liveliness,
  );
  Duration _last = Duration.zero;
  bool _still = false;

  Pose get _pose => Pose.lerp(
    _from,
    widget.pose,
    Curves.easeInOutCubic.transform(_move.value),
  );

  @override
  void initState() {
    super.initState();
    _move.addListener(_place);
  }

  void _place() => _pool.place(_pose);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final wasStill = _still;
    _still = prefersStillness(context);
    if (_still) {
      _ticker.stop();
      _move.value = 1;
      _place();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
      if (!wasStill && _move.value == 0) _move.forward();
    }
  }

  @override
  void didUpdateWidget(Water old) {
    super.didUpdateWidget(old);
    if (old.pose == widget.pose) return;
    _from = Pose.lerp(
      _from,
      old.pose,
      Curves.easeInOutCubic.transform(_move.value),
    );
    if (_still) {
      _move.value = 1;
      _place();
    } else {
      _move.forward(from: 0);
    }
  }

  void _tick(Duration now) {
    // A long pause (the app was in the background) must not jump the water.
    final dt = math.min((now - _last).inMicroseconds / 1e6, 0.05);
    _last = now;
    _pool.advance(dt, widget.voice?.value ?? 0);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _move.dispose();
    _pool.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _still ? null : (e) => _pool.touch(e.localPosition),
      child: RepaintBoundary(
        child: CustomPaint(size: Size.infinite, painter: _WaterPainter(_pool)),
      ),
    ),
  );
}

/// The moving parts.
class _Pool extends ChangeNotifier {
  Pose? pose;
  double time = 0;

  /// Follows the voice, without jumping.
  double energy = 0;
  final touches = <({Offset at, double since})>[];

  void place(Pose next) {
    pose = next;
    notifyListeners();
  }

  void advance(double dt, double voice) {
    time += dt * ((pose?.liveliness ?? 1) + energy * 1.4);
    // Quick to rise, slow to fall, like water.
    energy += (voice - energy) * math.min(1, dt * (voice > energy ? 12 : 3));
    touches.removeWhere((t) => time - t.since > 3);
    notifyListeners();
  }

  void touch(Offset at) {
    if (touches.length > 5) touches.removeAt(0);
    touches.add((at: at, since: time));
  }
}

class _WaterPainter extends CustomPainter {
  _WaterPainter(this.pool) : super(repaint: pool);

  final _Pool pool;

  static const _rings = 9;

  /// One slightly uneven ring for each person, 1 pixel in radius.
  static final _youShape = _shape(0.4), _themShape = _shape(2.1);

  static Path _shape(double seed) {
    final path = Path();
    for (var k = 0; k <= 96; k++) {
      final t = k / 96 * 2 * math.pi;
      final r =
          1 +
          0.038 * math.sin(2 * t + seed) +
          0.026 * math.sin(3 * t - seed * 1.7);
      final p = Offset(r * math.cos(t), r * math.sin(t));
      k == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final whole = Offset.zero & size;
    canvas
      ..clipRect(whole)
      ..drawRect(
        whole,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF1C6654), Tones.deep, Color(0xFF0D362C)],
            stops: [0, 0.38, 1],
          ).createShader(whole),
      );
    final pose = pool.pose;
    if (pose == null) return;

    final width = math.min(size.width, 560.0), left = (size.width - width) / 2;
    final reach = pose.reach * width;
    if (reach < 1) return;
    final you = Offset(left + pose.you.dx * width, pose.you.dy);
    final them = Offset(left + pose.them.dx * width, pose.them.dy);
    final m = pose.merged;
    final youColour = Color.lerp(Tones.youGlow, Tones.sharedGlow, m)!;
    final themColour = Color.lerp(Tones.themGlow, Tones.sharedGlow, m)!;

    _light(canvas, you, reach, youColour, 0.30 + 0.25 * pool.energy);
    _light(canvas, them, reach, themColour, 0.24);
    _ripples(canvas, _youShape, you, reach, youColour, pool.energy);
    // Once they have met there is one set of ripples, not two.
    if (m < 1) {
      _ripples(canvas, _themShape, them, reach, themColour, 0, 1 - m);
    }

    // Where they meet.
    if (m < 0.98) {
      final gap = (you - them).distance;
      _light(
        canvas,
        Offset.lerp(you, them, 0.5)!,
        math.max(0, reach - gap / 2) + reach * 0.35,
        Tones.shared,
        0.75 * (1 - m),
      );
      canvas
        ..save()
        ..clipPath(_outline(_youShape, you, reach))
        ..clipPath(_outline(_themShape, them, reach));
      _ripples(canvas, _youShape, you, reach, Tones.sharedGlow, pool.energy);
      _ripples(canvas, _themShape, them, reach, Tones.sharedGlow, 0);
      canvas.restore();
    }

    for (final t in pool.touches) {
      final age = pool.time - t.since;
      for (var i = 0; i < 3; i++) {
        final a = (age - i * 0.28) / 2.2;
        if (a <= 0 || a >= 1) continue;
        canvas.drawCircle(
          t.at,
          10 + 110 * Curves.easeOut.transform(a),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..color = Colors.white.withValues(alpha: 0.5 * (1 - a) * (1 - a)),
        );
      }
    }
  }

  Path _outline(Path shape, Offset centre, double reach) => shape.transform(
    (Matrix4.identity()
          ..translateByDouble(centre.dx, centre.dy, 0, 1)
          ..scaleByDouble(reach, reach, 1, 1))
        .storage,
  );

  void _light(Canvas c, Offset at, double reach, Color colour, double alpha) {
    final r = reach * 0.95;
    c.drawCircle(
      at,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [
            colour.withValues(alpha: alpha),
            colour.withValues(alpha: alpha * 0.3),
            colour.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: at, radius: r)),
    );
  }

  /// Rings that travel outwards and fade as they go.
  void _ripples(
    Canvas canvas,
    Path shape,
    Offset centre,
    double reach,
    Color colour,
    double energy, [
    double strength = 1,
  ]) {
    final slot = (pool.time * 0.42) % 1;
    for (var i = 0; i < _rings; i++) {
      final f = (i + slot) / _rings;
      final wave = energy * 0.09 * math.sin(f * 15 - pool.time * 7);
      final r = reach * f * (1 + wave);
      if (r < 1) continue;
      final alpha = strength * math.min(1.0, f * 7) * math.pow(1 - f, 0.75);
      canvas
        ..save()
        ..translate(centre.dx, centre.dy)
        ..scale(r)
        ..drawPath(
          shape,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = (2.6 - 1.0 * f + energy * 1.2) / r
            ..color = colour.withValues(alpha: alpha.clamp(0.0, 1.0)),
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_WaterPainter old) => old.pool != pool;
}
