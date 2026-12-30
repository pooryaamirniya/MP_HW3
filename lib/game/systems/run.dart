import 'dart:math';

import '../art/props.dart';
import 'course.dart';

enum Action { left, right, jump, slide }

enum Event { coin, power, hit, block, miss, dodge }

// Clamp accumulated floating-point residue at the exact expiry frame.
double _remaining(double time, double dt) => time - dt < 1e-9 ? 0 : time - dt;

class RunnerMotion {
  static const laneTime = .16, airtime = .78, slideTime = .70;
  int lane = 0;
  double x = 0, lean = 0;
  double _jump = 0, _slide = 0;

  double get jump => sin(pi * _jump / airtime);
  double get slide => min(1.0, min(_slide, slideTime - _slide) * 14);

  bool move(Action action) {
    switch (action) {
      case Action.left:
      case Action.right:
        final next = (lane + (action == Action.left ? -1 : 1)).clamp(-1, 1);
        if (lane == next) return false;
        lane = next;
      case Action.jump:
        if (_jump > 0) return false;
        _jump = airtime;
        _slide = 0;
      case Action.slide:
        if (_slide > 0) return false;
        _slide = slideTime;
        _jump = 0;
    }
    return true;
  }

  void tick(double dt) {
    final dx = (lane - x).clamp(-dt / laneTime, dt / laneTime);
    x += dx;
    if (dt > 0) lean += (dx * laneTime / dt - lean) * min(1.0, dt * 15);
    _jump = _remaining(_jump, dt);
    _slide = _remaining(_slide, dt);
  }
}

class Mission {
  const Mission(this.label, this.goal, this.reward);
  final String label;
  final int goal, reward;
}

const missions = [
  Mission('جمع‌آوری ۵ وسیله', 5, 40),
  Mission('دویدن تا ۲۰۰ متر', 200, 60),
  Mission('گرفتن ۳ قدرت', 3, 80),
];

/// Simulation units are metres and seconds. Painting and device coordinates
/// never enter the collision or scoring rules.
class Run {
  static const normalLimit = 17.0, maxSpeed = normalLimit * 2;
  static const grace = 1.5, dashRecovery = 1.25;
  static const durations = {
    Prop.magnet: 8.0,
    Prop.star: 5.0,
    Prop.doubleScore: 8.0,
    Prop.dash: 3.0,
  };
  final player = RunnerMotion();
  final timers = <Prop, double>{};
  final completed = <int>{};
  double elapsed = 0, distance = 0, points = 0, immunity = 0;
  double strideDistance = 0, dashProtection = 0;
  int lives = 3, coins = 0, items = 0, boosts = 0;
  bool shield = false;

  double get baseSpeed => min(normalLimit, 9.0 + .12 * elapsed);
  double get speed => active(Prop.dash) ? 2 * baseSpeed : baseSpeed;
  int get score => points.floor();
  bool get over => lives == 0;
  bool get invincible =>
      immunity > 0 || dashProtection > 0 || active(Prop.star);
  bool active(Prop prop) =>
      prop == Prop.shield ? shield : (timers[prop] ?? 0) > 0;
  int progress(int i) => switch (i) {
    0 => items,
    1 => distance.floor(),
    _ => boosts,
  };

  void advance(double dt) {
    if (over) return;
    player.tick(dt);
    final oldSpeed = baseSpeed;
    // Integrate the accelerating and constant-speed sections separately.
    double metres(double seconds) {
      final a = min(seconds, (normalLimit - oldSpeed) / .12);
      return oldSpeed * a + .06 * a * a + normalLimit * (seconds - a);
    }

    elapsed += dt;
    // Each bonus adds one extra copy of just the distance for which it
    // was active. This also handles two effects expiring in the same step.
    final dash = min(timers[Prop.dash] ?? 0.0, dt);
    final normal = metres(dt);
    strideDistance += normal;
    final travel = normal + metres(dash);
    distance += travel;
    final twice = min(timers[Prop.doubleScore] ?? 0.0, dt);
    points += (travel + metres(twice) + metres(min(twice, dash))) * 10;
    immunity = _remaining(immunity, dt);
    dashProtection = _remaining(dashProtection, dt);
    timers.updateAll((_, value) => _remaining(value, dt));
  }

  Mission? claimMission() {
    for (var i = 0; i < missions.length; i++) {
      if (progress(i) >= missions[i].goal && completed.add(i)) {
        coins += missions[i].reward;
        return missions[i];
      }
    }
    return null;
  }

  /// Called once at the moment the object's leading edge crosses the
  /// runner. Horizontal overlap uses the animated position, not target lane.
  Event encounter(Placement placement) {
    final prop = placement.prop;
    final vacuum = active(Prop.magnet) && prices.containsKey(prop);
    // Exactly one lane owns each point, including the two midpoints.
    if (over || (!vacuum && placement.lane != player.x.round())) {
      return Event.miss;
    }
    if (prices.containsKey(prop)) {
      coins += prices[prop]!;
      items++;
      return Event.coin;
    }
    if (powers.contains(prop)) {
      boosts++;
      if (prop == Prop.shield) {
        shield = true;
      } else {
        timers[prop] = durations[prop]!;
        if (prop == Prop.dash) {
          dashProtection = durations[prop]! + dashRecovery;
        }
      }
      return Event.power;
    }
    if (invincible ||
        ((prop == Prop.cone || prop == Prop.barrier) && player.jump >= .42) ||
        (prop == Prop.arch && player.slide >= .50)) {
      return Event.dodge;
    }
    if (shield) {
      shield = false;
      return Event.block;
    }
    lives--;
    immunity = grace;
    return Event.hit;
  }
}
