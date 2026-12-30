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

class _Effects extends _ScenePart {
  _Effects() : super(5);
  double time = 0, x = 0, missionTime = 0;
  Mission? mission;
  Color tint = const Color(0xffffffff);
  String label = '';

  void burst(String text, Color color) {
    label = text;
    tint = color;
    time = .68;
    x = run.player.x;
  }

  @override
  void update(double dt) {
    time = max(0, time - dt);
    missionTime = max(0, missionTime - dt);
  }

  @override
  void render(Canvas c) {
    if (time > 0) {
      final progress = 1 - time / .68;
      if (label == '-1' && progress < .34) {
        c.drawColor(
          tint.withValues(alpha: (.34 - progress) * .84),
          BlendMode.srcOver,
        );
      }
      c.save();
      c.translate(w * (.5 + .269 * x), h * .66);
      final paint = Paint()..color = tint.withValues(alpha: 1 - progress);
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
      _text(
        c,
        label,
        -unit * (.21 + .18 * progress),
        unit * .068,
        tint,
        min(1, time * 5),
      );
      c.restore();
    }
    if (missionTime > 0) {
      c.save();
      c.translate(w * .5, h * .21);
      _text(
        c,
        'مأموریت کامل شد!  +${mission!.reward} سکه',
        0,
        unit * .053,
        const Color(0xffffe64d),
        min(1, missionTime * 3),
      );
      c.restore();
    }
  }

  void _text(
    Canvas c,
    String text,
    double y,
    double size,
    Color color,
    double alpha,
  ) {
    for (final stroke in [true, false]) {
      final brush = Paint()
        ..color = (stroke ? const Color(0xff182449) : color).withValues(
          alpha: alpha,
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
        textDirection: label == text && RegExp('[0-9]').hasMatch(text)
            ? TextDirection.ltr
            : TextDirection.rtl,
      )..layout();
      painter.paint(c, Offset(-painter.width / 2, y - painter.height / 2));
      painter.dispose();
    }
  }
}
