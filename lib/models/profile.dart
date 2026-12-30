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
    final raw = _prefs.getString(_key);
    if (raw == null) return;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    coins = map['coins'] as int;
    best = map['best'] as int;
    sound = map['sound'] as bool;
    leaders.addAll((map['leaders'] as List).cast<int>());
    owned.addAll((map['owned'] as List).cast<int>());
    runner = map['runner'] as int;
    chaser = map['chaser'] as int;
    final savedOutfits = map['outfits'] as List?;
    if (savedOutfits != null && savedOutfits.length == cast.length) {
      outfits.setAll(0, savedOutfits.cast<int>());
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
    if (score > best) best = score;
    leaders.add(score);
    leaders.sort((a, b) => b.compareTo(a));
    if (leaders.length > 5) leaders.removeLast();
    _save();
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
