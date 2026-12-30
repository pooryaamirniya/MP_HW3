part of '../sharif_rush_game.dart';

class _Environment extends _ScenePart {
  _Environment() : super(-1000000000);
  final _art = CampusArt();
  @override
  void render(Canvas canvas) => _art.paint(canvas, Size(w, h), run.distance);
  @override
  void onRemove() {
    _art.dispose();
    super.onRemove();
  }
}

class _Burst {
  _Burst(this.label, this.tint, this.lane, this.raised);

  static const duration = .68;
  final String label;
  final Color tint;
  final double lane;
  final bool raised;
  double remaining = duration;
}

class _Effects extends _ScenePart {
  _Effects() : super(5);
  final _bursts = <_Burst>[];
  double missionTime = 0;
  Mission? mission;

  void burst(String text, Color color) {
    // A magnet can collect a reward on the very same row as a collision.
    // Stack the labels, preserving the hit flash in either event order.
    final raised = _bursts.any((b) => b.remaining > _Burst.duration - .18);
    _bursts.add(_Burst(text, color, run.player.x, raised));
  }

  @override
  void update(double dt) {
    for (final b in _bursts) {
      b.remaining -= dt;
    }
    _bursts.removeWhere((b) => b.remaining <= 0);
    missionTime = max(0, missionTime - dt);
  }

  @override
  void render(Canvas c) {
    for (final b in _bursts) {
      final progress = 1 - b.remaining / _Burst.duration;
      if (b.label == '-1' && progress < .34) {
        c.drawColor(
          b.tint.withValues(alpha: (.34 - progress) * .84),
          BlendMode.srcOver,
        );
      }
      c.save();
      c.translate(w * (.5 + .269 * b.lane), h * .66);
      final paint = Paint()..color = b.tint.withValues(alpha: 1 - progress);
      c.save();
      if (b.raised) c.rotate(pi / 12);
      for (int i = 0; i < 12; i++) {
        c.rotate(pi / 6);
        final radius = unit * (.065 + .18 * progress);
        c.drawOval(
          Rect.fromCenter(
            center: Offset(0, radius),
            width: unit * .017 * (1 - progress),
            height: unit * .045 * (1 - progress),
          ),
          paint,
        );
      }
      c.restore();
      _text(c, b, -unit * ((b.raised ? .325 : .21) + .18 * progress));
      c.restore();
    }
  }

  void _text(Canvas c, _Burst b, double y) {
    final size = unit * .068;
    final text = b.label;
    for (final stroke in [true, false]) {
      final brush = Paint()
        ..color = (stroke ? const Color(0xff182449) : b.tint).withValues(
          alpha: min(1, b.remaining * 5),
        )
        ..style = stroke ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = size * .23;
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: 'Vazir',
            fontVariations: const [FontVariation('wght', 900)],
            fontSize: size,
            foreground: brush,
          ),
        ),
        textDirection: text.startsWith('+') || text.startsWith('-')
            ? TextDirection.ltr
            : TextDirection.rtl,
      )..layout();
      final edge = max(0.0, (w - painter.width) / 2 - size * .3);
      final shift = .269 * w * b.lane;
      final center = shift.clamp(-edge, edge) - shift;
      painter.paint(
        c,
        Offset(center - painter.width / 2, y - painter.height / 2),
      );
      painter.dispose();
    }
  }
}
