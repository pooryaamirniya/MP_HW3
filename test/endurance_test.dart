import 'dart:collection';
import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Action;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/game/art/props.dart';
import 'package:sharif_rush/game/sharif_rush_game.dart';
import 'package:sharif_rush/game/systems/course.dart';
import 'package:sharif_rush/game/systems/run.dart';
import 'package:sharif_rush/models/profile.dart';

/// Observe the generated route without changing any placements or collisions.
class _ObservedCourse extends Course {
  _ObservedCourse() : super(Random(823));
  final safe = Queue<Placement>();
  final powersSeen = <Prop>{};
  int rows = 0;

  @override
  List<Placement> nextRow(double speed) {
    final at = nextMetre;
    final row = super.nextRow(speed);
    safe.add(row.singleWhere((p) => p.metre == at && !p.hazard));
    for (final p in row) {
      if (powers.contains(p.prop)) powersSeen.add(p.prop);
    }
    rows++;
    return row;
  }
}

void main() {
  testWidgets(
    'a player reacting after 600 ms can follow the endless route for 5 minutes',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final profile = Profile(prefs)..toggleSound();
      final course = _ObservedCourse();
      final game = SharifRushGame(profile, course: course);
      final run = game.run;
      await tester.pumpWidget(MaterialApp(home: GameWidget(game: game)));
      await tester.pump();
      await tester.pump();
      expect(game.isLoaded, isTrue);
      double nextMove = 0;
      var sawDash = false;
      var maxChildren = 0;
      // The opening is hand-written. After it, only the observed free lane is used.
      for (int frame = 0; frame < 9000; frame++) {
        if (run.distance < 102) {
          if (run.distance >= 20 && run.player.lane < 1) {
            game.input(Action.right);
          }
        } else if (run.distance < 112) {
          if (run.player.lane > -1) game.input(Action.left);
          nextMove = run.elapsed + .6;
        } else if (course.safe.isNotEmpty) {
          final target = course.safe.first;
          if (run.distance >= target.metre) {
            course.safe.removeFirst();
            nextMove = run.elapsed + .6;
          } else if (run.elapsed >= nextMove) {
            if (run.player.lane < target.lane) game.input(Action.right);
            if (run.player.lane > target.lane) game.input(Action.left);
          }
        }
        game.update(1 / 30);
        maxChildren = max(maxChildren, game.children.length);
        if (run.active(Prop.dash)) sawDash = true;
        if (run.over) fail('Game over at ${run.distance} m');
      }
      expect(run.elapsed, closeTo(300, 1e-6));
      expect(run.lives, 3);
      expect(run.distance, greaterThan(4800));
      expect(run.baseSpeed, Run.normalLimit);
      expect(run.score, greaterThan(run.distance * 10));
      expect(course.rows, greaterThan(200));
      expect(course.powersSeen, unorderedEquals(powers));
      expect(sawDash, isTrue);
      expect(run.completed, {0, 1, 2});
      expect(
        maxChildren,
        lessThan(40),
        reason: 'Off-screen objects must be released',
      );
      expect(profile.coins, run.coins);
      await profile.saved;
      await prefs.reload();
      expect(Profile(prefs).coins, run.coins);
      game.leave();
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
