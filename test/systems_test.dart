import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/game/art/props.dart';
import 'package:sharif_rush/game/systems/course.dart';
import 'package:sharif_rush/game/systems/run.dart';
import 'package:sharif_rush/models/profile.dart';

Event cross(Run run, Prop prop, [int lane = 0]) =>
    run.encounter(Placement(run.distance, lane, prop));

void main() {
  group('Runner motion and collisions', () {
    test('rapid input never leaves the three lanes', () {
      final runner = RunnerMotion();
      expect(runner.lane, 0);
      expect(runner.move(Action.right), isTrue);
      expect(runner.move(Action.right), isFalse);
      runner.tick(RunnerMotion.laneTime / 2);
      expect(runner.x, .5);
      runner.tick(RunnerMotion.laneTime / 2);
      expect(runner.x, 1);
      expect(runner.move(Action.left), isTrue);
      expect(runner.move(Action.left), isTrue);
      expect(runner.move(Action.left), isFalse);
      runner.tick(2 * RunnerMotion.laneTime);
      expect(runner.x, -1);
      expect(runner.move(Action.left), isFalse);
      expect(runner.move(Action.right), isTrue);
      runner.tick(RunnerMotion.laneTime);
      expect(runner.x, 0);
    });

    test('collision uses the current position throughout a lane change', () {
      final run = Run();
      run.player.move(Action.right);
      run.advance(RunnerMotion.laneTime / 4);
      expect(cross(run, Prop.cone, 1), Event.miss);
      expect(cross(run, Prop.book), Event.coin);
      run.advance(RunnerMotion.laneTime / 2);
      expect(cross(run, Prop.cone), Event.miss);
      expect(cross(run, Prop.book, 1), Event.coin);
      expect(run.lives, 3);
    });

    test('a lane boundary has exactly one owner even with a shield', () {
      for (final (direction, neighbour) in [
        (Action.left, -1),
        (Action.right, 1),
      ]) {
        final run = Run();
        cross(run, Prop.shield);
        run.player.move(direction);
        run.advance(RunnerMotion.laneTime / 2);
        expect(run.player.x, neighbour / 2);
        expect(cross(run, Prop.bin, 0), Event.miss);
        expect(cross(run, Prop.bin, neighbour), Event.block);
        expect(run.shield, isFalse);
        expect(run.lives, 3);
      }
    });

    test('grace expires at the 90th frame at 60 Hz', () {
      final run = Run();
      cross(run, Prop.cone);
      for (int i = 0; i < 89; i++) {
        run.advance(1 / 60);
      }
      expect(cross(run, Prop.bin), Event.dodge);
      run.advance(1 / 60);
      expect(cross(run, Prop.bin), Event.hit);
    });

    test('jump clears low obstacles and slide clears overhead arches', () {
      final run = Run();
      expect(run.player.move(Action.jump), isTrue);
      expect(run.player.move(Action.jump), isFalse);
      run.advance(RunnerMotion.airtime / 2);
      expect(cross(run, Prop.cone), Event.dodge);
      expect(cross(run, Prop.barrier), Event.dodge);
      expect(run.player.move(Action.slide), isTrue);
      expect(run.player.jump, 0);
      expect(run.player.move(Action.slide), isFalse);
      run.advance(RunnerMotion.slideTime / 2);
      expect(cross(run, Prop.arch), Event.dodge);
      expect(cross(run, Prop.bin), Event.hit);
      run.advance(RunnerMotion.slideTime / 2);
      expect(run.player.slide, 0);
    });

    test(
      'grace lasts 1.5 s, allows pickups and expires before another hit',
      () {
        final run = Run();
        expect(run.lives, 3);
        expect(cross(run, Prop.bin), Event.hit);
        expect(run.lives, 2);
        run.advance(1.49);
        expect(cross(run, Prop.barrier), Event.dodge);
        expect(cross(run, Prop.book), Event.coin);
        expect(run.coins, 10);
        expect(run.lives, 2);
        run.advance(.02);
        expect(cross(run, Prop.cone), Event.hit);
        expect(run.lives, 1);
        run.advance(Run.grace);
        expect(cross(run, Prop.arch), Event.hit);
        expect(run.over, isTrue);
        final score = run.score;
        run.advance(5);
        expect(cross(run, Prop.card), Event.miss);
        expect(cross(run, Prop.bin), Event.miss);
        expect(run.lives, 0);
        expect(run.score, score);
        expect(run.coins, 10);
      },
    );
  });

  group('Scoring, missions and powers', () {
    test('items add their fixed coin values independently of score', () {
      final run = Run();
      const values = {
        Prop.notes: 5,
        Prop.book: 10,
        Prop.coffee: 15,
        Prop.phone: 20,
        Prop.laptop: 30,
        Prop.card: 50,
      };
      for (final entry in values.entries) {
        final before = run.coins;
        expect(cross(run, entry.key), Event.coin);
        expect(run.coins - before, entry.value);
      }
      expect(run.score, 0);
      expect(run.items, values.length);
      expect(run.coins, 130);
    });

    test('a fresh run accelerates from 9 m/s to 17 m/s with 10 points/m', () {
      final run = Run();
      expect(run.speed, 9);
      expect(run.score, 0);
      expect(run.coins, 0);
      run.advance(10);
      expect(run.speed, closeTo(10.2, 1e-8));
      expect(run.distance, closeTo(96, 1e-8));
      expect(run.score, 960);
      for (var i = 0; i < 80; i++) {
        final old = run.speed;
        run.advance(1);
        expect(run.speed, inInclusiveRange(old, 17));
      }
      expect(run.speed, 17);
      expect(run.coins, 0);
    });

    test('each mission pays out once, even when several finish together', () {
      final run = Run();
      expect(run.claimMission(), isNull);
      for (var i = 0; i < 5; i++) {
        cross(run, Prop.notes);
      }
      run.advance(21);
      for (final power in [Prop.star, Prop.shield, Prop.magnet]) {
        cross(run, power);
      }
      final before = run.coins;
      for (final mission in missions) {
        expect(run.claimMission(), mission);
      }
      expect(run.claimMission(), isNull);
      expect(run.coins - before, 40 + 60 + 80);
    });

    test('five-second invincibility protects a one-use shield', () {
      final run = Run();
      expect(cross(run, Prop.shield), Event.power);
      expect(cross(run, Prop.star), Event.power);
      for (var i = 0; i < 5; i++) {
        expect(cross(run, Prop.bin), Event.dodge);
        run.advance(1);
      }
      expect(run.active(Prop.shield), isTrue);
      expect(cross(run, Prop.bin), Event.block);
      expect(run.active(Prop.shield), isFalse);
      expect(run.lives, 3);
      expect(cross(run, Prop.bin), Event.hit);
    });

    test('magnet only attracts items and expires after eight seconds', () {
      final run = Run();
      expect(cross(run, Prop.phone, -1), Event.miss);
      expect(cross(run, Prop.magnet), Event.power);
      run.advance(7.5);
      expect(cross(run, Prop.phone, -1), Event.coin);
      expect(cross(run, Prop.notes, 1), Event.coin);
      expect(cross(run, Prop.star, 1), Event.miss);
      expect(cross(run, Prop.cone, 1), Event.miss);
      run.advance(.5);
      expect(cross(run, Prop.card, 1), Event.miss);
      expect(run.coins, 25);
    });

    test('dash caps speed, protects the player and gives time to recover', () {
      final run = Run()..advance(70);
      cross(run, Prop.shield);
      cross(run, Prop.dash);
      final distance = run.distance, points = run.points;
      expect(run.speed, Run.maxSpeed);
      run.advance(2.99);
      expect(cross(run, Prop.bin), Event.dodge);
      run.advance(.01);
      expect(run.distance - distance, closeTo(3 * Run.maxSpeed, 1e-8));
      expect(run.points - points, closeTo(30 * Run.maxSpeed, 1e-8));
      expect(run.speed, Run.normalLimit);
      expect(run.dashProtection, closeTo(Run.dashRecovery, 1e-9));
      expect(Run.dashRecovery, greaterThan(.6 + 2 * RunnerMotion.laneTime));
      expect(cross(run, Prop.bin), Event.dodge);
      run.advance(Run.dashRecovery);
      expect(cross(run, Prop.bin), Event.block);
    });

    test('dash and score multiplier only stack for the overlap', () {
      final run = Run()..advance(70);
      cross(run, Prop.doubleScore);
      run.advance(7);
      cross(run, Prop.dash);
      final points = run.points;
      run.advance(4);
      // 1 second at x4, 2 at x2 and 1 at x1, all at cruise limit.
      expect(run.points - points, closeTo(Run.normalLimit * 10 * 9, 1e-8));
    });

    test('multiplier doubles only the active portion of a tick', () {
      // The speed cap and multiplier expiry occur within the same long tick.
      final single = Run()..advance(64);
      final split = Run()..advance(64);
      cross(single, Prop.doubleScore);
      cross(split, Prop.doubleScore);
      single.advance(9);
      for (var i = 0; i < 36; i++) {
        split.advance(.25);
      }
      expect(single.distance, closeTo(split.distance, 1e-8));
      expect(single.points, closeTo(split.points, 1e-8));

      final run = Run()..advance(70);
      final before = run.points;
      expect(cross(run, Prop.doubleScore), Event.power);
      expect(cross(run, Prop.coffee), Event.coin);
      run.advance(7);
      run.advance(2);
      expect(run.active(Prop.doubleScore), isFalse);
      expect(run.points - before, closeTo(17 * 10 * (2 * 8 + 1), 1e-8));
      expect(run.coins, 15);
    });
  });

  group('Course fairness', () {
    test('the tutorial always leaves an open lane and time to reach it', () {
      final rows = <double, Set<int>>{};
      for (final p in Course.opening.where((p) => p.hazard)) {
        rows.putIfAbsent(p.metre, () => <int>{}).add(p.lane);
      }
      var previous = 0.0;
      for (final row in rows.entries) {
        expect(row.value.length, lessThan(3));
        expect(row.key - previous, greaterThanOrEqualTo(Course.minGap));
        previous = row.key;
      }
      expect(
        Course(Random(1)).nextMetre - previous,
        greaterThanOrEqualTo(Course.minGap),
      );
    });

    test('random rows keep a continuous route even at maximum speed', () {
      // Allow 600 ms to react, then cross both lanes from a worst-case start.
      expect(
        Course.minGap / Run.normalLimit,
        greaterThan(.6 + 2 * RunnerMotion.laneTime),
      );
      for (final speed in [9.0, 13.0, Run.normalLimit]) {
        final course = Course(Random(471));
        var previousSafe = Course.opening.last.lane;
        for (var i = 0; i < 250; i++) {
          final at = course.nextMetre;
          final row = course.nextRow(speed);
          final occupied = row
              .where((p) => p.hazard)
              .map((p) => p.lane)
              .toSet();
          expect(occupied.length, inInclusiveRange(1, 2));
          expect(row.every((p) => p.lane.abs() <= 1), isTrue);
          final safe = row.singleWhere((p) => !p.hazard && p.metre == at).lane;
          expect(occupied, isNot(contains(safe)));
          expect((safe - previousSafe).abs(), lessThanOrEqualTo(1));
          expect(course.nextMetre - at, greaterThanOrEqualTo(Course.minGap));
          previousSafe = safe;
        }
      }
    });
  });

  test('each randomized set includes all five powers', () {
    final course = Course(Random(15));
    for (int set = 0; set < 10; set++) {
      final drops = <Prop>[];
      for (int i = 0; i < 20; i++) {
        drops.addAll(
          course.nextRow(13).map((p) => p.prop).where(powers.contains),
        );
      }
      expect(drops, unorderedEquals(powers));
    }
  });

  group('Local profile', () {
    late SharedPreferences prefs;
    late Profile profile;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      profile = Profile(prefs);
    });

    Future<Profile> reload() async {
      await profile.saved;
      await prefs.reload();
      return Profile(prefs);
    }

    test('an invalid or unaffordable purchase changes nothing', () async {
      expect(profile.owned, {0, 3});
      profile.credit(cast[1].price - 1);
      expect(profile.equip(-1), isFalse);
      expect(profile.equip(cast.length), isFalse);
      expect(profile.equip(1), isFalse);
      final restored = await reload();
      expect(restored.runner, 0);
      expect(restored.owned, {0, 3});
      expect(restored.coins, cast[1].price - 1);
    });

    test('both character selections and debits survive reloads', () async {
      profile.credit(cast[1].price + cast[4].price);
      expect(profile.equip(1), isTrue);
      expect(profile.coins, cast[4].price);
      expect(profile.equip(4), isTrue);
      profile.toggleSound();
      profile = await reload();
      expect(profile.coins, 0);
      expect(profile.runner, 1);
      expect(profile.chaser, 4);
      expect(profile.owned, {0, 1, 3, 4});
      expect(profile.sound, isFalse);
      profile.credit(500);
      for (final id in [0, 3, 1, 4]) {
        expect(profile.equip(id), isTrue);
      }
      expect((await reload()).coins, 500);
    });

    test('outfits belong to individual unlocked characters', () async {
      profile.changeOutfit(1, 2);
      expect(profile.outfits[1], 0);
      profile.changeOutfit(0, 1);
      profile.changeOutfit(3, 2);
      profile.changeOutfit(3, 4);
      final restored = await reload();
      expect(restored.outfits, [1, 0, 0, 2, 0, 0]);
      expect(restored.coins, 0);
    });

    test(
      'rapid saves preserve balance, best score and top five runs',
      () async {
        profile.credit(25);
        for (final score in [50, 900, 0, 125, 350, 10, 800, 799]) {
          profile.record(score);
        }
        profile.credit(55);
        final restored = await reload();
        expect(restored.coins, 80);
        expect(restored.best, 900);
        expect(restored.leaders, [900, 800, 799, 350, 125]);
      },
    );
  });
}
