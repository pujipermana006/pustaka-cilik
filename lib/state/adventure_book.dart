import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String dayKey(DateTime day) => day.toIso8601String().split('T').first;

class AdventureBook extends ChangeNotifier {
  AdventureBook(this.id, this.prefs) {
    final raw = prefs?.getString(key);
    if (raw != null) {
      try {
        final parsed = jsonDecode(raw);
        if (parsed is Map<String, dynamic>) data = parsed;
      } on FormatException {
        data = {};
      }
    }
  }
  final String id;
  final SharedPreferences? prefs;
  String get key => 'pustaka_cilik.adventure.v1.$id';
  Map<String, dynamic> data = {};
  String get today => dayKey(DateTime.now());
  int value(String name) => data[name] is int ? data[name] as int : 0;
  int get coins => value('coins');
  int get wins => value('wins');
  int get limit => value('limit');
  int get seconds => value('time.$today');
  bool get locked => limit > 0 && seconds >= limit * 60;
  int get todayWins => value('day.$today');
  bool get chestReady => todayWins >= 3 && data['claimed'] != today;
  int get stickers => value('stickers');
  void rememberDifficulty(String game, int round, int mistakes) {
    data['help.$game'] = mistakes >= 2 ? 1 : 0;
    data['repeat.$game'] = round;
  }

  int done(String activity) => value('done.$activity');
  int get companion => value('companion');
  bool equipped(String name) => data['wear.$name'] == true;
  bool owned(String name) => data['own.$name'] == true;
  Future<void> logTime(int elapsed) {
    data['time.$today'] = seconds + elapsed;
    return save(notify: false);
  }

  Future<void> save({bool notify = true}) async {
    if (notify) notifyListeners();
    await prefs?.setString(key, jsonEncode(data));
  }

  Future<void> setValue(String name, int v) {
    data[name] = v;
    return save();
  }

  Future<void> finish(String activity, {String? skill}) {
    for (final field in [
      'wins',
      'coins',
      'day.$today',
      'done.$activity',
      if (skill != null) 'skill.$skill',
    ]) {
      data[field] = value(field) + 1;
    }

    final cutoff = dayKey(DateTime.now().subtract(const Duration(days: 8)));
    data.removeWhere(
      (k, v) =>
          (k.startsWith('day.') || k.startsWith('time.')) &&
          k.split('.').last.compareTo(cutoff) < 0,
    );
    return save();
  }

  Future<void> chest() async {
    if (!chestReady) return;
    data['claimed'] = today;
    data['coins'] = coins + 3;
    if (stickers < 6) data['stickers'] = stickers + 1;
    await save();
  }

  Future<void> toggle(String name, int price) async {
    if (!owned(name)) {
      if (coins < price) return;
      data['coins'] = coins - price;
      data['own.$name'] = true;
    }
    data['wear.$name'] = !equipped(name);
    await save();
  }

  Future<void> reset() async {
    data = {'limit': limit, 'time.$today': seconds};
    await save();
  }
}
