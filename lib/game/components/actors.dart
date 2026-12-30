part of '../sharif_rush_game.dart';

// A dash adds travel but doesn't double the characters' leg cadence.
double _stride(Run run) => .8 * run.strideDistance + 8.3 * run.elapsed;

class _Runner extends _ScenePart {
  _Runner() : super(1);

  void _speedTrail(Canvas c) {
    final streak = Paint()
      ..strokeCap = StrokeCap.round
      ..shader = Gradient.linear(
        const Offset(0, -36),
        const Offset(0, 60),
        const [Color(0xfffaf2ff), Color(0xe4ff86eb), Color(0x009b70ff)],
        const [0, .45, 1],
      );
    for (final side in [-1, 1]) {
      for (int i = 0; i < 3; i++) {
        final cycle = (run.elapsed * 2.8 + i / 3 + side * .14) % 1;
        final x = side * (25.0 + 11 * i);
        final y = -40 + 49 * cycle;
        streak.strokeWidth = 2 + 3 * sin(cycle * pi);
        c.drawLine(Offset(x, y), Offset(x * 1.24, y + 46), streak);
      }
    }
  }

  void _dashRing(Canvas c) {
    // Keep a separate ring around an existing shield or star. The trails
    // disappear first so the last moments of protection are easy to see.
    final opacity = min(1.0, run.dashProtection * 4);
    final ring = Rect.fromCircle(center: const Offset(0, -50), radius: 63);
    final arc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 4; i++) {
      final start = run.elapsed * 3.8 + i * pi / 2;
      arc
        ..strokeWidth = 6
        ..color = const Color(0xff8e53f5).withValues(alpha: opacity);
      c.drawArc(ring, start, 1.24, false, arc);
      arc
        ..strokeWidth = 3
        ..color = const Color(0xffffb1fa).withValues(alpha: opacity);
      c.drawArc(ring, start + .36, .86, false, arc);
    }
  }

  @override
  void render(Canvas c) {
    final motion = run.player;
    final scale = unit * .268;
    c.save();
    c.translate(w * (.5 + .269 * motion.x), h * .735);
    shadow(c, scale * (.70 - .22 * motion.jump));
    c.translate(0, -scale * .88 * motion.jump);
    c.scale(scale / 100);
    if (run.active(Prop.dash)) _speedTrail(c);
    if (run.dashProtection > 0) _dashRing(c);
    final power = run.active(Prop.star);
    if (run.shield || power) {
      final tint = power ? const Color(0xffffd329) : const Color(0xff79ffff);
      const center = Offset(0, -50);
      c.drawCircle(center, 57, Paint()..color = tint.withValues(alpha: .21));
      c.drawCircle(
        center,
        57,
        Paint()
          ..color = tint
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
      c.drawArc(
        Rect.fromCircle(center: center, radius: 52),
        3.7,
        .61,
        false,
        Paint()
          ..color = const Color(0xecffffff)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
    if (run.immunity > 0 && (run.immunity * 10).floor().isEven) {
      c.saveLayer(
        const Rect.fromLTRB(-70, -130, 70, 20),
        Paint()..color = const Color(0x71ffffff),
      );
    } else {
      c.save();
    }
    paintPerson(
      c,
      skin: game.profile.runner,
      outfit: game.profile.outfits[game.profile.runner],
      phase: _stride(run),
      lean: motion.lean,
      jump: motion.jump,
      slide: motion.slide,
    );
    c.restore();
    c.restore();
  }
}

class _Chaser extends _ScenePart {
  _Chaser() : super(2);
  double _x = 0, _approach = 0;
  @override
  void update(double dt) {
    _x += (run.player.x - _x) * min(1.0, dt * 6.5);
    final double target;
    if (run.dashProtection > 0) {
      target = -.95;
    } else if (run.immunity > 0 || run.over) {
      target = 1;
    } else {
      target = run.shield || run.active(Prop.star) ? -.65 : 0;
    }
    _approach += (target - _approach) * min(1.0, dt * 4);
  }

  @override
  void render(Canvas c) {
    final scale = unit * .319;
    c.save();
    c.translate(w * (.5 + .351 * _x), h * (.975 - .065 * _approach));
    shadow(c, scale * .72);
    c.scale(scale / 100);
    paintPerson(
      c,
      skin: game.profile.chaser,
      outfit: game.profile.outfits[game.profile.chaser],
      phase: _stride(run) * .92 + 1,
      lean: (run.player.x - _x).clamp(-1, 1),
    );
    c.restore();
  }
}
