import 'package:flutter/material.dart';

import '../game/art/props.dart';

const ink = Color(0xff16234b);
const paper = Color(0xfffff8e6);
const yellow = Color(0xffffcd30);
const cyan = Color(0xff48ddfc);
const mint = Color(0xff47efae);
const red = Color(0xffff5968);
const muted = Color(0xff536185);

TextStyle type(double size, [Color color = ink, double weight = 850]) =>
    TextStyle(
      fontFamily: 'Vazir',
      fontVariations: [FontVariation('wght', weight)],
      height: 1.35,
      fontSize: size,
      color: color,
    );
TextStyle number(double size, [Color color = Colors.white]) =>
    TextStyle(fontFamily: 'Lilita', height: 1.08, fontSize: size, color: color);

class Emblem extends StatelessWidget {
  const Emblem(this.prop, {this.size = 30, super.key});
  final Prop prop;
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _Symbol(prop));
}

class _Symbol extends CustomPainter {
  _Symbol(this.prop);
  final Prop prop;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.translate(size.width * .5, size.height * .95);
    canvas.scale(size.width * .01);
    paintProp(canvas, prop);
  }

  @override
  bool shouldRepaint(_Symbol oldDelegate) => oldDelegate.prop != prop;
}

class GameButton extends StatefulWidget {
  const GameButton({
    required this.child,
    required this.onTap,
    this.color = yellow,
    this.height = 58,
    this.radius = 19,
    this.width,
    this.hint,
    super.key,
  });
  final Widget child;
  final Color color;
  final VoidCallback? onTap;
  final double height, radius;
  final double? width;
  final String? hint;
  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool down = false;
  void press(bool value) {
    if (mounted && widget.onTap != null && down != value) {
      setState(() => down = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.onTap == null ? const Color(0xffbdc8da) : widget.color;
    final depth = widget.height * .095;
    return Semantics(
      button: true,
      label: widget.hint,
      enabled: widget.onTap != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => press(true),
        onTapCancel: () => press(false),
        onTapUp: (_) => press(false),
        onTap: widget.onTap,
        child: SizedBox(
          height: widget.height,
          width: widget.width,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 70),
            margin: EdgeInsets.only(
              top: down ? depth : 0,
              bottom: down ? 0 : depth,
            ),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              border: Border.all(width: 3, color: ink),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(color, Colors.white, .38)!,
                  color,
                  Color.lerp(color, Colors.orange, color == yellow ? .24 : 0)!,
                ],
              ),
              boxShadow: [
                if (!down) BoxShadow(color: ink, offset: Offset(0, depth)),
                BoxShadow(
                  color: const Color(0x29121a43),
                  offset: Offset(0, depth + 3),
                  blurRadius: 4,
                ),
              ],
            ),
            alignment: Alignment.center,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FittedBox(fit: BoxFit.scaleDown, child: widget.child),
            ),
          ),
        ),
      ),
    );
  }
}

class GameLabel extends StatelessWidget {
  const GameLabel(this.text, {this.icon, this.size = 21, super.key});
  final String text;
  final IconData? icon;
  final double size;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[
        Icon(icon, color: ink, size: size * 1.35),
        const SizedBox(width: 6),
      ],
      Text(text, style: type(size, ink, 950)),
    ],
  );
}

class Counter extends StatelessWidget {
  const Counter(this.prop, this.value, {this.label, super.key});
  final Prop prop;
  final String value;
  final String? label;
  @override
  Widget build(BuildContext context) => Container(
    height: 44,
    decoration: BoxDecoration(
      color: ink,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xceffffff), width: 2),
      boxShadow: const [
        BoxShadow(color: Color(0x5516234b), offset: Offset(0, 3)),
      ],
    ),
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          Emblem(prop, size: 31),
          const SizedBox(width: 4),
          Text(value, style: number(23)),
          if (label != null) ...[
            const SizedBox(width: 6),
            Text(label!, style: type(13, const Color(0xffc4e6ff))),
          ],
          const SizedBox(width: 5),
        ],
      ),
    ),
  );
}

class Sheet extends StatelessWidget {
  const Sheet({
    required this.title,
    required this.children,
    this.close,
    this.symbol,
    super.key,
  });
  final String title;
  final List<Widget> children;
  final VoidCallback? close;
  final Prop? symbol;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xab0a1234),
    child: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(18),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: .92, end: 1),
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutBack,
            builder: (_, v, child) => Transform.scale(scale: v, child: child),
            child: Container(
              constraints: const BoxConstraints(maxWidth: 405),
              padding: const EdgeInsets.fromLTRB(17, 14, 17, 20),
              decoration: BoxDecoration(
                color: paper,
                borderRadius: BorderRadius.circular(32),
                border: Border.all(color: ink, width: 4),
                boxShadow: const [BoxShadow(offset: Offset(0, 7), color: ink)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (symbol != null) ...[
                        Emblem(symbol!, size: 43),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: close == null
                              ? Alignment.center
                              : Alignment.centerRight,
                          child: Text(title, style: type(29, ink, 950)),
                        ),
                      ),
                      if (close != null)
                        GameButton(
                          height: 46,
                          width: 46,
                          radius: 16,
                          color: red,
                          onTap: close,
                          hint: 'بستن',
                          child: const Icon(
                            Icons.close_rounded,
                            color: ink,
                            size: 28,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
