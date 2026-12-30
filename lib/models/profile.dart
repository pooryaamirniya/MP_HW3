import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Character {
  const Character(this.name, this.description, this.price);
  final String name, description;
  final int price;
}

const cast = [
  Character('آراد', 'مهندسی کامپیوتر', 0),
  Character('درسا', 'مهندسی برق', 100),
  Character('رادین', 'مهندسی مکانیک', 240),
  Character('نگهبان', 'حراست دانشگاه', 0),
  Character('دکتر دقیق', 'استاد ریاضی', 150),
  Character('مسئول آزمایشگاه', 'دانشکدهٔ شیمی', 300),
];

/// Write each profile as one snapshot so a debit and its unlock travel together.
class Profile extends ChangeNotifier {
  Profile(this._prefs) {
    final raw = _prefs.get(_key);
    if (raw is! String) return;
    final Object? data;
    try {
      data = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (data is! Map<String, dynamic>) return;

    // Keep valid fields even if a partial or older snapshot lacks others.
    if (data['coins'] case int n when n >= 0) coins = n;
    if (data['best'] case int n when n > 0) best = n;
    if (data['sound'] case bool enabled) sound = enabled;
    if (data['leaders'] case List<Object?> scores) {
      leaders.addAll(scores.whereType<int>().where((score) => score > 0));
    }
    if (best > 0 && !leaders.contains(best)) leaders.add(best);
    _rankScores();

    if (data['owned'] case List<Object?> ids) {
      owned.addAll(
        ids.whereType<int>().where((id) => id >= 0 && id < cast.length),
      );
    }
    if (data['runner'] case int id when id < 3 && owned.contains(id)) {
      runner = id;
    }
    if (data['chaser'] case int id when id >= 3 && owned.contains(id)) {
      chaser = id;
    }
    if (data['outfits'] case List<Object?> colors) {
      for (final id in owned) {
        if (id >= colors.length) continue;
        if (colors[id] case int n when n >= 0 && n <= 2) outfits[id] = n;
      }
    }
  }

  static const _key = 'rush.profile.v1';
  final SharedPreferences _prefs;
  int coins = 0, best = 0, runner = 0, chaser = 3;
  final owned = {0, 3};
  final leaders = <int>[];
  final outfits = List.filled(cast.length, 0);
  bool sound = true;
  Future<void> saved = Future.value();

  bool equip(int id) {
    if (id < 0 || id >= cast.length) return false;
    if (!owned.contains(id)) {
      final price = cast[id].price;
      if (coins < price) return false;
      coins -= price;
      owned.add(id);
    }
    if (id < 3) {
      runner = id;
    } else {
      chaser = id;
    }
    _save();
    return true;
  }

  void changeOutfit(int id, int outfit) {
    if (!owned.contains(id) || outfit < 0 || outfit > 2) return;
    outfits[id] = outfit;
    _save();
  }

  void toggleSound() {
    sound = !sound;
    _save();
  }

  void credit(int amount) {
    if (amount <= 0) return;
    coins += amount;
    _save();
  }

  void record(int score) {
    if (score <= 0) return;
    leaders.add(score);
    _rankScores();
    _save();
  }

  void _rankScores() {
    leaders.sort((a, b) => b.compareTo(a));
    if (leaders.length > 5) leaders.length = 5;
    if (leaders.isNotEmpty) best = leaders.first;
  }

  void _save() {
    final data = jsonEncode({
      'best': best,
      'coins': coins,
      'owned': owned.toList(),
      'outfits': outfits,
      'runner': runner,
      'chaser': chaser,
      'sound': sound,
      'leaders': leaders,
    });
    saved = saved
        .then((_) async {
          if (!await _prefs.setString(_key, data)) {
            throw StateError('The local profile could not be saved.');
          }
        })
        .catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(exception: error, stack: stack),
          );
        });
    notifyListeners();
  }
}
