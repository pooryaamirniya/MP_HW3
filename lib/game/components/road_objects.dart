part of '../sharif_rush_game.dart';

abstract class _RoadObject extends _ScenePart {
  _RoadObject(this.placement) : super(-100 - placement.metre.floor());
  final Placement placement;
  bool resolved = false;
  Prop get prop => placement.prop;
  double get z => placement.metre - run.distance;

  @override
  void update(double dt) {
    // Crossing a plane (rather than testing a narrow rectangle each frame)
    // avoids tunnelling and gives each component a single collision event.
    if (!resolved && z <= .35) {
      resolved = true;
      final event = run.encounter(placement);
      switch (event) {
        case Event.hit:
          game._effects.burst('-1', const Color(0xffff555b));
          game.sound('hit');
          removeFromParent();
        case Event.block:
          game._effects.burst('سپر', const Color(0xff70f5ff));
          game.sound('power');
          removeFromParent();
        case Event.coin:
          game._effects.burst('+${prices[prop]}', const Color(0xffffe253));
          game.sound('coin');
          removeFromParent();
        case Event.power:
          game._effects.burst(powerNames[prop]!, const Color(0xff74fff0));
          game.sound('power');
          removeFromParent();
        case Event.miss:
        case Event.dodge:
          break;
      }
    }
    if (z < -4.7) removeFromParent();
  }

  @override
  void render(Canvas c) {
    if (z > 52 || z < -4.7 || isRemoving) return;
    final t = (52 - z) / 52 * 12 / (12 + z);
    final spacing = w * (.058 + .211 * t);
    var lane = placement.lane.toDouble();
    if (run.active(Prop.magnet) && prices.containsKey(prop) && z < 9 && z > 0) {
      lane = lerpDouble(lane, run.player.x, 1 - z / 9)!;
    }
    c.save();
    c.translate(w / 2 + lane * spacing, h * (.335 + .4 * t));
    final size = spacing * unit / w;
    c.scale(size / 100);
    draw(c);
    c.restore();
  }

  void draw(Canvas c);
}

class _Obstacle extends _RoadObject {
  _Obstacle(super.placement);
  @override
  void draw(Canvas c) {
    final k = switch (prop) {
      Prop.cone => .64,
      Prop.arch => .95,
      Prop.barrier => .86,
      _ => .75,
    };
    c.scale(k);
    shadow(c, 105);
    paintProp(c, prop);
  }
}

const powerNames = {
  Prop.magnet: 'آهنربا',
  Prop.star: 'مصونیت',
  Prop.shield: 'سپر',
  Prop.doubleScore: 'امتیاز دوبرابر',
  Prop.dash: 'شتاب دوبرابر',
};

class _Collectible extends _RoadObject {
  _Collectible(super.placement);
  @override
  void draw(Canvas c) {
    final special = powers.contains(prop);
    final tint = special ? const Color(0xff4afcf5) : const Color(0xffffdf54);
    shadow(c, 48);
    c.translate(0, -35 + 4 * sin(run.elapsed * 5 + placement.metre));
    c.drawCircle(
      Offset.zero,
      41,
      Paint()
        ..shader = Gradient.radial(Offset.zero, 41, [
          tint.withValues(alpha: .83),
          tint.withValues(alpha: 0),
        ]),
    );
    c.drawCircle(
      Offset.zero,
      32,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = tint.withValues(alpha: .96)
        ..strokeWidth = special ? 4 : 2,
    );
    c.scale(special ? .56 : .49);
    c.translate(0, 45);
    paintProp(c, prop);
  }
}
