import 'dart:math' as math;
import 'dart:ui';

/// Draws a 100-unit character, anchored at the feet. [phase] is one full
/// stride in radians. The caller handles ground position and jump height.
void paintPerson(
  Canvas canvas, {
  required int skin,
  required double phase,
  bool front = false,
  double jump = 0,
  double slide = 0,
  double lean = 0,
  int outfit = 0,
}) {
  _Person(canvas, skin, front, outfit).draw(phase, jump, slide, lean);
}

// Jacket, shaded fabric, trims, backpack and shadow, skin and shadow.
typedef _Colors = ({
  int top,
  int fold,
  int trim,
  int bag,
  int pocket,
  int face,
  int shade,
});

const _outfits = <_Colors>[
  (
    top: 0xffcc18,
    fold: 0xf58a0f,
    trim: 0xff5038,
    bag: 0xff5832,
    pocket: 0xc52e29,
    face: 0xffc28a,
    shade: 0xe87a52,
  ),
  (
    top: 0xaf71ff,
    fold: 0x7145bf,
    trim: 0xff69a5,
    bag: 0xff5993,
    pocket: 0xb01d66,
    face: 0xffcea5,
    shade: 0xef8969,
  ),
  (
    top: 0x4a80ff,
    fold: 0x3344b4,
    trim: 0x83ff89,
    bag: 0x63df89,
    pocket: 0x0d897c,
    face: 0xcf8058,
    shade: 0x93424a,
  ),
  (
    top: 0x3f659c,
    fold: 0x23356c,
    trim: 0xffc62c,
    bag: 0,
    pocket: 0,
    face: 0xf3a664,
    shade: 0xc8623b,
  ),
  (
    top: 0xab5750,
    fold: 0x703046,
    trim: 0xef364e,
    bag: 0,
    pocket: 0,
    face: 0xffc094,
    shade: 0xdc795a,
  ),
  (
    top: 0xf3fdff,
    fold: 0x91bbdf,
    trim: 0x16c7bf,
    bag: 0,
    pocket: 0,
    face: 0xffbb7b,
    shade: 0xdc6c50,
  ),
];

_Colors _costume(int skin, int outfit) {
  final base = _outfits[skin];
  if (outfit == 0) return base;
  final coral = outfit == 1;
  return (
    top: coral ? 0xff494a : 0x15c9b0,
    fold: coral ? 0xb51d53 : 0x167380,
    trim: coral ? 0xffdd3e : 0xff9a22,
    bag: coral ? 0x6759dd : 0xffaf29,
    pocket: coral ? 0x373480 : 0xcd5d1b,
    face: base.face,
    shade: base.shade,
  );
}

Color jacketColor(int skin, int outfit) =>
    Color(0xff000000 | _costume(skin, outfit).top);

const _ink = 0x161b3a;
const _white = 0xfffdfa;
const _gold = 0xffcf27;

class _Person {
  _Person(this.c, this.skin, this.front, int outfit)
    : colors = _costume(skin, outfit);

  final Canvas c;
  final int skin;
  final bool front;
  final _Colors colors;
  final _fill = Paint();
  final _edge = Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  static const _sides = [-1.0, 1.0];

  Paint _brush(int color) => _fill..color = Color(0xff000000 | color);

  void _line(Path path, int color, [double width = 1.6]) {
    _edge
      ..color = Color(0xff000000 | color)
      ..strokeWidth = width;
    c.drawPath(path, _edge);
  }

  void _shape(Path path, int color, [double edge = 1.8]) {
    path.close();
    c.drawPath(path, _brush(color));
    if (edge > 0) _line(path, _ink, edge);
  }

  void _oval(
    double x,
    double y,
    double rx,
    double ry,
    int color, [
    double edge = 0,
  ]) {
    final rect = Rect.fromCenter(
      center: Offset(x, y),
      width: rx * 2,
      height: ry * 2,
    );
    c.drawOval(rect, _brush(color));
    if (edge > 0) {
      _edge
        ..color = const Color(0xff000000 | _ink)
        ..strokeWidth = edge;
      c.drawOval(rect, _edge);
    }
  }

  void _box(
    double x,
    double y,
    double w,
    double h,
    double r,
    int color, [
    double edge = 1.8,
  ]) {
    _shape(
      Path()..addRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
      ),
      color,
      edge,
    );
  }

  void _bolt(double x, double y, double size, int color) {
    c.save();
    c.translate(x, y);
    c.scale(size / 10);
    _shape(
      Path()
        ..moveTo(3, -6)
        ..lineTo(-4, 1)
        ..lineTo(-0.7, 1)
        ..lineTo(-2, 6)
        ..lineTo(4, -1)
        ..lineTo(0.8, -1),
      color,
      0,
    );
    c.restore();
  }

  void draw(double phase, double jump, double slide, double lean) {
    final step = math.sin(phase);
    final lift = math.cos(phase);
    final run = (1 - jump) * (1 - slide);
    final stride = switch (skin) {
      4 => 0.76,
      2 => 1.15,
      _ => 1.0,
    };
    final bounce = 3.2 * stride * step * step * run;
    final swing = step * run + 0.72 * jump;
    c.save();
    c.rotate(lean * 0.17);
    c.translate(0, -bounce);
    final nearSide = swing < 0 ? -1.0 : 1.0;
    for (final side in [-nearSide, nearSide]) {
      _leg(side, side * swing, side * lift * run, jump, slide);
    }
    c.translate(-2 * slide, -26 + 14 * slide);
    c.rotate((front ? -0.085 : 0.06) * swing * stride + 0.28 * slide);
    // On a slide the torso folds toward the track, tucking below the head.
    c.save();
    c.scale(1, 1 - slide * 0.34);
    if (skin == 1) _scarfTail(phase);
    _arm(nearSide, -swing.abs(), jump, slide);
    _jacket();
    if (!front && skin < 3) _backpack();
    _arm(-nearSide, swing.abs(), jump, slide);
    c.restore();
    c.translate(0, -45 + 17 * slide);
    c.rotate(-0.065 * lift * run - lean * 0.07);
    _head();
    c.restore();
  }

  // The heel swings up on recovery. Depth changes which sneaker faces us.
  void _leg(double side, double reach, double lift, double jump, double slide) {
    c.save();
    c.scale(side, 1);
    final x = 8.5 + 3.3 * reach + slide * 5 + 3 * jump;
    final heel = front ? -reach : reach;
    final y =
        -8.0 -
        3.5 * reach.abs() -
        6 * math.max(0.0, lift) -
        6 * math.max(0.0, heel) -
        jump * (5 - 5 * reach) -
        slide;
    final leg = Path()
      ..moveTo(6, -26 + slide * 13)
      ..quadraticBezierTo(x + 2.8 + 5 * jump, y - 10, x, y);
    _line(leg, _ink, 13);
    _line(leg, reach < 0 ? 0x23305b : 0x38477b, 9.5);
    _line(
      Path()
        ..moveTo(11, -23 + slide * 11)
        ..lineTo(x + 4, y - 2),
      0x556c9f,
      1.5,
    );

    c.translate(x, y);
    c.rotate(0.15 + reach * 0.31 + 0.38 * slide);
    c.scale(0.98 + reach * 0.22);
    final shoe = skin < 3 ? colors.trim : 0x374466;
    _box(-6, -5, 13, 11, 4, shoe);
    _box(-7, 1, 16, 6, 3, _white);
    _box(-5, -1, 14, 5, 2.4, shoe, 1.2);
    _box(-2, -3, 6, 2, 1, _white, 0);
    if (reach > 0) {
      c.translate(0, 6 * (1 - reach));
      c.scale(1, reach);
      _box(-6, -4, 14, 10, 5, 0xfff6df, 1.3);
      _box(-4, -2, 10, 6, 3, 0x354570, 0);
      _line(
        Path()
          ..moveTo(-1, -1)
          ..lineTo(1, 0.5)
          ..lineTo(3, -1),
        0x7085ae,
        1,
      );
    }
    c.restore();
  }

  void _arm(double side, double reach, double jump, double slide) {
    c.save();
    c.scale(side, 1);
    final elbowX = 19 + 4 * jump + 3 * slide;
    final handX =
        (front ? 19 - 3 * reach : 19 + 2 * reach) + 9 * jump + 5 * slide;
    final handY = -9 + (front ? -10 : 8) * reach - 13 * jump + 10 * slide;
    final arm = Path()
      ..moveTo(11, -19)
      ..lineTo(elbowX, -7 - reach * (front ? 4 : -3) - jump * 8)
      ..lineTo(handX, handY);
    _line(arm, _ink, 13.2);
    _line(arm, colors.fold, 9.5);
    _line(arm.shift(const Offset(0, -1.7)), skin == 2 ? _white : colors.top, 6);
    c.translate(handX, handY);
    c.scale(1 + 0.18 * reach);
    c.rotate(-0.28);
    _box(-5, -1, 10, 6, 2, skin == 3 ? _gold : colors.fold, 1.5);
    _oval(0, 0, 5.3, 5.3, colors.shade, 1.6);
    _oval(-0.5, -1, 4.5, 3.8, colors.face);
    _oval(-3.7, 1, 2.2, 2.4, colors.face);
    _line(
      Path()
        ..moveTo(-4.2, -1)
        ..quadraticBezierTo(-1.6, -1, -2, 1),
      colors.shade,
      1.1,
    );
    c.restore();
  }

  void _jacket() {
    _box(-13, -6, 26, 10, 5, 0x253460);
    final coat = Path()
      ..moveTo(-14, -4)
      ..quadraticBezierTo(-12, -17, -15, -22)
      ..quadraticBezierTo(-13, -29, 0, -29)
      ..quadraticBezierTo(13, -29, 15, -22)
      ..quadraticBezierTo(12, -17, 14, -4)
      ..cubicTo(16, 3, -16, 3, -14, -4);
    _shape(coat, colors.fold);
    _shape(
      Path()
        ..moveTo(-13, -6)
        ..lineTo(-13, -23)
        ..lineTo(12, -23)
        ..lineTo(11, -10)
        ..quadraticBezierTo(5, -3, -13, -6),
      colors.top,
      0,
    );
    if (skin == 3) {
      _box(-14, -5, 28, 5, 1.3, _ink, 0);
      _box(-4, -5, 8, 5, 1, _gold, 1.2);
      _box(-2, -3.3, 4, 1.7, 0x9b622f, 0);
      if (!front) {
        _box(-10, -19, 20, 7, 1.6, 0x1e2d55, 1.1);
        for (final x in [-5.0, 0.0, 5.0]) {
          _oval(x, -15.5, 1.6, 1.6, _gold);
        }
        _box(7, -7, 7, 9, 1.5, _ink, 1.3);
      }
    }
    if (!front) {
      if (skin >= 4) {
        _line(
          Path()
            ..moveTo(0, -24)
            ..lineTo(0, -5),
          colors.fold,
          1.3,
        );
        _line(
          Path()
            ..moveTo(-11, -15)
            ..quadraticBezierTo(2, -11, 11, -15),
          colors.fold,
          1.3,
        );
      }
      return;
    }
    if (skin < 3) {
      _line(
        Path()
          ..moveTo(0, -21)
          ..lineTo(0, -3),
        colors.fold,
      );
      for (final s in _sides) {
        _box(10 * s - 2.6, -24, 5.2, 18, 2, colors.bag, 1.6);
        _box(10 * s - 2.8, -12, 5.6, 3, 0.7, 0x344573, 1.1);
        _line(
          Path()
            ..moveTo(3 * s, -20)
            ..lineTo(4 * s, -12),
          _white,
          1.4,
        );
      }
      _bolt(0, -9, 6, _white);
    } else {
      _shape(
        Path()
          ..moveTo(-9, -25)
          ..lineTo(0, -7)
          ..lineTo(9, -25),
        skin == 5 ? colors.trim : _white,
        1.2,
      );
      if (skin == 4) {
        _shape(
          Path()
            ..moveTo(-6, -21)
            ..lineTo(6, -15)
            ..lineTo(6, -21)
            ..lineTo(-6, -15),
          colors.trim,
          1.4,
        );
      } else if (skin == 3) {
        _shape(
          Path()
            ..moveTo(-1, -22)
            ..lineTo(-3, -13)
            ..lineTo(0, -8)
            ..lineTo(3, -13)
            ..lineTo(1, -22),
          _ink,
          0,
        );
      }
      _box(6, -14, 6, 5, 1, skin == 3 ? _gold : _white, 1);
    }
  }

  void _backpack() {
    final bag = colors.bag;
    _box(-16, -19, 32, 18, 4, colors.pocket);
    _box(-13.5, -27, 27, 28, 6, colors.pocket);
    _box(-12.4, -26, 24.5, 24, 5.5, bag, 0);
    _line(
      Path()
        ..moveTo(-10, -15)
        ..lineTo(-10, -19)
        ..quadraticBezierTo(-10, -23, -5, -23)
        ..lineTo(6, -23),
      _white,
      1.4,
    );
    _box(-11, -12, 22, 12, 4, colors.pocket, 1.3);
    _box(-10, -10.8, 20, 8, 3, bag, 0);
    _line(
      Path()
        ..moveTo(-8, -9)
        ..lineTo(8, -9),
      _ink,
      1,
    );
    _box(5, -9.6, 2.5, 4, 0.7, _gold, 0.8);
    _oval(0, -17, 4.2, 4.2, 0x273661, 1);
    _bolt(0, -17, 6, _gold);
    _box(-7, -6.8, 6, 2.8, 0.7, _white, 0);
  }

  void _scarfTail(double phase) {
    c.save();
    c.translate(-9, -24);
    c.rotate(math.sin(phase * 2) * 0.18);
    _shape(
      Path()
        ..moveTo(0, -4)
        ..cubicTo(-9, 6, -14, -2, -23, 7)
        ..lineTo(-18, 7)
        ..lineTo(-20, 11)
        ..cubicTo(-12, 6, -6, 15, 4, 3),
      0x079f9c,
      1.7,
    );
    _line(
      Path()
        ..moveTo(-13, 5)
        ..lineTo(-6, 4),
      0x40f0cf,
      1.4,
    );
    c.restore();
  }

  void _head() {
    final hair = switch (skin) {
      1 => 0x049e9c,
      4 => 0xabb9d1,
      5 => 0x9f382e,
      _ => 0x282544,
    };
    if (skin == 1) {
      _box(-19, -24, 38, 47, 14, hair);
    } else {
      _box(-21, -20, 42, 37, 15, hair);
    }
    if (skin != 1) {
      for (final s in _sides) {
        _oval(s * 19, 6, 5.2, 6, colors.face, 1.8);
        _oval(s * 20, 6, 2.1, 2.8, colors.shade);
      }
    }
    if (front) {
      _face();
    } else if (skin != 1) {
      _box(-10, 10, 20, 9, 4, colors.shade);
      _shape(
        Path()
          ..moveTo(-21, -3)
          ..lineTo(-18, 10)
          ..lineTo(-13, 15)
          ..lineTo(-13, 12)
          ..quadraticBezierTo(-5, 17, 5, 16)
          ..lineTo(2, 13)
          ..quadraticBezierTo(10, 17, 16, 14)
          ..lineTo(15, 11)
          ..lineTo(20, 10)
          ..lineTo(21, -3),
        hair,
      );
      _box(-19, -11, 38, 19, 7, hair, 0);
    }
    switch (skin) {
      case 0:
        _waves();
        _headphones();
      case 1:
        _scarf();
      case 2:
        _ballCap();
      case 3:
        _guardCap();
      case 4:
        _professor();
      case 5:
        _scientist();
    }
  }

  void _face() {
    _box(-19, -16, 38, 36, 15, colors.shade, 1.9);
    _box(-18, -12, 35, 30, 13, colors.face, 0);
    for (final s in _sides) {
      c.save();
      c.scale(s, 1);
      _oval(13, 9, 3.8, 1.8, colors.shade);
      _oval(8, 3, 5.5, 6.6, _white, 1.1);
      _oval(7.5, 3.4, 3.8, 5.6, _ink);
      _oval(7.5, 6.4, 2.5, 1.8, skin == 1 ? 0x0d9085 : 0x884234);
      _oval(7.5 - s * 1.4, 1.2, 1.55, 1.7, _white);
      _oval(9, 4.7, 0.65, 0.65, _white);
      final tough = skin >= 3;
      _line(
        Path()
          ..moveTo(3, tough ? -1 : -4)
          ..quadraticBezierTo(9, tough ? -5 : -8, 12, tough ? -5 : -5),
        _ink,
        tough ? 2.5 : 1.8,
      );
      if (skin == 1) {
        _line(
          Path()
            ..moveTo(14, -2)
            ..lineTo(12, 0)
            ..quadraticBezierTo(8, -5, 4, 0),
          _ink,
          1.5,
        );
      }
      c.restore();
    }
    _oval(0, 8.5, 1.9, 1, colors.shade);
    if (skin <= 2 || skin == 5) {
      _shape(
        Path()
          ..moveTo(-5.3, 11)
          ..quadraticBezierTo(0, 12.4, 5.8, 10)
          ..cubicTo(5, 18, -4, 18, -5.3, 11),
        0x6a2840,
        1.4,
      );
      _shape(
        Path()
          ..moveTo(-4.3, 11.8)
          ..quadraticBezierTo(0, 13, 4.8, 11)
          ..quadraticBezierTo(1, 14.4, -3.3, 13.2),
        _white,
        0,
      );
      _oval(0.7, 15, 2.1, 0.9, 0xff7172);
    } else if (skin == 3) {
      _oval(0, 14, 4, 2.7, _white, 1);
      for (final s in _sides) {
        c.save();
        c.scale(s, 1);
        _shape(
          Path()
            ..moveTo(-0.2, 10.8)
            ..cubicTo(6, 7, 8, 14, 12, 10)
            ..quadraticBezierTo(9, 18, -0.2, 13),
          _ink,
          0,
        );
        c.restore();
      }
    } else {
      _line(
        Path()
          ..moveTo(-4, 14)
          ..quadraticBezierTo(0, 10, 4, 14),
        _ink,
        1.5,
      );
    }
    if (skin == 2 || skin == 4 || skin == 5) {
      final goggles = skin == 5;
      _line(
        Path()
          ..moveTo(-2, 3)
          ..lineTo(2, 3),
        _ink,
        2,
      );
      for (final s in _sides) {
        _line(
          Path()
            ..moveTo(s * 15, 2)
            ..lineTo(s * 20, 1),
          _ink,
          2,
        );
        final rim = Path()
          ..addOval(Rect.fromCircle(center: Offset(8.7 * s, 3), radius: 7.25));
        _line(rim, _ink, goggles ? 4 : 1.8);
        if (goggles) _line(rim, _gold, 2.2);
        _line(
          Path()
            ..moveTo(8.7 * s - 5, 4)
            ..quadraticBezierTo(8.7 * s - 6, 1, 8.7 * s - 3, -1),
          _white,
          1.25,
        );
      }
    }
  }

  void _waves() {
    _shape(
      Path()
        ..moveTo(-21, 4)
        ..quadraticBezierTo(-25, -5, -22, -12)
        ..lineTo(-26, -13)
        ..quadraticBezierTo(-23, -17, -17, -18)
        ..lineTo(-20, -22)
        ..quadraticBezierTo(-12, -27, -6, -24)
        ..quadraticBezierTo(-1, -30, 10, -27)
        ..lineTo(7, -24)
        ..quadraticBezierTo(18, -26, 20, -16)
        ..lineTo(24, -18)
        ..quadraticBezierTo(25, -9, 21, 5)
        ..lineTo(16, 3)
        ..quadraticBezierTo(17, -4, 10, -9)
        ..quadraticBezierTo(6, -5, -4, -5)
        ..lineTo(0, -10)
        ..quadraticBezierTo(-6, -5, -16, -6)
        ..lineTo(-17, 2),
      0x282544,
    );
    _shape(
      Path()
        ..moveTo(-21, -12)
        ..quadraticBezierTo(-17, -18, -10, -20)
        ..lineTo(-13, -17)
        ..quadraticBezierTo(-7, -24, 6, -25)
        ..lineTo(3, -21)
        ..quadraticBezierTo(9, -23, 14, -20)
        ..quadraticBezierTo(7, -19, -2, -14)
        ..lineTo(1, -18)
        ..quadraticBezierTo(-5, -13, -13, -12)
        ..lineTo(-10, -15),
      0x514b70,
      0,
    );
    _line(
      Path()
        ..moveTo(-7, -19)
        ..lineTo(-3, -21),
      0x776b8f,
      1.5,
    );
    if (!front) {
      _box(-18, -12, 36, 20, 5, 0x282544, 0);
      _shape(
        Path()
          ..moveTo(-18, 1)
          ..quadraticBezierTo(-12, 10, 0, 9)
          ..lineTo(-4, 6)
          ..quadraticBezierTo(8, 10, 17, 3)
          ..lineTo(14, 11)
          ..quadraticBezierTo(0, 15, -16, 9),
        0x201e3c,
        0,
      );
    }
  }

  void _headphones() {
    final band = Path()
      ..moveTo(-22, 3)
      ..cubicTo(-24, -34, 24, -34, 22, 3);
    _line(band, _ink, 5.4);
    _line(band, 0x1397d4, 2.4);
    _line(
      Path()
        ..moveTo(-17, -15)
        ..quadraticBezierTo(-11, -22, -3, -23),
      0x8bf8ff,
      1.5,
    );
    for (final s in _sides) {
      c.save();
      c.scale(s, 1);
      c.translate(21, 4);
      c.rotate(0.1);
      _box(-5, -8, 10, 16, 4, 0x0e2d5a);
      _box(-2.8, -7, 8, 14, 3.9, 0x0c9bd9, 1.6);
      _box(-2, -6.2, 6.4, 10.5, 3, 0x2beaff, 0);
      _box(0, -4, 4, 9, 2, 0x1961a8, 0);
      _line(
        Path()
          ..moveTo(0, -4)
          ..lineTo(1, -5),
        _white,
        1.3,
      );
      c.restore();
    }
  }

  void _scarf() {
    final hood = Path()
      ..moveTo(-22, 4)
      ..cubicTo(-25, -15, -15, -26, -1, -26)
      ..quadraticBezierTo(21, -27, 22, -4)
      ..quadraticBezierTo(21, 18, 17, 22)
      ..quadraticBezierTo(8, 28, -1, 25)
      ..lineTo(-10, 29)
      ..quadraticBezierTo(-23, 24, -22, 4);
    if (front) {
      hood
        ..addPath(
          Path()
            ..moveTo(-16, 1)
            ..quadraticBezierTo(-15, -8, -3, -11)
            ..quadraticBezierTo(11, -12, 17, -2)
            ..cubicTo(20, 14, 7, 20, 0, 20)
            ..quadraticBezierTo(-17, 18, -16, 1)
            ..close(),
          Offset.zero,
        )
        ..fillType = PathFillType.evenOdd;
    }
    _shape(hood, 0x0ac0ae);
    _shape(
      Path()
        ..moveTo(-19, 1)
        ..quadraticBezierTo(-18, -22, -1, -24)
        ..lineTo(5, -23)
        ..quadraticBezierTo(-11, -21, -19, 1),
      0x77fadd,
      0,
    );
    _shape(
      Path()
        ..moveTo(-17, 19)
        ..quadraticBezierTo(14, 29, 19, -4)
        ..quadraticBezierTo(22, 12, 16, 21)
        ..quadraticBezierTo(8, 26, -1, 24)
        ..lineTo(-10, 27),
      0x087887,
      0,
    );
    _line(
      Path()
        ..moveTo(-14, 21)
        ..quadraticBezierTo(-1, 28, 12, 14),
      0x007486,
      1.5,
    );
    if (front) {
      _shape(
        Path()
          ..moveTo(-16, 2)
          ..quadraticBezierTo(-8, -9, 1, -9)
          ..lineTo(0, -6)
          ..lineTo(7, -9)
          ..lineTo(14, -4)
          ..quadraticBezierTo(11, -13, -4, -11)
          ..quadraticBezierTo(-14, -9, -16, 2),
        0x282544,
        0,
      );
    } else {
      _line(
        Path()
          ..moveTo(-13, -1)
          ..quadraticBezierTo(-10, 13, 3, 16),
        0x049e9c,
        2,
      );
      _line(
        Path()
          ..moveTo(-8, -8)
          ..quadraticBezierTo(-7, 1, 1, 6),
        0x24d3bd,
        2.5,
      );
    }
    for (var i = 0; i < 5; i++) {
      final a = i * math.pi * 0.4;
      _oval(
        -17 + math.cos(a) * 2.8,
        -6 + math.sin(a) * 2.8,
        1.9,
        1.9,
        _white,
        0.4,
      );
    }
    _oval(-17, -6, 2.3, 2.3, _gold, 0.7);
  }

  void _ballCap() {
    if (front) {
      _shape(
        Path()
          ..moveTo(-16, -11)
          ..quadraticBezierTo(-29, -14, -30, -7)
          ..quadraticBezierTo(-29, -2, -16, -5),
        0xbc2854,
      );
    }
    _shape(
      Path()
        ..moveTo(-22, -7)
        ..cubicTo(-21, -33, 20, -33, 22, -6)
        ..quadraticBezierTo(0, -10, -22, -7),
      0xff385d,
    );
    _shape(
      Path()
        ..moveTo(5, -24)
        ..quadraticBezierTo(18, -22, 21, -8)
        ..lineTo(11, -9)
        ..quadraticBezierTo(12, -18, 5, -24),
      0xbc2854,
      0,
    );
    _line(
      Path()
        ..moveTo(-16, -15)
        ..quadraticBezierTo(-13, -20, -7, -21),
      0xff98ae,
      2,
    );
    _box(-3, -27, 6, 3, 1.5, 0xf72861, 1.2);
    if (front) {
      _box(-7, -15, 14, 7, 3.4, _ink, 0);
      _box(-8, -10, 16, 3.5, 1.5, colors.trim, 1);
      for (final x in [-4.0, -1.0, 2.0]) {
        _oval(x, -8.3, 0.65, 0.65, _ink);
      }
    } else {
      _shape(
        Path()
          ..moveTo(-22, -7)
          ..quadraticBezierTo(2, -14, 22, -6)
          ..lineTo(24, -3)
          ..quadraticBezierTo(20, 3, -15, 0)
          ..quadraticBezierTo(-25, 0, -22, -7),
        0xbf294e,
      );
      _shape(
        Path()
          ..moveTo(-21, -7)
          ..quadraticBezierTo(4, -13, 21, -6)
          ..lineTo(22, -4)
          ..quadraticBezierTo(4, -7, -22, -4),
        0xff5671,
        0,
      );
      _bolt(0, -17, 9, _white);
    }
  }

  void _guardCap() {
    _shape(
      Path()
        ..moveTo(-21, -8)
        ..quadraticBezierTo(-27, -14, -22, -19)
        ..quadraticBezierTo(-2, -30, 22, -19)
        ..quadraticBezierTo(27, -14, 21, -8)
        ..quadraticBezierTo(0, -4, -21, -8),
      0x304276,
    );
    _shape(
      Path()
        ..moveTo(-22, -16)
        ..quadraticBezierTo(-6, -28, 20, -18)
        ..quadraticBezierTo(-1, -21, -22, -13),
      0x5279a9,
      0,
    );
    final band = Path()
      ..moveTo(-20, -9)
      ..quadraticBezierTo(0, -13, 20, -9);
    _line(band, _ink, 6);
    _line(band, _gold, 2.2);
    if (front) {
      _shape(
        Path()
          ..moveTo(-21, -7)
          ..quadraticBezierTo(0, -12, 21, -7)
          ..quadraticBezierTo(15, 1, -1, -3)
          ..quadraticBezierTo(-16, 0, -21, -7),
        0x202849,
      );
      _line(
        Path()
          ..moveTo(-16, -6)
          ..lineTo(-9, -7),
        0x566184,
        1.5,
      );
    }
    _shape(
      Path()
        ..moveTo(-6, -18)
        ..lineTo(0, -20)
        ..lineTo(6, -18)
        ..quadraticBezierTo(7, -11, 0, -8)
        ..quadraticBezierTo(-7, -11, -6, -18),
      _gold,
      1.3,
    );
    _bolt(0, -14, 6, 0xb25816);
  }

  void _professor() {
    if (front) {
      _oval(0, -11, 15, 11, colors.face);
      _line(
        Path()
          ..moveTo(-9, -18)
          ..quadraticBezierTo(-5, -21, -2, -20),
        _white,
        1.4,
      );
      _line(
        Path()
          ..moveTo(-5, -11)
          ..quadraticBezierTo(0, -13, 6, -11),
        colors.shade,
        1.1,
      );
    }
    for (final s in _sides) {
      c.save();
      c.scale(s, 1);
      _shape(
        Path()
          ..moveTo(10, -18)
          ..quadraticBezierTo(18, -23, 24, -20)
          ..lineTo(21, -16)
          ..quadraticBezierTo(28, -16, 27, -10)
          ..lineTo(23, -11)
          ..quadraticBezierTo(26, -5, 20, 1)
          ..lineTo(18, -5)
          ..lineTo(17, -3)
          ..quadraticBezierTo(14, -17, 10, -18),
        0xe6f4ff,
      );
      _line(
        Path()
          ..moveTo(16, -17)
          ..quadraticBezierTo(18, -16, 19, -12),
        _white,
        2,
      );
      c.restore();
    }
    if (!front) {
      _shape(
        Path()
          ..moveTo(-16, -14)
          ..quadraticBezierTo(-2, -6, 16, -14)
          ..lineTo(13, -6)
          ..quadraticBezierTo(-1, 0, -16, -8),
        0xd6e8fa,
        0,
      );
    }
    _shape(
      Path()
        ..moveTo(-6, -21)
        ..quadraticBezierTo(-6, -28, 5, -26)
        ..lineTo(2, -24)
        ..lineTo(8, -24)
        ..lineTo(5, -21),
      0xe6f4ff,
      1.5,
    );
  }

  void _scientist() {
    _shape(
      Path()
        ..moveTo(-20, -4)
        ..lineTo(-26, -9)
        ..lineTo(-21, -12)
        ..lineTo(-23, -22)
        ..lineTo(-15, -19)
        ..lineTo(-14, -26)
        ..lineTo(-8, -23)
        ..lineTo(-1, -29)
        ..lineTo(3, -23)
        ..lineTo(12, -27)
        ..lineTo(12, -22)
        ..lineTo(21, -22)
        ..lineTo(19, -16)
        ..lineTo(26, -17)
        ..lineTo(20, -5)
        ..lineTo(10, -9)
        ..lineTo(2, -5)
        ..lineTo(4, -10)
        ..lineTo(-8, -6)
        ..lineTo(-7, -10),
      0xde5624,
    );
    _shape(
      Path()
        ..moveTo(-21, -18)
        ..lineTo(-15, -16)
        ..lineTo(-13, -23)
        ..lineTo(-8, -20)
        ..lineTo(-2, -26)
        ..lineTo(0, -22)
        ..lineTo(9, -24)
        ..lineTo(6, -20)
        ..lineTo(15, -19)
        ..quadraticBezierTo(2, -18, -13, -12)
        ..lineTo(-13, -15)
        ..lineTo(-19, -13),
      0xff9a34,
      0,
    );
    if (!front) {
      _line(
        Path()
          ..moveTo(-20, 1)
          ..quadraticBezierTo(0, 5, 20, 1),
        _ink,
        7,
      );
      _line(
        Path()
          ..moveTo(-19, 1)
          ..quadraticBezierTo(0, 5, 19, 1),
        _gold,
        3.5,
      );
      _box(-5, -2, 10, 10, 2, 0x2a4664, 1.3);
      _box(-2, 0, 4, 6, 1, colors.trim, 0);
    }
    c.save();
    c.translate(20, -3);
    c.rotate(0.36);
    _box(-1.6, -10, 3.2, 15, 1, _gold, 1);
    _box(-1.6, -10, 3.2, 4, 1, 0xff4774, 0.7);
    c.restore();
  }
}
