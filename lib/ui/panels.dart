import 'package:flutter/material.dart';

import '../game/art/people.dart';
import '../game/art/props.dart';
import '../game/systems/course.dart';
import '../game/systems/run.dart' show Run, missions;
import '../models/profile.dart';
import 'style.dart';

Widget shopPanel(Profile profile, VoidCallback close) => Sheet(
  title: 'فروشگاه شخصیت‌ها',
  close: close,
  children: [
    Row(
      children: [
        Expanded(child: Text('موجودی', style: type(17, muted))),
        Flexible(child: Counter(Prop.coin, '${profile.coins}')),
      ],
    ),
    const SizedBox(height: 12),
    _Tabs(
      labels: const ['دونده', 'تعقیب‌کننده'],
      page: (tab) => Column(
        children: [
          for (int id = 3 * tab; id < 3 * tab + 3; id++) ...[
            if (id > 3 * tab) const SizedBox(height: 10),
            _character(profile, id),
          ],
        ],
      ),
    ),
  ],
);

Widget _character(Profile profile, int id) {
  final person = cast[id];
  final selected = profile.runner == id || profile.chaser == id;
  final owned = profile.owned.contains(id);
  final affordable = profile.coins >= person.price;
  final action = owned
      ? 'انتخاب'
      : affordable
      ? 'خرید و انتخاب'
      : 'سکه کم داری';
  return AnimatedContainer(
    duration: const Duration(milliseconds: 170),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: selected ? const Color(0xffccfae7) : Colors.white,
      border: Border.all(
        color: selected ? ink : const Color(0xffdfdcca),
        width: 2,
      ),
    ),
    child: Row(
      children: [
        CustomPaint(
          size: const Size(75, 96),
          painter: _Portrait(id, profile.outfits[id]),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(person.name, style: type(18, ink, 950)),
              ),
              Text(person.description, style: type(13, muted, 700)),
              const SizedBox(height: 5),
              if (selected)
                _wardrobe(profile, id)
              else
                GameButton(
                  height: 46,
                  radius: 14,
                  color: owned ? cyan : yellow,
                  onTap: owned || affordable ? () => profile.equip(id) : null,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(action, style: type(15)),
                      if (!owned) ...[
                        const SizedBox(width: 5),
                        _coins(person.price),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _wardrobe(Profile profile, int id) => FittedBox(
  fit: BoxFit.scaleDown,
  alignment: Alignment.centerRight,
  child: Row(
    children: [
      const Icon(Icons.check_circle_rounded, color: ink, size: 18),
      const SizedBox(width: 4),
      Text('لباس', style: type(15)),
      for (final (i, name) in ['اصلی', 'مرجانی', 'فیروزه‌ای'].indexed)
        Semantics(
          button: true,
          label: 'لباس $name',
          selected: profile.outfits[id] == i,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => profile.changeOutfit(id, i),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 7),
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: jacketColor(id, i),
                border: Border.all(
                  width: profile.outfits[id] == i ? 3 : 1,
                  color: ink,
                ),
              ),
              child: profile.outfits[id] == i
                  ? const Icon(Icons.check_rounded, color: ink, size: 19)
                  : null,
            ),
          ),
        ),
    ],
  ),
);

class _Portrait extends CustomPainter {
  const _Portrait(this.id, this.outfit);
  final int id, outfit;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height / 2);
    final accent = [cyan, yellow, mint][id % 3];
    canvas.drawCircle(centre, 36, Paint()..color = accent);
    canvas.drawCircle(
      centre.translate(-4, -4),
      31,
      Paint()..color = Color.lerp(accent, Colors.white, .34)!,
    );
    canvas.save();
    canvas.translate(centre.dx, size.height);
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(0, -4), width: 44, height: 7),
      Paint()..color = const Color(0x3016234b),
    );
    canvas.scale(.94);
    paintPerson(
      canvas,
      skin: id,
      outfit: outfit,
      phase: id.isEven ? 1.15 : -1.15,
      front: true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Portrait oldDelegate) =>
      id != oldDelegate.id || outfit != oldDelegate.outfit;
}

Widget guidePanel(VoidCallback close) => Sheet(
  title: 'راهنمای بازی',
  symbol: Prop.book,
  close: close,
  children: [
    _Tabs(
      labels: const ['حرکت', 'سکه‌ها', 'قدرت‌ها'],
      page: (tab) => switch (tab) {
        0 => _controls(),
        1 => _rewards(),
        _ => _powers(),
      },
    ),
    const SizedBox(height: 10),
    Builder(
      builder: (context) => GameButton(
        height: 46,
        radius: 15,
        color: Colors.white,
        onTap: () => showLicensePage(
          context: context,
          applicationName: 'Sharif Rush',
          applicationVersion: '1.1.0',
          applicationIcon: const Emblem(Prop.book, size: 46),
          applicationLegalese:
              'طراحی اختصاصی محیط و شخصیت‌ها با Canvas\n'
              'موسیقی ساخته‌شده با OpenAI Sound\n'
              'هفت افکت صوتی تولیدشده برای بازی',
        ),
        child: const GameLabel(
          'منابع و مجوزها',
          icon: Icons.info_outline_rounded,
          size: 15,
        ),
      ),
    ),
  ],
);

Widget _controls() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    Text('انگشتت را روی صفحه بکش', style: type(17)),
    const SizedBox(height: 6),
    for (final (icon, label, props) in const [
      (Icons.swap_horiz_rounded, 'تغییر لاین', [Prop.bin]),
      (
        Icons.arrow_upward_rounded,
        'پرش از روی مانع',
        [Prop.barrier, Prop.cone],
      ),
      (Icons.arrow_downward_rounded, 'سر خوردن زیر تابلو', [Prop.arch]),
    ])
      _tile(
        leading: Icon(icon, size: 34, color: ink),
        label: label,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [for (final prop in props) Emblem(prop, size: 30)],
        ),
      ),
    const SizedBox(height: 6),
    _tile(
      leading: const Emblem(Prop.heart),
      label: 'با ۳ جان شروع می‌کنی',
      detail: 'بعد از هر برخورد، ۱٫۵ ثانیه مصونی.',
      color: const Color(0xffffe0de),
    ),
    _tile(
      leading: const Emblem(Prop.trophy),
      label: 'هر متر ۱۰ امتیاز',
      detail: 'با سکه‌ها شخصیت‌های تازه بخر.',
      color: const Color(0xffffe99a),
    ),
  ],
);

Widget _rewards() {
  const labels = {
    Prop.notes: 'جزوه',
    Prop.book: 'کتاب',
    Prop.coffee: 'قهوه',
    Prop.phone: 'موبایل',
    Prop.laptop: 'لپ‌تاپ',
    Prop.card: 'کارت دانشجویی',
  };
  final items = prices.keys.toList();
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (int i = 0; i < items.length; i += 3)
        Row(
          children: [
            for (final item in items.skip(i).take(3))
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(3),
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    color: Colors.white,
                  ),
                  child: Column(
                    children: [
                      Emblem(item, size: 37),
                      SizedBox(
                        height: 23,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(labels[item]!, style: type(13)),
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: _coins(prices[item]!),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      const SizedBox(height: 10),
      Text('مأموریت‌های هر دور', style: type(18)),
      for (final mission in missions)
        _tile(label: mission.label, trailing: _coins(mission.reward)),
    ],
  );
}

Widget _powers() => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    for (final (prop, label, detail) in const [
      (Prop.shield, 'سپر', 'یک برخورد را خنثی می‌کند.'),
      (Prop.magnet, 'آهنربا', 'وسایل هر سه لاین را جذب می‌کند.'),
      (Prop.star, 'ستاره', 'از همهٔ موانع سالم رد می‌شوی.'),
      (Prop.doubleScore, 'امتیاز دوبرابر', 'هر متر ۲۰ امتیاز می‌گیری.'),
      (
        Prop.dash,
        'شتاب دوبرابر',
        'سرعت دوبرابر و عبور امن از موانع، با ۱٫۲۵ ثانیه محافظت اضافه.',
      ),
    ])
      _tile(
        leading: Emblem(prop, size: 41),
        label: label,
        detail: detail,
        trailing: Text(
          prop == Prop.shield
              ? 'یک‌بار'
              : '${Run.durations[prop]!.toInt()} ثانیه',
          style: type(14, muted),
        ),
      ),
  ],
);

Widget rankPanel(Profile profile, VoidCallback close) => Sheet(
  title: 'رکوردهای من',
  symbol: Prop.trophy,
  close: close,
  children: [
    if (profile.leaders.isEmpty) ...[
      const SizedBox(height: 12),
      Center(
        child: CustomPaint(
          size: const Size(75, 96),
          painter: _Portrait(profile.runner, profile.outfits[profile.runner]),
        ),
      ),
      const SizedBox(height: 14),
      Text('هنوز رکوردی نداری', style: type(19), textAlign: TextAlign.center),
      Text(
        'اولین دور را تمام کن تا امتیازت اینجا ثبت شود.',
        style: type(14, muted, 700),
        textAlign: TextAlign.center,
      ),
    ] else ...[
      Text('پنج امتیاز برتر روی این گوشی', style: type(15, muted, 700)),
      const SizedBox(height: 6),
      for (final (rank, score) in profile.leaders.take(5).indexed)
        _tile(
          leading: CircleAvatar(
            radius: 17,
            backgroundColor: ink,
            child: Text('${rank + 1}', style: number(21)),
          ),
          label: 'امتیاز',
          trailing: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 113),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('$score', style: number(26, ink)),
            ),
          ),
          color: switch (rank) {
            0 => const Color(0xffffde62),
            1 => const Color(0xffd4e5f7),
            2 => const Color(0xffffca9b),
            _ => Colors.white,
          },
        ),
    ],
  ],
);

Widget _coins(int count) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    const Emblem(Prop.coin, size: 22),
    const SizedBox(width: 3),
    Text('$count', style: number(19, ink)),
  ],
);

Widget _tile({
  Widget? leading,
  required String label,
  Widget? trailing,
  String? detail,
  Color color = Colors.white,
}) => Container(
  margin: const EdgeInsets.symmetric(vertical: 3),
  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
  decoration: BoxDecoration(
    borderRadius: BorderRadius.circular(15),
    color: color,
  ),
  child: Row(
    children: [
      if (leading != null) ...[leading, const SizedBox(width: 9)],
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: type(15)),
            if (detail != null) Text(detail, style: type(13, muted, 650)),
          ],
        ),
      ),
      if (trailing != null) ...[const SizedBox(width: 5), trailing],
    ],
  ),
);

class _Tabs extends StatefulWidget {
  const _Tabs({required this.labels, required this.page});
  final List<String> labels;
  final Widget Function(int tab) page;

  @override
  State<_Tabs> createState() => _TabsState();
}

class _TabsState extends State<_Tabs> {
  int tab = 0;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          for (final (index, label) in widget.labels.indexed) ...[
            if (index > 0) const SizedBox(width: 6),
            Expanded(
              child: Semantics(
                selected: tab == index,
                child: GameButton(
                  height: 48,
                  radius: 15,
                  color: tab == index ? cyan : Colors.white,
                  onTap: () => setState(() => tab = index),
                  child: GameLabel(label, size: 16),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 12),
      widget.page(tab),
    ],
  );
}
