import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'style.dart';

class RushLogo extends CustomPainter {
  const RushLogo();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    final s = min(size.width / 320, size.height / 149);
    canvas.scale(s);
    canvas.rotate(-.07);
    canvas.skew(-.16, 0);
    for (final side in [-1, 1]) {
      canvas.save();
      canvas.scale(side.toDouble(), 1);
      for (var i = 0; i < 3; i++) {
        final y = 11.0 + 15 * i;
        canvas.drawPath(
          Path()
            ..moveTo(85, y)
            ..lineTo(156 - i * 12, y)
            ..lineTo(90, y + 11)
            ..close(),
          Paint()
            ..color = ink
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 5,
        );
        canvas.drawPath(
          Path()
            ..moveTo(85, y)
            ..lineTo(156 - i * 12, y)
            ..lineTo(90, y + 11)
            ..close(),
          Paint()..color = i == 1 ? Colors.white : yellow,
        );
      }
      canvas.restore();
    }

    void word(String word, double width, double height, double y, Paint brush) {
      final painter = TextPainter(
        textDirection: TextDirection.ltr,
        text: TextSpan(
          text: word,
          style: TextStyle(
            fontFamily: 'Lilita',
            foreground: brush,
            fontSize: 100,
            height: 1,
            letterSpacing: 1,
          ),
        ),
      )..layout();
      canvas.save();
      canvas.translate(-width / 2, y - height / 2);
      canvas.scale(width / painter.width, height / painter.height);
      painter.paint(canvas, Offset.zero);
      canvas.restore();
      painter.dispose();
    }

    void title(
      String text,
      double w,
      double h,
      double y,
      List<Color> colors,
      Color bevel,
    ) {
      for (final offset in [8, 0]) {
        word(
          text,
          w,
          h,
          y + offset,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 16
            ..color = ink,
        );
        word(text, w, h, y + offset, Paint()..color = ink);
      }
      word(text, w, h, y + 5, Paint()..color = bevel);
      word(
        text,
        w,
        h,
        y,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 12),
            const Offset(0, 85),
            colors,
          ),
      );
    }

    title('SHARIF', 221, 72, -37, [
      Colors.white,
      const Color(0xffe6faff),
    ], const Color(0xff70bcf8));
    title('RUSH', 223, 94, 23, [
      const Color(0xffffed60),
      const Color(0xffffac0b),
    ], const Color(0xffff6618));
    for (final p in [
      const Offset(-131, -30),
      const Offset(125, -45),
      const Offset(139, -25),
    ]) {
      final r = p.dx == 139 ? 6.0 : 11.0;
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - r)
          ..lineTo(p.dx + r * .3, p.dy - 2)
          ..lineTo(p.dx + r, p.dy)
          ..lineTo(p.dx + r * .3, p.dy + 2)
          ..lineTo(p.dx, p.dy + r)
          ..lineTo(p.dx - r * .3, p.dy + 2)
          ..lineTo(p.dx - r, p.dy)
          ..lineTo(p.dx - r * .3, p.dy - 2)
          ..close(),
        Paint()..color = Colors.white,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(RushLogo oldDelegate) => false;
}
