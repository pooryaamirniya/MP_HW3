import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// A scrolling campus, painted back-to-front in a 400-unit-wide coordinate
/// system. All motion is a function of distance, so pause freezes every layer.
class CampusArt {
  final Map<String, TextPainter> _signs = {};

  void paint(Canvas canvas, Size size, double distance) {
    if (size.isEmpty) return;
    final unit = size.width / 400;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(size.width / 2, 0);
    canvas.scale(unit);
    _Campus(canvas, size.height / unit, distance, _signs).draw();
    canvas.restore();
  }

  void dispose() {
    for (final sign in _signs.values) {
      sign.dispose();
    }
    _signs.clear();
  }
}

class _Campus {
  _Campus(this.c, this.h, this.distance, this.signs);

  final Canvas c;
  final double h, distance;
  final Map<String, TextPainter> signs;
  final _paint = Paint();
  static const ink = 0xff233857;
  static const ivory = 0xfffff5cf;
  double get horizon => .335 * h;

  // The ground plane is shared by the road, buildings and moving props.
  // A point 52 m away lands at the gate. The runner is at z = 0.
  double _t(double z) => (52 - z) / 52 * 12 / (12 + z);
  double _lane(double t) => 400 * (.058 + .211 * t);
  double _y(double t) => horizon + .4 * h * t;

  Paint _fill(int color) => _paint
    ..style = PaintingStyle.fill
    ..color = Color(color);

  void _rect(double x, double y, double w, double height, int color) =>
      c.drawRect(Rect.fromLTWH(x, y, w, height), _fill(color));

  void _round(
    double x,
    double y,
    double w,
    double height,
    double radius,
    int color,
  ) {
    final r = Rect.fromLTWH(x, y, w, height);
    c.drawRRect(
      RRect.fromRectAndRadius(r, Radius.circular(radius)),
      _fill(color),
    );
  }

  void _oval(double x, double y, double rx, double ry, int color) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: 2 * rx, height: 2 * ry),
      _fill(color),
    );
  }

  void _poly(int color, List<double> points) {
    final p = Path()..moveTo(points[0], points[1]);
    for (var i = 2; i < points.length; i += 2) {
      p.lineTo(points[i], points[i + 1]);
    }
    c.drawPath(p..close(), _fill(color));
  }

  void _gradient(Rect box, List<Color> colors) {
    c.drawRect(
      box,
      Paint()
        ..shader = ui.Gradient.linear(
          box.topCenter,
          box.bottomCenter,
          colors,
          List.generate(colors.length, (i) => i / (colors.length - 1)),
        ),
    );
  }

  void _sign(String label, double x, double y, double width) {
    final painter = signs.putIfAbsent(
      label,
      () => TextPainter(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            fontFamily: 'Vazir',
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Color(ivory),
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout(),
    );
    c.save();
    c.translate(x, y);
    c.scale(width / painter.width);
    painter.paint(c, Offset(-painter.width / 2, -painter.height / 2));
    c.restore();
  }

  void draw() {
    _sky();
    _road();
    _gate();
    for (final side in [-1, 1]) {
      c.save();
      c.scale(side.toDouble(), 1);
      _faculties(side);
      _verge(side);
      c.restore();
    }
  }

  void _sky() {
    _gradient(Rect.fromLTRB(-200, 0, 200, horizon + 1), const [
      Color(0xff279ded),
      Color(0xff62d9fc),
      Color(0xffcefbff),
      Color(0xffffefcb),
    ]);
    final sun = Offset(149, horizon * .36);
    c.drawCircle(
      sun,
      124,
      Paint()
        ..shader = ui.Gradient.radial(
          sun,
          124,
          const [Color(0xeaffffcc), Color(0x56ffffe1), Color(0x00fffbd7)],
          const [0, .35, 1],
        ),
    );
    c.drawCircle(sun, 31, _fill(0x4fffffd1));
    c.drawCircle(sun, 22, _fill(0xfffffee1));

    // Two slow cloud banks, then the snow line of the Alborz.
    final drift = distance * .25;
    for (var i = 0; i < 4; i++) {
      final x = (465 + i * 143 - drift) % 576 - 288;
      _cloud(x, horizon * (.67 - (i % 3) * .07), .55 + i * .08);
    }
    _cloud((145 - drift * 2.3) % 630 - 315, horizon * .31, 1.16);
    _cloud((502 - drift * 2.3) % 630 - 315, horizon * .49, 1.36);
    _cloud((400 - drift * 2.3) % 630 - 315, horizon * .14, .44);
    c.save();
    c.translate(13 * math.sin(distance / 76), horizon);
    c.scale(1, (h / 850).clamp(.65, 1.2));
    _poly(0xff8ebede, [
      -232,
      0,
      -235,
      -67,
      -183,
      -39,
      -113,
      -113,
      -74,
      -76,
      -51,
      -88,
      8,
      -44,
      49,
      -86,
      62,
      -78,
      111,
      -123,
      167,
      -70,
      179,
      -81,
      227,
      -55,
      230,
      0,
    ]);
    _poly(0xff6fa6cf, [
      -200,
      0,
      -113,
      -113,
      -118,
      -85,
      -95,
      -67,
      -81,
      -72,
      0,
      -12,
      111,
      -123,
      98,
      -77,
      137,
      -49,
      159,
      -57,
      230,
      -3,
      230,
      0,
    ]);
    _poly(0xffeffcff, [
      -154,
      -70,
      -113,
      -113,
      -74,
      -76,
      -97,
      -85,
      -102,
      -80,
      -117,
      -96,
      -125,
      -80,
      -131,
      -86,
    ]);
    _poly(0xffeffcff, [
      62,
      -78,
      111,
      -123,
      157,
      -79,
      121,
      -99,
      121,
      -88,
      108,
      -98,
      91,
      -79,
      92,
      -94,
    ]);
    _poly(0xff6699ba, [
      -235,
      0,
      -226,
      -67,
      -148,
      -35,
      -82,
      -70,
      -41,
      -35,
      -22,
      -48,
      3,
      -34,
      71,
      -57,
      111,
      -40,
      158,
      -68,
      238,
      -31,
      236,
      0,
    ]);
    c.restore();

    c.save();
    c.translate(0, horizon);
    for (var i = -10; i < 10; i++) {
      final height = 13.0 + (i * 37).abs() % 21;
      _rect(i * 20, -height, 21, height, 0xff85bcca);
      _rect(i * 20 + 7, -height - 4, 9, 5, 0xff85bcca);
      _rect(i * 20 + 4, 3 - height, 13, 3, 0xffb7e5df);
      _oval(i * 20, -6, 16, 9 + (i * 3) % 7, 0xff409a87);
    }
    c.restore();
  }

  void _cloud(double x, double y, double scale) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    _round(-74, -3, 144, 9, 6, 0xaaffffff);
    _round(4, 10, 78, 4, 2, 0x88ffffff);
    c.drawPath(
      Path()
        ..moveTo(-69, 0)
        ..quadraticBezierTo(-68, -12, -46, -12)
        ..cubicTo(-41, -38, -25, -33, -17, -30)
        ..cubicTo(-11, -60, 27, -57, 30, -21)
        ..quadraticBezierTo(54, -27, 58, -8)
        ..quadraticBezierTo(76, -9, 80, 0)
        ..close(),
      _fill(0xf7ffffff),
    );
    c.restore();
  }

  // Project a strip of road or a walkway tile in lane coordinates.
  void _band(double far, double near, double x1, double x2, int color) {
    final a = _lane(far), b = _lane(near);
    final top = _y(far), bottom = _y(near);
    _poly(color, [a * x1, top, a * x2, top, b * x2, bottom, b * x1, bottom]);
  }

  void _road() {
    _gradient(Rect.fromLTRB(-200, horizon, 200, h), const [
      Color(0xff8892ac),
      Color(0xff666985),
      Color(0xff524e6d),
    ]);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      _band(0, 1.7, 1.50, 9, 0xff85c757);
      _band(0, 1.7, 1.50, 1.60, 0xff24516a);
      _band(0, 1.7, 1.60, 1.93, 0xffc7e75f);
      _band(0, 1.7, 1.91, 2.52, 0xffbc7860);
      _band(0, 1.7, 1.94, 2.49, 0xffffca88);
      _band(0, 1.7, 2.19, 2.20, 0xffde9d76);
      _band(0, 1.7, 1.29, 1.50, 0x26323057);
      _band(0, 1.7, 1.40, 1.50, 0x40323057);
      _band(0, 1.7, 1.38, 1.407, 0xffffd168);

      for (double z = 54 - distance % 3; z > -5.5; z -= 3) {
        final far = _t(math.min(z + 3, 52));
        if (far > 1.68 || z >= 52) continue;
        _band(far, _t(z), 1.525, 1.60, 0xfff8ffdf);
        if (z + 1.5 < 52) {
          _band(far, _t(z + 1.5), 1.525, 1.60, 0xff169b90);
        }
        if (z + 3 < 52) _band(far, _t(z + 2.9), 1.94, 2.49, 0x99a7654c);
      }
      for (double z = 54 - distance % 6; z > -7.5; z -= 6) {
        if (z >= 52) continue;
        _band(_t(math.min(z + 3, 52)), _t(z), .477, .523, 0xeafff8ce);
      }
      // Low-contrast road aggregate, fixed to the ground.
      final start = (distance - 5) ~/ 3;
      for (var i = start; i < start + 11; i++) {
        final z = i * 3 - distance;
        if (z < -4.5) continue;
        final x = ((i * 17 * side) % 23) / 19 + .08;
        _band(_t(z + .13), _t(z), x, x + .09, 0x2422284d);
        _band(_t(z + .29), _t(z + .24), x + .08, x + .13, 0x35fff2da);
      }
      c.restore();
    }
  }

  // A row of buildings viewed obliquely. The nearer edge of each wall
  // projects higher and wider as the player approaches.
  void _faculties(int side) {
    final offset = distance + (side == 1 ? 7 : 0);
    final end = ((offset + 52) / 22).floor();
    for (var i = end; i >= end - 2; i--) {
      final z = i * 22 - offset;
      if (z + 19 <= 7) continue;
      final far = _t(math.min(52, z + 19)), near = _t(math.max(7, z));
      final high = 3.42 + ((i + side) % 3) * .51;
      final cold = (i + side) % 4 == 2;
      void wall(double base, double top, int color, [double plane = 3.12]) {
        final w1 = _lane(far), w2 = _lane(near);
        final x1 = w1 * plane, x2 = w2 * plane;
        final y1 = _y(far), y2 = _y(near);
        _poly(color, [
          x1,
          y1 - w1 * top,
          x2,
          y2 - w2 * top,
          x2,
          y2 - w2 * base,
          x1,
          y1 - w1 * base,
        ]);
      }

      final p = _lane(near);
      final x = p * 3.12, y = _y(near);
      final brick = cold ? 0xff498793 : 0xffd7704c;
      if (x < 200) {
        _rect(
          x - 1,
          y - high * p,
          201 - x,
          p * high,
          cold ? 0xff28607e : 0xff9e4f47,
        );
        _rect(x - 1, y - high * p, 201 - x, p * .12, 0xfff1a967);
        for (var floor = 0; floor < 3; floor++) {
          _rect(
            x + p * .15,
            y - (high - .36 - floor * .93) * p,
            p * .81,
            .61 * p,
            ink,
          );
        }
      }
      wall(0, high, brick);
      wall(0, .23, ink);
      for (var floor = 0; floor < 3; floor++) {
        final level = high - .32 - floor * .93;
        wall(level - .69, level, ink);
        wall(level - .64, level - .11, side == 1 ? 0xff4878a1 : 0xff315884);
        wall(level - .52, level - .42, 0xff5d9bb8);
        wall(level - .79, level - .68, 0xffffc57f);
      }
      for (var column = 0; column <= 5; column++) {
        final colZ = z + column * 3.8;
        if (colZ >= 52 || colZ <= 7) continue;
        final t = _t(colZ), w = _lane(t);
        final outer = column == 0 || column == 5;
        final left = w * 3.12;
        _rect(
          left - .025 * w,
          _y(t) - high * w,
          (outer ? .19 : .07) * w,
          high * w,
          outer ? brick : ink,
        );
        if (outer) {
          _rect(
            left - .04 * w,
            _y(t) - high * w,
            .07 * w,
            high * w,
            0xffffbd74,
          );
        }
      }
      wall(high - .16, high, ink, 3.10);
      wall(high - .07, high + .07, 0xffffe095, 3.09);
      wall(high + .07, high + .12, ink, 3.09);
    }
  }

  // Plantings, benches, lamps and signs are anchored at regular distances.
  // Offset the two sides to break symmetry and keep views of the buildings.
  void _verge(int side) {
    final offset = distance + (side == 1 ? 4 : 0);
    final end = ((offset + 52) / 7).floor();
    for (var i = end; i >= end - 8; i--) {
      final z = i * 7 - offset;
      if (z < -4) continue;
      final t = _t(z), w = _lane(t);
      c.save();
      // The boulevard opens out into a small plaza beside the gate.
      c.translate(math.max(0, (z - 31) * .68), _y(t));
      c.scale(w / 100);
      final type = (i + (side == 1 ? 2 : 0)) % 6;
      final warm = (i ~/ 18) % 3 == 1;
      if (type.isEven) {
        _tree(type == 2, warm);
      } else if (type == 1) {
        _directionSign(i ~/ 6, side);
      } else if (type == 3) {
        _bench();
      } else {
        _lamp(i ~/ 6);
      }
      if (i.isOdd) _shrubs(warm);
      c.restore();
    }
  }

  void _tree(bool cypress, bool warm) {
    c.save();
    c.translate(260, 0);
    _oval(-25, 0, 85, 11, 0x4433474c);
    _oval(-88, 4, 52, 9, 0x27232a4a);
    _poly(ink, [-14, 1, -7, -112, 10, -112, 15, 1]);
    _poly(0xff994f38, [-10, -2, -4, -112, 6, -112, 10, -2]);
    _poly(0xfff69654, [-9, -2, -4, -108, -2, -108, -4, -2]);
    _poly(ink, [-4, -52, -37, -94, -28, -94, 4, -66, 40, -112, 37, -95]);
    final low = warm ? 0xffaa4d32 : 0xff167464;
    final mid = warm ? 0xfff78a30 : 0xff23b271;
    final light = warm ? 0xffffce4d : 0xff87d647;
    final glint = warm ? 0xffffef95 : 0xffd5ec6b;
    if (cypress) {
      _oval(2, -154, 46, 129, ink);
      _oval(2, -156, 42, 123, low);
      _oval(-6, -179, 33, 96, mid);
      _oval(-11, -212, 21, 55, light);
      _oval(-16, -236, 7, 17, glint);
    } else {
      _oval(0, -153, 85, 93, ink);
      _oval(-56, -132, 47, 50, ink);
      _oval(60, -136, 42, 53, ink);
      _oval(0, -153, 81, 89, low);
      _oval(-56, -132, 43, 46, low);
      _oval(60, -136, 38, 49, low);
      _oval(-10, -167, 72, 74, mid);
      _oval(-61, -143, 36, 35, mid);
      _oval(47, -153, 41, 38, mid);
      _oval(-23, -192, 57, 46, light);
      _oval(-70, -155, 22, 25, light);
      _oval(27, -184, 33, 33, light);
      _oval(-36, -215, 19, 11, glint);
      _oval(-63, -195, 8, 7, glint);
      _oval(10, -131, 12, 8, light);
      _oval(28, -140, 6, 5, light);
    }
    c.restore();
  }

  void _lamp(int i) {
    _oval(177, 0, 16, 5, 0x60303d5b);
    _round(169, -31, 17, 32, 5, ink);
    _rect(173, -197, 9, 180, ink);
    _rect(174, -182, 2, 152, 0xff85bcd3);
    _poly(ink, [161, -218, 194, -218, 188, -191, 166, -191]);
    _poly(0xffffdf7b, [165, -215, 190, -215, 185, -195, 170, -195]);
    _poly(0xfffffbe0, [165, -215, 181, -215, 177, -195, 170, -195]);
    _round(158, -222, 39, 7, 3, ink);
    _poly(ink, [162, -221, 177, -235, 193, -221]);
    _oval(177, -234, 4, 4, ink);
    _round(181, -169, 48, 5, 2, ink);
    _poly(i.isEven ? 0xffed553c : 0xff2773cc, [
      185,
      -165,
      224,
      -165,
      224,
      -96,
      205,
      -108,
      185,
      -96,
    ]);
    _poly(ivory, [189, -138, 205, -147, 221, -138, 205, -129]);
    _poly(ivory, [
      195,
      -132,
      205,
      -126,
      215,
      -132,
      215,
      -124,
      205,
      -119,
      195,
      -124,
    ]);
  }

  void _bench() {
    c.save();
    c.translate(249, 0);
    _oval(-13, 0, 62, 7, 0x53304c53);
    for (var x in [-42.0, 31.0]) {
      _round(x, -62, 9, 63, 2, ink);
      _round(x + 9, -25, 7, 25, 2, ink);
    }
    for (var y in [-65.0, -48.0, -29.0]) {
      _round(-57, y, 114, 17, 4, ink);
      _round(-54, y + 2, 108, 11, 2, 0xffcc6234);
      _rect(-52, y + 2, 104, 4, 0xffffb54e);
    }
    c.restore();
  }

  void _directionSign(int index, int side) {
    const sites = [
      'دانشکدهٔ برق',
      'کتابخانه',
      'دانشکدهٔ کامپیوتر',
      'سلف مرکزی',
      'دانشکدهٔ ریاضی',
    ];
    _oval(238, 0, 27, 6, 0x55313e4e);
    _round(236, -102, 11, 104, 3, ink);
    _rect(239, -96, 3, 91, 0xff97c1d9);
    _round(164, -132, 153, 49, 7, ink);
    _round(167, -129, 147, 43, 5, ivory);
    _round(169, -127, 143, 39, 4, 0xff167481);
    _poly(ivory, [
      282,
      -111,
      294,
      -111,
      294,
      -117,
      305,
      -107,
      294,
      -97,
      294,
      -103,
      282,
      -103,
    ]);
    c.save();
    c.translate(225, -109);
    c.scale(side.toDouble(), 1);
    _sign(sites[index % sites.length], 0, 0, 99);
    c.restore();
  }

  void _shrubs(bool warm) {
    _oval(175, 0, 24, 5, 0x5030474a);
    _oval(177, -9, 16, 16, 0xff1a7264);
    _oval(164, -7, 11, 10, 0xff1a7264);
    _oval(176, -15, 14, 10, 0xff41b755);
    _oval(165, -11, 11, 6, 0xff93db43);
    _oval(173, -18, 4, 4, warm ? ivory : 0xffffb52e);
    _oval(187, -11, 4, 4, 0xffffcd4f);
  }

  void _gate() {
    c.save();
    c.translate(0, horizon + 1);
    // Narrow the road into the distance on the other side of the arch.
    _poly(0xff9ec9cb, [-10, -14, 10, -14, 36, 0, -36, 0]);
    _poly(0xff8795ac, [-5, -12, 5, -12, 34, 0, -34, 0]);
    _poly(0x56343359, [-18, -6, 18, -6, 34, 0, -34, 0]);
    // A terracotta clock tower above the campus's blue entrance sign.
    _rect(-13, -90, 26, 67, ink);
    _rect(-11, -88, 22, 63, 0xffdb7854);
    _rect(3, -88, 8, 63, 0xffffba67);
    for (var i = -1; i <= 1; i++) {
      _rect(i * 6 - 1.6, -71, 3.2, 25, 0xff803e42);
    }
    _rect(-1, -114, 2, 28, ink);
    _poly(0xffef593a, [.7, -113, 18, -110, 13, -106, 18, -102, .7, -102]);
    _round(-16, -96, 32, 28, 4, ink);
    _round(-14, -94, 28, 24, 3, 0xfffaac68);
    _rect(-18, -98, 36, 4, ink);
    _rect(-17, -98, 34, 2, ivory);
    _oval(0, -82, 11, 11, ink);
    _oval(0, -82, 9, 9, ivory);
    _round(-.85, -89, 1.7, 8, 1, ink);
    _poly(ink, [-.6, -81, 0, -83, 5, -80, 4, -78.5]);
    for (final side in [-1.0, 1.0]) {
      c.save();
      c.scale(side, 1);
      _rect(50, -28, 35, 29, 0xffb56355);
      _rect(50, -29, 36, 4, 0xffffd583);
      _poly(ink, [32, 1, 33, -29, 16, -44, 22, -49, 54, -38, 58, 1]);
      _poly(0xffc27655, [35, 0, 36, -32, 23, -42, 49, -36, 54, 0]);
      _poly(0xffffd190, [40, 0, 43, -35, 49, -35, 54, 0]);
      _poly(ivory, [47, -4, 45, -36, 48, -36, 51, -4]);
      _rect(34, -4, 22, 4, ink);
      c.restore();
    }
    _round(-55, -49, 110, 23, 4, ink);
    _round(-53, -47, 106, 19, 3, 0xff285396);
    _round(-57, -51, 114, 4, 1.5, ink);
    _round(-56, -51, 112, 2, 1, ivory);
    _sign('دانشگاه صنعتی شریف', 0, -38, 91);
    c.restore();
  }
}
