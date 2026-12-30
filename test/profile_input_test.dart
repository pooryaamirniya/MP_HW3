import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/models/profile.dart';

import 'widget_test.dart' show currentGame, launch, tap;

Future<Profile> loadProfile(Object stored) async {
  SharedPreferences.setMockInitialValues({'rush.profile.v1': stored});
  return Profile(await SharedPreferences.getInstance());
}

void main() {
  test(
    'unreadable snapshots still allow a new profile and later saves',
    () async {
      for (final raw in [false, 1, '{"coins":', 'null', '[]']) {
        final profile = await loadProfile(raw);
        expect(profile.coins, 0);
        expect(profile.best, 0);
        expect(profile.owned, {0, 3});
        expect(profile.runner, 0);
        expect(profile.chaser, 3);
        profile.credit(15);
        await profile.saved;
        final prefs = await SharedPreferences.getInstance();
        await prefs.reload();
        expect(Profile(prefs).coins, 15);
      }
    },
  );

  test('partial profiles retain valid fields and reject invalid IDs', () async {
    final profile = await loadProfile(
      jsonEncode({
        'coins': 184,
        'best': 2700,
        'leaders': [3, 10, '12', -1, 200, null, 50, 20, 32],
        'owned': [-1, 2, '4', 5, 6, 50],
        'runner': 2,
        'chaser': 5,
        'outfits': [2, 1, 'blue', 1, 0, 8, 2],
      }),
    );
    expect(profile.coins, 184);
    expect(profile.best, 2700);
    expect(profile.leaders, [2700, 200, 50, 32, 20]);
    expect(profile.sound, isTrue);
    expect(profile.owned, {0, 2, 3, 5});
    expect(profile.runner, 2);
    expect(profile.chaser, 5);
    expect(profile.outfits, [2, 0, 0, 1, 0, 0]);
  });

  test(
    'wrong-group, locked and nonexistent selections use free characters',
    () async {
      for (final (runner, chaser) in [(3, 0), (1, 4), (-1, 79)]) {
        final profile = await loadProfile(
          jsonEncode({
            'coins': -50,
            'best': 'unknown',
            'leaders': [902, 621],
            'sound': false,
            'owned': false,
            'runner': runner,
            'chaser': chaser,
          }),
        );
        expect(profile.coins, 0);
        expect(profile.best, 902);
        expect(profile.sound, isFalse);
        expect(profile.runner, 0);
        expect(profile.chaser, 3);
      }
    },
  );

  testWidgets('a touch held across Pause and Resume cannot move the runner', (
    tester,
  ) async {
    await launch(tester, const Size(360, 800));
    await tap(tester, 'play');
    final game = currentGame(tester);
    final held = await tester.startGesture(const Offset(140, 500), pointer: 80);
    await tap(tester, 'pause');
    expect(game.paused, isTrue);
    await tap(tester, 'resume');
    expect(game.running, isTrue);
    await held.moveBy(const Offset(120, 0));
    await held.up();
    expect(game.run.player.lane, 0);
    await tester.dragFrom(const Offset(140, 500), const Offset(120, 0));
    expect(game.run.player.lane, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('overlapping touches act independently and only once', (
    tester,
  ) async {
    await launch(tester, const Size(360, 800));
    await tap(tester, 'play');
    final player = currentGame(tester).run.player;
    final first = await tester.startGesture(
      const Offset(100, 440),
      pointer: 80,
    );
    final second = await tester.startGesture(
      const Offset(240, 550),
      pointer: 81,
    );
    await first.moveBy(const Offset(85, 0));
    expect(player.lane, 1);
    await second.moveBy(const Offset(-85, 0));
    expect(player.lane, 0);
    await first.moveBy(const Offset(80, 0));
    expect(player.lane, 0);
    await first.up();
    await second.up();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
