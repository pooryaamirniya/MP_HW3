import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sharif_rush/game/sharif_rush_game.dart';
import 'package:sharif_rush/main.dart';
import 'package:sharif_rush/models/profile.dart';
import 'package:sharif_rush/ui/round.dart';

Future<Profile> launch(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  SharedPreferences.setMockInitialValues({});
  final profile = Profile(await SharedPreferences.getInstance());
  await tester.pumpWidget(RushApp(profile: profile));
  return profile;
}

Future<void> tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
  await tester.pump();
}

SharifRushGame currentGame(WidgetTester tester) =>
    tester.widget<RoundScreen>(find.byType(RoundScreen)).game;

Future<void> advance(WidgetTester tester, int ticks) async {
  for (int i = 0; i < ticks; i++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

void main() {
  testWidgets('menu, swipes, pause, Home, Back and restart', (tester) async {
    await launch(tester, const Size(360, 800));
    await tap(tester, 'play');
    final game = currentGame(tester);
    expect(game.run.score, 0);
    expect(game.run.lives, 3);
    await advance(tester, 4);
    await tester.dragFrom(const Offset(140, 530), const Offset(145, 0));
    await advance(tester, 3);
    expect(game.run.player.x, 1);
    await tester.dragFrom(const Offset(220, 530), const Offset(-125, 0));
    await advance(tester, 3);
    expect(game.run.player.x, 0);

    await tap(tester, 'pause');
    expect(game.paused, isTrue);
    final frozen = game.run.elapsed;
    await advance(tester, 5);
    expect(game.run.elapsed, frozen);
    await tap(tester, 'resume');
    await advance(tester, 3);
    expect(game.run.elapsed, greaterThan(frozen));

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pump();
    expect(game.paused, isTrue);
    expect(game.phase.value, Phase.paused);
    await tap(tester, 'resume');
    await advance(tester, 4);
    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(game.paused, isTrue);
    await tap(tester, 'restart');
    final next = currentGame(tester);
    expect(next.run.score, 0);
    expect(next.run.lives, 3);
    expect(next.run.coins, 0);
    expect(next.run.player.x, 0);
    await advance(tester, 4);
    await tap(tester, 'pause');
    await tap(tester, 'menu');
    expect(find.byKey(const Key('play')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Flame removes pickups, charges one life per hazard and freezes results',
    (tester) async {
      final profile = await launch(tester, const Size(320, 640));
      await tap(tester, 'play');
      final game = currentGame(tester);
      await advance(tester, 29);
      expect(game.run.coins, 15);
      expect(profile.coins, 15);
      await advance(tester, 16);
      expect(game.run.lives, 2);
      expect(game.run.immunity, greaterThan(0));
      await advance(tester, 74);
      expect(game.run.over, isTrue);
      expect(game.phase.value, Phase.finished);
      expect(game.paused, isTrue);
      final score = game.run.score;
      expect(profile.best, score);
      expect(profile.leaders, [score]);
      expect(profile.coins, game.run.coins);
      await advance(tester, 10);
      expect(game.run.score, score);
      await tap(tester, 'restart');
      expect(currentGame(tester).run.lives, 3);
      expect(profile.coins, 15);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('small-screen guide, records and shop', (tester) async {
    final profile = await launch(tester, const Size(320, 600));
    for (final tab in ['راهنما', 'رکوردها', 'فروشگاه']) {
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      if (tab == 'فروشگاه') {
        expect(find.text('سکه کم داری'), findsNWidgets(2));
        profile.credit(100);
        await tester.pumpAndSettle();
        await tester.tap(find.text('خرید و انتخاب'));
        await tester.pumpAndSettle();
        expect(profile.runner, 1);
        expect(profile.coins, 0);
        await tester.tap(find.text('تعقیب‌کننده'));
        await tester.pumpAndSettle();
        expect(find.text('نگهبان'), findsOneWidget);
      }
      await tester.binding.handlePopRoute();
      await tester.pump();
    }
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
