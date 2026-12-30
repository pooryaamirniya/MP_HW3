import 'dart:math';

import '../art/props.dart';

const prices = {
  Prop.notes: 5,
  Prop.book: 10,
  Prop.coffee: 15,
  Prop.phone: 20,
  Prop.laptop: 30,
  Prop.card: 50,
};
const powers = [
  Prop.shield,
  Prop.magnet,
  Prop.star,
  Prop.doubleScore,
  Prop.dash,
];
const obstacles = [Prop.cone, Prop.bin, Prop.barrier, Prop.arch];

class Placement {
  const Placement(this.metre, this.lane, this.prop);
  final double metre;
  final int lane;
  final Prop prop;
  bool get hazard => obstacles.contains(prop);
}

/// The opening is repeatable so players can learn the controls.
class Course {
  Course(this.random);
  final Random random;
  final _bag = <Prop>[];
  double _next = 132;
  int _lastSafe = -1;
  int _rows = 0;
  static const minGap = 20.0;
  static const opening = [
    Placement(10, 0, Prop.notes),
    Placement(18, 0, Prop.book),
    Placement(32, 0, Prop.cone),
    Placement(32, 1, Prop.coffee),
    Placement(42, 1, Prop.laptop),
    Placement(52, -1, Prop.barrier),
    Placement(52, 1, Prop.phone),
    Placement(61, 1, Prop.magnet),
    Placement(72, 0, Prop.bin),
    Placement(72, 1, Prop.notes),
    Placement(82, -1, Prop.book),
    Placement(92, -1, Prop.barrier),
    Placement(92, 0, Prop.arch),
    Placement(92, 1, Prop.coffee),
    Placement(102, 0, Prop.phone),
    Placement(112, 0, Prop.cone),
    Placement(112, 1, Prop.bin),
    Placement(112, -1, Prop.shield),
    Placement(122, -1, Prop.card),
  ];

  /// One designated free lane per row. It moves by at most one lane.
  /// Even a player who chose the other route can cross two lanes in time.
  List<Placement> nextRow(double speed) {
    final choices = [-1, 0, 1]..removeWhere((i) => (i - _lastSafe).abs() > 1);
    final safe = _lastSafe = choices[random.nextInt(choices.length)];
    final danger = [-1, 0, 1]..remove(safe);
    danger.shuffle(random);
    final count = random.nextDouble() < (0.28 + (speed - 9) * 0.065) ? 2 : 1;
    final at = _next;
    _next += minGap + random.nextDouble() * 4;
    _rows++;
    return [
      for (final lane in danger.take(count))
        Placement(at, lane, obstacles[random.nextInt(obstacles.length)]),
      Placement(at, safe, _item()),
      Placement(
        (at + _next) / 2,
        safe,
        _rows % 4 == 2 ? _nextPower() : _item(),
      ),
    ];
  }

  double get nextMetre => _next;

  // Every set of five drops contains all five powers, in a random order.
  Prop _nextPower() {
    if (_bag.isEmpty) {
      _bag
        ..addAll(powers)
        ..shuffle(random);
    }
    return _bag.removeLast();
  }

  Prop _item() {
    final roll = random.nextInt(100);
    return switch (roll) {
      < 28 => Prop.notes,
      < 52 => Prop.book,
      < 72 => Prop.coffee,
      < 86 => Prop.phone,
      < 96 => Prop.laptop,
      _ => Prop.card,
    };
  }
}
