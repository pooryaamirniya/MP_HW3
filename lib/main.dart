import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game/sharif_rush_game.dart';
import 'models/profile.dart';
import 'ui/menu.dart';
import 'ui/round.dart';
import 'ui/style.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final (name, file) in const [
      ('Vazirmatn', 'vazirmatn-OFL.txt'),
      ('Lilita One', 'lilitaone-OFL.txt'),
      ('Google Material Icons', 'materialicons_license.txt'),
    ]) {
      final text = await rootBundle.loadString('assets/fonts/$file');
      yield LicenseEntryWithLineBreaks([name], text);
    }
  });
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  final prefs = await SharedPreferences.getInstance();
  runApp(RushApp(profile: Profile(prefs)));
}

class RushApp extends StatelessWidget {
  const RushApp({required this.profile, super.key});
  final Profile profile;

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Sharif Rush',
    theme: ThemeData(
      fontFamily: 'Vazir',
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: ink),
    ),
    home: Directionality(
      textDirection: TextDirection.rtl,
      child: _Home(profile),
    ),
  );
}

class _Home extends StatefulWidget {
  const _Home(this.profile);
  final Profile profile;
  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> with WidgetsBindingObserver {
  SharifRushGame? game;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) game?.suspend();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void start() {
    game?.leave();
    setState(() => game = SharifRushGame(widget.profile));
  }

  void menu() {
    game?.leave();
    setState(() => game = null);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ink,
    body: Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).height * .71,
        ),
        child: game == null
            ? Menu(profile: widget.profile, start: start)
            : RoundScreen(
                key: ObjectKey(game),
                game: game!,
                restart: start,
                menu: menu,
              ),
      ),
    ),
  );
}
