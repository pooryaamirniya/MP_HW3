import 'dart:ui';

enum Prop {
  cone,
  barrier,
  bin,
  arch,
  notes,
  book,
  coffee,
  phone,
  laptop,
  card,
  shield,
  magnet,
  star,
  doubleScore,
  dash,
  coin,
  heart,
  trophy,
}

// Keep the vector commands at design resolution. The same small set of
// pictures is replayed at every depth on the road and at HUD scale.
final _pictures = <Prop, Picture>{};

/// Draws a prop in a 100-unit wide space with its base at (0, 0).
/// Pickups and interface symbols are centred on (0, -45).
void paintProp(Canvas canvas, Prop prop) {
  canvas.drawPicture(
    _pictures.putIfAbsent(prop, () {
      final recorder = PictureRecorder();
      _Art(Canvas(recorder)).draw(prop);
      return recorder.endRecording();
    }),
  );
}

const _ink = 0x19254c;
const _white = 0xfffef3;
const _red = 0xff4146;
const _coral = 0xff7926;
const _gold = 0xffc124;
const _yellow = 0xffeb62;
const _amber = 0xe8750c;
const _ice = 0xd1edff;
const _steel = 0x8298bf;

class _Art {
  _Art(this.canvas);
  final Canvas canvas;

  void draw(Prop prop) {
    switch (prop) {
      case Prop.cone:
        _cone();
      case Prop.barrier:
      case Prop.arch:
        _barricade(overhead: prop == Prop.arch);
      case Prop.bin:
        _bin();
      case Prop.notes:
        _notes();
      case Prop.book:
        _book();
      case Prop.coffee:
        _coffee();
      case Prop.phone:
        _phone();
      case Prop.laptop:
        _laptop();
      case Prop.card:
        _idCard();
      case Prop.shield:
        _shield();
      case Prop.magnet:
        _magnet();
      case Prop.star:
        _star();
      case Prop.doubleScore:
        _multiplier();
      case Prop.dash:
        _dash();
      case Prop.coin:
        _coin();
      case Prop.heart:
        _heart();
      case Prop.trophy:
        _trophy();
    }
  }

  Color _color(int rgb) => Color(0xff000000 | rgb);

  void _fill(Path path, int rgb, [double outline = 0]) {
    canvas.drawPath(path, Paint()..color = _color(rgb));
    if (outline > 0) _stroke(path, _ink, outline);
  }

  void _stroke(Path path, int rgb, double width) {
    canvas.drawPath(
      path,
      Paint()
        ..color = _color(rgb)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = width,
    );
  }

  Path _box(double x, double y, double w, double h, double radius) => Path()
    ..addRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, w, h),
        Radius.circular(radius),
      ),
    );

  Path _oval(double x, double y, double rx, double ry) => Path()
    ..addOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
    );

  Path _polygon(List<double> points) {
    final path = Path()..moveTo(points[0], points[1]);
    for (var i = 2; i < points.length; i += 2) {
      path.lineTo(points[i], points[i + 1]);
    }
    return path..close();
  }

  void _line(
    double x1,
    double y1,
    double x2,
    double y2,
    int rgb,
    double width,
  ) {
    _stroke(
      Path()
        ..moveTo(x1, y1)
        ..lineTo(x2, y2),
      rgb,
      width,
    );
  }

  void _tilt(double radians) {
    canvas.translate(0, -45);
    canvas.rotate(radians);
    canvas.translate(0, 45);
  }

  void _cone() {
    // Bevelled, weighted base.
    final base = _polygon([
      -47,
      -14,
      -36,
      -25,
      36,
      -25,
      47,
      -14,
      47,
      -3,
      -47,
      -3,
    ]);
    _fill(base, 0xd33724);
    _fill(_polygon([-47, -14, -36, -25, 36, -25, 47, -14]), _coral);
    _line(-42, -13, 41, -13, 0xffbb39, 3);
    _stroke(base, _ink, 5);
    final cone = Path()
      ..moveTo(-33, -21)
      ..lineTo(-7, -84)
      ..quadraticBezierTo(0, -89, 7, -84)
      ..lineTo(33, -21)
      ..quadraticBezierTo(0, -12, -33, -21)
      ..close();
    _fill(cone, _coral);
    canvas.save();
    canvas.clipPath(cone);
    for (final y in [-68.0, -44.0]) {
      _fill(
        Path()
          ..moveTo(-32, y)
          ..quadraticBezierTo(0, y + 6, 32, y)
          ..lineTo(32, y + 12)
          ..quadraticBezierTo(0, y + 19, -32, y + 12)
          ..close(),
        _white,
      );
    }
    canvas.drawPath(
      _polygon([3, -87, 38, -17, 12, -16]),
      Paint()..color = const Color(0x413e1743),
    );
    _line(-3, -79, -21, -28, 0xffdb76, 4);
    canvas.restore();
    _stroke(cone, _ink, 5);
  }

  void _barricade({required bool overhead}) {
    final top = overhead ? -105.0 : -57.0;
    final height = overhead ? 38.0 : 32.0;
    final leg = overhead ? 40.0 : 31.0;
    for (final x in [-leg, leg]) {
      _fill(_box(x - 5, top + 8, 10, -top - 14, 2), _steel, 4);
      _line(x - 1, top + height + 6, x - 1, -10, _ice, 3);
      _fill(_box(x - 8, -10, 16, 8, 2), 0x455b80, 4);
      _line(x - 5, -8, x + 4, -8, _steel, 2);
    }
    final plank = _box(-47, top, 94, height, 5);
    _fill(plank, _white);
    canvas.save();
    canvas.clipPath(plank);
    canvas.translate(0, top);
    for (double x = -67; x < 53; x += 30) {
      _fill(_polygon([x, 0, x + 16, 0, x - 3, height, x - 19, height]), _red);
    }
    canvas.drawRect(
      Rect.fromLTWH(-47, height - 7, 94, 7),
      Paint()..color = const Color(0x50211d50),
    );
    canvas.drawRect(
      const Rect.fromLTWH(-47, 0, 94, 5),
      Paint()..color = const Color(0x77ffffff),
    );
    canvas.restore();
    _stroke(plank, _ink, 5);
    if (overhead) {
      _fill(_box(-20, top, 40, height, 5), _gold, 4);
      _fill(
        _polygon([-5, -99, 5, -99, 5, -87, 13, -87, 0, -74, -13, -87, -5, -87]),
        _ink,
      );
    }
    for (final x in [-39.0, 39.0]) {
      _fill(_oval(x, top + height / 2, 3, 3), _ice, 2);
    }
  }

  void _bin() {
    for (final x in [-23.0, 23.0]) {
      _fill(_box(x - 7, -23, 14, 21, 5), 0x445076, 4);
    }
    final body = _polygon([-39, -84, 39, -84, 30, -13, -30, -13]);
    _fill(body, 0x17c995);
    _fill(
      _polygon([26, -84, 39, -84, 30, -13, -30, -13, -31, -21, 18, -21]),
      0x007e77,
    );
    _line(-30, -76, -24, -27, 0x7dffcc, 5);
    _stroke(body, _ink, 5);
    _fill(_box(-14, -107, 28, 12, 4), _steel, 4);
    _fill(_box(-39, -99, 78, 16, 5), 0x5dedb1, 5);
    _fill(_box(-44, -90, 88, 12, 4), 0x08a883, 5);
    _line(-35, -87, 20, -87, 0x89ffcf, 3);
    // Three chasing arrows on the front of the recycling bin.
    canvas.translate(-1, -50);
    for (var i = 0; i < 3; i++) {
      _fill(
        _polygon([
          -14,
          -5,
          -4,
          -22,
          4,
          -22,
          11,
          -10,
          16,
          -13,
          13,
          1,
          -1,
          -3,
          4,
          -6,
          0,
          -13,
          -6,
          -2,
        ]),
        _white,
      );
      canvas.rotate(2.0943951);
    }
  }

  void _notes() {
    _tilt(0.13);
    _fill(_box(-30, -80, 64, 76, 5), 0x72a9ee, 4);
    _tilt(-0.31);
    final page = _polygon([-32, -83, 12, -83, 32, -63, 32, -7, -32, -7]);
    _fill(page, _white, 5);
    _fill(_polygon([12, -83, 12, -63, 32, -63]), _ice, 4);
    _line(-21, -70, -21, -16, 0xff7c7d, 3);
    for (double y = -54; y < -16; y += 12) {
      _line(-12, y, y == -18 ? 6 : 21, y, 0x4c7edd, 4);
    }
    _line(-11, -68, 2, -68, _ink, 5);
  }

  void _book() {
    _tilt(-0.16);
    _fill(_box(-35, -84, 70, 78, 9), 0xa52b55, 5);
    _fill(_box(-28, -28, 61, 17, 6), _white, 3);
    _line(-21, -18, 28, -18, 0xb4bbdb, 2);
    _fill(_box(-35, -84, 70, 59, 6), _red, 5);
    _line(-22, -81, -22, -28, 0xb12e59, 5);
    _line(-28, -77, -28, -33, 0xff9f73, 4);
    _line(-14, -78, 27, -78, 0xff9870, 3);
    _fill(_box(-12, -63, 37, 14, 2), _yellow, 3);
    _line(-4, -42, 17, -42, 0xffd275, 3);
    _fill(_polygon([8, -24, 23, -24, 23, -3, 15, -9, 8, -3]), 0x00d7d1, 3);
  }

  void _coffee() {
    _tilt(0.12);
    final cup = _polygon([-32, -70, 32, -70, 23, -7, -23, -7]);
    _fill(cup, _white);
    _fill(
      _polygon([20, -70, 32, -70, 23, -7, -23, -7, -24, -14, 13, -14]),
      _ice,
    );
    _fill(_polygon([-30, -57, 30, -57, 26, -24, -26, -24]), 0xa9623c);
    _fill(_polygon([18, -57, 30, -57, 26, -24, 14, -24]), 0x703242);
    _stroke(cup, _ink, 5);
    _fill(_box(-30, -84, 60, 15, 5), 0x626084, 5);
    _fill(_box(-38, -76, 76, 12, 4), 0x393650, 5);
    _line(-30, -73, -12, -73, 0x9996b6, 3);
    _fill(_oval(0, -41, 18, 18), _yellow, 3);
    canvas.translate(0, -41);
    canvas.rotate(0.6);
    _fill(_oval(0, 0, 9, 13), 0x66323a);
    _stroke(
      Path()
        ..moveTo(1, -13)
        ..cubicTo(-8, -3, 9, 4, -1, 13),
      _gold,
      3,
    );
  }

  void _phone() {
    _tilt(0.22);
    _fill(_box(-26, -86, 52, 82, 9), 0x525184, 5);
    _fill(_box(-20, -79, 40, 61, 5), 0x3773f7, 3);
    _fill(
      _polygon([-18, -73, -15, -77, 14, -77, 18, -74, 18, -56, -18, -29]),
      0x04daf9,
    );
    _fill(_polygon([-18, -46, -18, -60, 6, -77, 16, -76, 18, -73]), 0x99f8ff);
    _line(-7, -77, 7, -77, _ink, 5);
    _line(-5, -11, 5, -11, _white, 3);
  }

  void _laptop() {
    _fill(_box(-38, -80, 76, 57, 6), 0x939bcc, 5);
    _fill(_box(-31, -73, 62, 43, 3), 0x6034cd, 3);
    _fill(_polygon([-29, -69, -27, -71, 28, -71, 29, -54, -29, -38]), 0x9a60fa);
    _line(-23, -62, -17, -66, 0xe7beff, 4);
    _fill(
      _polygon([1, -68, 12, -68, 4, -55, 13, -55, -6, -34, -2, -48, -12, -48]),
      _yellow,
      2,
    );
    final keyboard = _polygon([
      -38,
      -24,
      38,
      -24,
      47,
      -15,
      47,
      -9,
      -47,
      -9,
      -47,
      -15,
    ]);
    _fill(keyboard, _ice);
    _line(-43, -13, 43, -13, _steel, 4);
    _line(-9, -20, 9, -20, _ink, 4);
    _stroke(keyboard, _ink, 5);
  }

  void _idCard() {
    _tilt(-0.17);
    _fill(_polygon([-25, -84, -11, -84, 8, -57, -8, -57]), 0x3157d4, 4);
    _fill(_polygon([25, -84, 11, -84, -8, -57, 8, -57]), 0x44ccff, 4);
    _fill(_box(-40, -63, 80, 54, 7), _gold, 5);
    _fill(_box(-35, -49, 70, 34, 4), _white);
    _fill(_box(-10, -69, 20, 12, 3), _ice, 4);
    _fill(_oval(-18, -37, 8, 8), 0x3157d4);
    _fill(
      Path()
        ..moveTo(-32, -19)
        ..quadraticBezierTo(-18, -40, -4, -19)
        ..close(),
      0x3157d4,
    );
    _line(4, -40, 26, -40, _ink, 4);
    _line(4, -32, 20, -32, _steel, 3);
    for (final x in [5.0, 11.0, 15.0, 21.0, 26.0]) {
      _line(x, -25, x, -21, _ink, 2);
    }
  }

  void _shield() {
    final shield = Path()
      ..moveTo(0, -87)
      ..quadraticBezierTo(18, -76, 39, -74)
      ..quadraticBezierTo(42, -22, 0, -3)
      ..quadraticBezierTo(-42, -22, -39, -74)
      ..quadraticBezierTo(-18, -76, 0, -87)
      ..close();
    _fill(shield, _white, 5);
    _fill(
      Path()
        ..moveTo(0, -79)
        ..quadraticBezierTo(19, -69, 31, -68)
        ..quadraticBezierTo(32, -29, 0, -12)
        ..quadraticBezierTo(-32, -29, -31, -68)
        ..quadraticBezierTo(-19, -69, 0, -79)
        ..close(),
      0x2271e8,
    );
    _fill(
      Path()
        ..moveTo(0, -79)
        ..lineTo(0, -12)
        ..quadraticBezierTo(-32, -29, -31, -68)
        ..quadraticBezierTo(-19, -69, 0, -79)
        ..close(),
      0x04defa,
    );
    _stroke(
      Path()
        ..moveTo(-25, -60)
        ..quadraticBezierTo(-25, -53, -22, -47),
      0xc7fffb,
      4,
    );
    _stroke(
      Path()
        ..moveTo(-13, -47)
        ..lineTo(-3, -37)
        ..lineTo(16, -58),
      _white,
      8,
    );
  }

  void _magnet() {
    _tilt(-0.4);
    final body = Path()
      ..moveTo(-34, -79)
      ..lineTo(-34, -39)
      ..cubicTo(-34, 4, 34, 4, 34, -39)
      ..lineTo(34, -79)
      ..lineTo(12, -79)
      ..lineTo(12, -39)
      ..cubicTo(12, -23, -12, -23, -12, -39)
      ..lineTo(-12, -79)
      ..close();
    _fill(body, _red, 5);
    _stroke(
      Path()
        ..moveTo(-28, -53)
        ..lineTo(-28, -39)
        ..quadraticBezierTo(-28, -27, -19, -20),
      0xffb49e,
      5,
    );
    _stroke(
      Path()
        ..moveTo(28, -52)
        ..lineTo(28, -39)
        ..quadraticBezierTo(28, -19, 8, -14),
      0xbb2553,
      5,
    );
    for (final x in [-34.0, 12.0]) {
      _fill(_box(x, -79, 22, 18, 2), _ice, 4);
      _line(x + 6, -74, x + 6, -67, _white, 5);
    }
  }

  void _dash() {
    _line(-42, -55, -12, -55, _ink, 11);
    _line(-42, -55, -12, -55, 0xff70bc, 5);
    _line(-47, -38, -17, -38, _ink, 11);
    _line(-47, -38, -17, -38, 0xff70bc, 5);
    final bolt = _polygon([
      4,
      -86,
      43,
      -86,
      15,
      -53,
      41,
      -53,
      -18,
      -4,
      -5,
      -38,
      -29,
      -38,
    ]);
    _fill(bolt, 0x7d4be6, 8);
    _fill(_polygon([4, -86, 43, -86, -29, -38]), 0xd989ff);
    _fill(_polygon([-18, -4, 41, -53, 7, -46]), 0xff79be);
    _stroke(bolt, _white, 3);
    _line(7, -78, 20, -78, _white, 4);
  }

  void _star() {
    _tilt(0.08);
    final star = _polygon([
      0,
      -87,
      14,
      -61,
      44,
      -56,
      22,
      -34,
      27,
      -5,
      0,
      -18,
      -27,
      -5,
      -22,
      -34,
      -44,
      -56,
      -14,
      -61,
    ]);
    _fill(star, _gold);
    _fill(
      _polygon([0, -87, 14, -61, 44, -56, -22, -34, -44, -56, -14, -61]),
      _yellow,
    );
    _fill(
      _polygon([-26, -13, 0, -28, 25, -15, 27, -5, 0, -18, -27, -5]),
      _amber,
    );
    _stroke(star, _ink, 5);
    _stroke(
      Path()
        ..moveTo(-25, -52)
        ..lineTo(-10, -55)
        ..lineTo(-3, -69),
      _white,
      5,
    );
  }

  void _multiplier() {
    _fill(_oval(0, -45, 42, 42), 0xc040f9, 5);
    _fill(_oval(0, -43, 36, 36), 0x7131dc);
    _stroke(
      Path()
        ..moveTo(-31, -66)
        ..quadraticBezierTo(-20, -81, -5, -81),
      0xf3b5ff,
      5,
    );
    _tilt(-0.14);
    final times = Path()
      ..moveTo(-27, -51)
      ..lineTo(-11, -35)
      ..moveTo(-27, -35)
      ..lineTo(-11, -51);
    final two = Path()
      ..moveTo(0, -55)
      ..cubicTo(1, -71, 30, -71, 24, -51)
      ..quadraticBezierTo(22, -45, 0, -27)
      ..lineTo(25, -27);
    _stroke(times, _ink, 13);
    _stroke(two, _ink, 16);
    _stroke(times, _white, 7);
    _stroke(two, _yellow, 10);
  }

  void _coin() {
    _fill(_oval(0, -45, 42, 42), _amber, 5);
    _fill(_oval(0, -49, 39, 36), _yellow);
    _fill(_oval(0, -48, 29, 27), 0xffad00, 4);
    _fill(_oval(0, -44, 27, 22), _gold);
    _fill(_polygon([0, -67, 13, -48, 0, -29, -13, -48]), _yellow, 3);
    _line(-30, -64, -21, -73, _white, 5);
  }

  void _heart() {
    final heart = Path()
      ..moveTo(0, -8)
      ..cubicTo(-21, -24, -45, -36, -45, -59)
      ..cubicTo(-45, -83, -15, -93, 0, -70)
      ..cubicTo(15, -93, 45, -83, 45, -59)
      ..cubicTo(45, -36, 21, -24, 0, -8)
      ..close();
    _fill(heart, _red);
    _fill(
      Path()
        ..moveTo(-43, -49)
        ..quadraticBezierTo(-32, -33, 0, -21)
        ..quadraticBezierTo(44, -40, 42, -71)
        ..cubicTo(55, -46, 24, -26, 0, -8)
        ..quadraticBezierTo(-39, -35, -43, -49)
        ..close(),
      0xc51f52,
    );
    _stroke(heart, _ink, 5);
    _stroke(
      Path()
        ..moveTo(-33, -56)
        ..quadraticBezierTo(-33, -70, -21, -70),
      0xffdbc6,
      7,
    );
  }

  void _trophy() {
    final handles = Path()
      ..moveTo(-23, -73)
      ..lineTo(-42, -73)
      ..quadraticBezierTo(-42, -42, -16, -42)
      ..moveTo(23, -73)
      ..lineTo(42, -73)
      ..quadraticBezierTo(42, -42, 16, -42);
    _stroke(handles, _ink, 13);
    _stroke(handles, _gold, 5);
    _fill(_box(-7, -38, 14, 25, 4), _amber, 4);
    _fill(_box(-22, -18, 44, 13, 3), _gold, 5);
    final cup = Path()
      ..moveTo(-29, -84)
      ..lineTo(29, -84)
      ..cubicTo(29, -11, -29, -11, -29, -84)
      ..close();
    _fill(cup, _gold);
    _fill(
      Path()
        ..moveTo(22, -84)
        ..quadraticBezierTo(18, -38, -9, -31)
        ..quadraticBezierTo(29, -21, 29, -84)
        ..close(),
      _amber,
    );
    _stroke(cup, _ink, 5);
    _line(-25, -78, 24, -78, _yellow, 5);
    _line(-19, -70, -17, -56, _white, 5);
    _fill(_polygon([0, -70, 9, -57, 0, -44, -9, -57]), _yellow, 3);
  }
}
