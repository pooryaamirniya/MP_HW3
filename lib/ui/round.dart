import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/material.dart' hide Action;

import '../game/art/props.dart';
import '../game/sharif_rush_game.dart';
import '../game/systems/course.dart';
import '../game/systems/run.dart';
import 'style.dart';

class RoundScreen extends StatefulWidget {
  const RoundScreen({
    required this.game,
    required this.restart,
    required this.menu,
    super.key,
  });
  final SharifRushGame game;
  final VoidCallback restart, menu;
  @override
  State<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<RoundScreen> {
  SharifRushGame get game => widget.game;
  final _origins = <int, Offset>{};

  @override
  void initState() {
    super.initState();
    game.phase.addListener(_origins.clear);
  }

  @override
  void didUpdateWidget(RoundScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (game != oldWidget.game) {
      oldWidget.game.phase.removeListener(_origins.clear);
      _origins.clear();
      game.phase.addListener(_origins.clear);
    }
  }

  @override
  void dispose() {
    game.phase.removeListener(_origins.clear);
    super.dispose();
  }

  void _endTouch(PointerEvent event) => _origins.remove(event.pointer);

  void _swipe(PointerMoveEvent event) {
    final origin = _origins[event.pointer];
    if (origin == null || !game.running) return;
    final delta = event.localPosition - origin;
    if (delta.distance < (game.size.x * .065).clamp(14.0, 32.0)) return;
    _endTouch(event); // Only the first crossing per finger and per play phase.
    if (delta.dx.abs() > delta.dy.abs()) {
      game.input(delta.dx < 0 ? Action.left : Action.right);
    } else {
      game.input(delta.dy < 0 ? Action.jump : Action.slide);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (popped, _) {
      if (popped) return;
      if (game.running) {
        game.suspend();
      } else {
        widget.menu();
      }
    },
    child: Stack(
      fit: StackFit.expand,
      children: [
        Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (game.running) _origins[event.pointer] = event.localPosition;
          },
          onPointerMove: _swipe,
          onPointerUp: _endTouch,
          onPointerCancel: _endTouch,
          child: GameWidget<SharifRushGame>(game: game),
        ),
        ValueListenableBuilder(
          valueListenable: game.phase,
          builder: (_, phase, _) {
            if (phase == Phase.running) return _Hud(game);
            return _Result(
              game: game,
              restart: widget.restart,
              menu: widget.menu,
            );
          },
        ),
      ],
    ),
  );
}

class _Hud extends StatelessWidget {
  const _Hud(this.game);
  final SharifRushGame game;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.only(top: 10, left: 10, right: 10),
        child: ValueListenableBuilder(
          valueListenable: game.hud,
          builder: (_, _, _) {
            final run = game.run;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    GameButton(
                      key: const Key('pause'),
                      height: 50,
                      width: 50,
                      radius: 18,
                      onTap: game.suspend,
                      hint: 'توقف',
                      color: paper,
                      child: const Icon(
                        Icons.pause_rounded,
                        color: ink,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: IgnorePointer(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            children: [
                              for (int i = 0; i < 3; i++)
                                Opacity(
                                  opacity: i < run.lives ? 1 : .27,
                                  child: const Emblem(Prop.heart, size: 32),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: IgnorePointer(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: Counter(Prop.coin, '${run.coins}'),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: ink,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(width: 2, color: Colors.white),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        textDirection: TextDirection.ltr,
                        children: [
                          Text('${run.score}', style: number(27, yellow)),
                          const SizedBox(width: 9),
                          Text('امتیاز', style: type(14, Colors.white)),
                          Container(
                            width: 2,
                            height: 20,
                            color: Colors.white30,
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          Text(
                            '${run.distance.floor()} m',
                            style: number(18),
                            textDirection: TextDirection.ltr,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 7),
                IgnorePointer(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: [
                      for (final prop in powers.where(run.active))
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: ink,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Emblem(prop, size: 24),
                                const SizedBox(width: 3),
                                Text(
                                  prop == Prop.shield
                                      ? '1'
                                      : '${run.timers[prop]!.ceil()}s',
                                  style: number(16, cyan),
                                  textDirection: TextDirection.ltr,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (game.banner case final mission?)
                  IgnorePointer(
                    child: Container(
                      margin: const EdgeInsets.only(top: 5),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: mint,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: ink, width: 2),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_rounded,
                              color: ink,
                              size: 19,
                            ),
                            const SizedBox(width: 5),
                            Text('مأموریت کامل شد', style: type(14)),
                            const SizedBox(width: 10),
                            const Emblem(Prop.coin, size: 20),
                            Text(
                              '+${mission.reward}',
                              style: number(18, ink),
                              textDirection: TextDirection.ltr,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    ),
  );
}

class _Result extends StatelessWidget {
  const _Result({
    required this.game,
    required this.restart,
    required this.menu,
  });
  final SharifRushGame game;
  final VoidCallback restart, menu;
  @override
  Widget build(BuildContext context) {
    final run = game.run;
    final ended = run.over;
    return Sheet(
      title: ended ? 'گیر افتادی!' : 'بازی متوقف شد',
      children: [
        if (ended && game.newRecord)
          Center(
            child: Text(
              'رکورد جدید زدی!',
              style: type(21, const Color(0xffbd4b13)),
            ),
          ),
        Container(
          margin: const EdgeInsets.only(top: 6, bottom: 13),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: ink,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              Text(
                ended ? 'امتیاز نهایی' : 'امتیاز فعلی',
                style: type(16, Colors.white),
              ),
              Text('${run.score}', style: number(48, yellow)),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Flexible(
                    child: _stat(Prop.trophy, 'رکورد', game.profile.best),
                  ),
                  Container(width: 1, height: 26, color: Colors.white30),
                  Flexible(child: _stat(Prop.coin, 'این دور', run.coins)),
                ],
              ),
            ],
          ),
        ),
        Text('مأموریت‌های این دور', style: type(17)),
        const SizedBox(height: 5),
        for (int i = 0; i < missions.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  run.completed.contains(i)
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: run.completed.contains(i)
                      ? const Color(0xff15966b)
                      : muted,
                  size: 21,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(missions[i].label, style: type(14)),
                  ),
                ),
                Text(
                  '${min(missions[i].goal, run.progress(i))}/${missions[i].goal}',
                  style: number(16, muted),
                  textDirection: TextDirection.ltr,
                ),
                const SizedBox(width: 12),
                const Emblem(Prop.coin, size: 20),
                Text(
                  '+${missions[i].reward}',
                  style: number(16, ink),
                  textDirection: TextDirection.ltr,
                ),
              ],
            ),
          ),
        const SizedBox(height: 16),
        if (!ended) ...[
          GameButton(
            onTap: game.resumeRun,
            key: const Key('resume'),
            height: 62,
            child: const GameLabel(
              'ادامه بازی',
              icon: Icons.play_arrow_rounded,
              size: 24,
            ),
          ),
          const SizedBox(height: 10),
        ],
        GameButton(
          onTap: restart,
          key: const Key('restart'),
          color: ended ? yellow : cyan,
          child: const GameLabel('شروع دوباره', icon: Icons.refresh_rounded),
        ),
        const SizedBox(height: 10),
        GameButton(
          onTap: menu,
          color: Colors.white,
          key: const Key('menu'),
          child: const GameLabel(
            'منوی اصلی',
            icon: Icons.home_rounded,
            size: 18,
          ),
        ),
      ],
    );
  }

  Widget _stat(Prop prop, String label, int value) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Emblem(prop, size: 29),
        const SizedBox(width: 5),
        Column(
          children: [
            Text(label, style: type(12, Colors.white)),
            Text('$value', style: number(22)),
          ],
        ),
      ],
    ),
  );
}
