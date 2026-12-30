part of '../sharif_rush_game.dart';

class _Runner extends _ScenePart {
  _Runner() : super(1);

  @override
  void render(Canvas c) {
    final motion = run.player;
    final scale = unit * .268;
    c.save();
    c.translate(w * (.5 + .269 * motion.x), h * .735);
    shadow(c, scale * (.70 - .22 * motion.jump));
    c.translate(0, -scale * .88 * motion.jump);
    c.scale(scale / 100);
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
      phase: run.distance * 1.72,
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
    final target = run.immunity > 0 || run.over
        ? 1.0
        : run.shield || run.active(Prop.star)
        ? -.65
        : 0.0;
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
      phase: run.distance * 1.59 + 1,
      lean: (run.player.x - _x).clamp(-1, 1),
    );
    c.restore();
  }
}
