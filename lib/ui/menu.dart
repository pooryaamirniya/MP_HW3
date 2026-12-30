import 'dart:math';

import 'package:flutter/material.dart';

import '../game/art/campus.dart';
import '../game/art/people.dart';
import '../game/art/props.dart';
import '../models/profile.dart';
import 'logo.dart';
import 'panels.dart';
import 'style.dart';

enum _Panel { shop, rank, guide }

class Menu extends StatefulWidget {
  const Menu({required this.profile, required this.start, super.key});
  final Profile profile;
  final VoidCallback start;
  @override
  State<Menu> createState() => _MenuState();
}

class _MenuState extends State<Menu> with SingleTickerProviderStateMixin {
  late final _animation = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 3),
  )..repeat();
  final _art = CampusArt();
  _Panel? panel;

  void showPanel(_Panel? value) {
    setState(() => panel = value);
    if (value == null) {
      _animation.repeat();
    } else {
      _animation.stop();
    }
  }

  @override
  void dispose() {
    _animation.dispose();
    _art.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    void close() => showPanel(null);
    return PopScope(
      canPop: panel == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) close();
      },
      child: ListenableBuilder(
        listenable: profile,
        builder: (_, _) => Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: CustomPaint(painter: _Background(_art))),
            RepaintBoundary(
              child: CustomPaint(
                painter: _Hero(profile.runner, profile.chaser, _animation),
              ),
            ),
            SafeArea(
              child: LayoutBuilder(
                builder: (_, box) {
                  final h = box.maxHeight, w = box.maxWidth;
                  final u = min(w, h * .55);
                  return Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: h * .012,
                        width: min(w * .93, 480),
                        height: min(h * .074, 54),
                        child: Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            Expanded(
                              flex: 2,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Counter(Prop.coin, '${profile.coins}'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              flex: 3,
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Counter(
                                  Prop.trophy,
                                  '${profile.best}',
                                  label: 'رکورد',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GameButton(
                              height: 50,
                              width: 50,
                              radius: 20,
                              color: paper,
                              hint: 'صدا',
                              onTap: profile.toggleSound,
                              child: Icon(
                                profile.sound
                                    ? Icons.volume_up_rounded
                                    : Icons.volume_off_rounded,
                                color: ink,
                                size: 28,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: h * .091,
                        width: w * .92,
                        height: h * .181,
                        child: const CustomPaint(painter: RushLogo()),
                      ),
                      Positioned(
                        top: h * .656,
                        width: min(w * .74, u * .81),
                        height: min(h * .103, 90),
                        child: GameButton(
                          key: const Key('play'),
                          radius: 27,
                          onTap: widget.start,
                          child: GameLabel(
                            'شروع بازی',
                            icon: Icons.play_arrow_rounded,
                            size: min(33, u * .085),
                          ),
                        ),
                      ),
                      Positioned(
                        top: h * .793,
                        width: min(w * .89, 440),
                        height: min(h * .104, 86),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _nav(
                              'فروشگاه',
                              Icons.groups_rounded,
                              mint,
                              _Panel.shop,
                            ),
                            const SizedBox(width: 10),
                            _nav(
                              'رکوردها',
                              Icons.emoji_events_rounded,
                              cyan,
                              _Panel.rank,
                            ),
                            const SizedBox(width: 10),
                            _nav(
                              'راهنما',
                              Icons.menu_book_rounded,
                              paper,
                              _Panel.guide,
                            ),
                          ],
                        ),
                      ),
                      Positioned(
                        top: h * .926,
                        width: w * .91,
                        height: h * .044,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (final tip in [
                                (Icons.swap_horiz_rounded, 'تغییر لاین'),
                                (Icons.north_rounded, 'پرش'),
                                (Icons.south_rounded, 'سر خوردن'),
                              ]) ...[
                                Icon(tip.$1, color: yellow, size: 23),
                                const SizedBox(width: 4),
                                Text(tip.$2, style: type(15, Colors.white)),
                                const SizedBox(width: 12),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            if (panel != null)
              switch (panel!) {
                _Panel.shop => shopPanel(profile, close),
                _Panel.rank => rankPanel(profile, close),
                _Panel.guide => guidePanel(close),
              },
          ],
        ),
      ),
    );
  }

  Widget _nav(String name, IconData icon, Color color, _Panel value) =>
      Expanded(
        child: GameButton(
          color: color,
          onTap: () => showPanel(value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: ink, size: 32),
              Text(name, style: type(17)),
            ],
          ),
        ),
      );
}

class _Background extends CustomPainter {
  const _Background(this.art);
  final CampusArt art;
  @override
  void paint(Canvas canvas, Size size) {
    art.paint(canvas, size, 0);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x0016234b), Color(0x4016234b), Color(0xff111c43)],
          stops: [.49, .68, .99],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(_Background oldDelegate) => false;
}

class _Hero extends CustomPainter {
  _Hero(this.runner, this.chaser, this.animation) : super(repaint: animation);
  final int runner, chaser;
  final Animation<double> animation;
  @override
  void paint(Canvas c, Size size) {
    final w = size.width,
        h = size.height,
        u = min(w, h * .55),
        time = animation.value * 2 * pi;
    c.translate(w * .5, h * .635);
    void person(int skin, double width, double phase) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset.zero,
          width: width * .76,
          height: width * .14,
        ),
        Paint()..color = const Color(0x61161c43),
      );
      c.save();
      c.scale(width * .01);
      paintPerson(c, skin: skin, front: true, phase: phase);
      c.restore();
    }

    c.save();
    c.translate(u * .167, -h * .147);
    person(chaser, u * .259, 3 * time + 4);
    c.restore();
    for (final item in [
      (Prop.book, -.313, -.242, -.34, .138),
      (Prop.coin, .31, -.129, .28, .118),
      (Prop.coin, -.245, -.04, -.23, .085),
    ]) {
      c.save();
      c.translate(
        item.$2 * u,
        item.$3 * u + u * .012 * sin(time + item.$2 * 9),
      );
      c.rotate(item.$4 + sin(time) * .1);
      c.scale(item.$5 * u * .01);
      c.translate(0, 45);
      paintProp(c, item.$1);
      c.restore();
    }
    c.translate(-u * .046, 0);
    person(runner, u * .55, 3 * time + 1);
  }

  @override
  bool shouldRepaint(_Hero oldDelegate) =>
      runner != oldDelegate.runner || chaser != oldDelegate.chaser;
}
