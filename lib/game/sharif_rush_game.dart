import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;

import '../models/profile.dart';
import '../services/audio.dart';
import 'art/campus.dart';
import 'art/people.dart';
import 'art/props.dart';
import 'systems/course.dart';
import 'systems/run.dart';

part 'components/actors.dart';
part 'components/road_objects.dart';
part 'components/scenery.dart';

enum Phase { running, paused, finished }

class SharifRushGame extends FlameGame {
  SharifRushGame(this.profile, {Course? course})
    : course = course ?? Course(Random()) {
    // A resumed activity must wait for an explicit tap on Resume.
    pauseWhenBackgrounded = false;
  }
  final Profile profile;
  final audio = GameAudio();
  final run = Run();
  final Course course;
  final phase = ValueNotifier(Phase.running);
  final hud = ValueNotifier(0);
  final _effects = _Effects();
  Mission? get banner => _effects.missionTime > 0 ? _effects.mission : null;
  bool newRecord = false;
  double _hudElapsed = 0;
  bool get running => phase.value == Phase.running;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    await addAll([_Environment(), _Runner(), _Chaser(), _effects]);
    _spawn(Course.opening);
    if (running) sound('play');
  }

  void _spawn(List<Placement> row) {
    for (final p in row) {
      add(p.hazard ? _Obstacle(p) : _Collectible(p));
    }
  }

  void sound(String event) {
    if (profile.sound) audio.send(event);
  }

  void input(Action action) {
    if (!running || !run.player.move(action)) return;
    sound(switch (action) {
      Action.left || Action.right => 'lane',
      Action.jump => 'jump',
      Action.slide => 'slide',
    });
  }

  void suspend() {
    if (!running) return;
    pauseEngine();
    audio.send('pause');
    phase.value = Phase.paused;
  }

  void resumeRun() {
    if (phase.value != Phase.paused) return;
    phase.value = Phase.running;
    sound('play');
    resumeEngine();
  }

  void leave() {
    if (running) suspend();
    audio.send('reset');
  }

  @override
  void lifecycleStateChange(AppLifecycleState state) {
    super.lifecycleStateChange(state);
    if (state != AppLifecycleState.resumed && isAttached) suspend();
  }

  @override
  void update(double dt) {
    if (!running) return;
    if (dt <= 0) {
      super.update(0);
      return;
    }
    // Only simulate short substeps, even on a dropped frame.
    var remaining = min(dt, .10);
    final before = run.coins;
    while (remaining > 0 && !run.over) {
      final step = min(remaining, 1 / 90);
      remaining -= step;
      run.advance(step);
      if (course.nextMetre <= run.distance + 55) {
        _spawn(course.nextRow(run.baseSpeed));
      }
      super.update(step);
      final mission = run.claimMission();
      if (mission != null) {
        _effects.mission = mission;
        _effects.missionTime = 1.65;
        sound('power');
      }
      _hudElapsed += step;
    }
    if (run.coins != before) profile.credit(run.coins - before);
    if (run.over) {
      pauseEngine();
      newRecord = run.score > profile.best;
      profile.record(run.score);
      audio.send('reset');
      sound('over');
      phase.value = Phase.finished;
    }
    if (_hudElapsed >= .04 || run.over) {
      _hudElapsed = 0;
      hud.value++;
    }
  }

  @override
  void onDispose() {
    // FlameGame.dispose runs onRemove on the children, including campus text.
    dispose();
    hud.dispose();
    phase.dispose();
    super.onDispose();
  }
}

abstract class _ScenePart extends Component
    with HasGameReference<SharifRushGame> {
  _ScenePart(int layer) : super(priority: layer);
  Run get run => game.run;
  double get w => game.size.x;
  double get h => game.size.y;
  double get unit => min(w, h * .55);
  void shadow(Canvas c, double width) {
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: width, height: width * .22),
      Paint()..color = const Color(0x53221e46),
    );
  }
}
