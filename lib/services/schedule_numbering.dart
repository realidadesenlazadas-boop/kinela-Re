import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class ScheduleNumbering {
  static const _ns = 'kinela_schedule_numbers_v1:';

  static Future<void> ensureNumbersForWeek({
    required int season,
    required int week,
    required List<String> gameIdsInOrder,
  }) async {
    final key = '$_ns$season:$week';
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw != null) return;
    final map = <String, int>{};
    for (var i = 0; i < gameIdsInOrder.length; i++) {
      map[gameIdsInOrder[i]] = i + 1;
    }
    await prefs.setString(key, json.encode(map));
  }

  static Future<int?> numberForGameId({
    required int season,
    required int week,
    required String gameId,
  }) async {
    final key = '$_ns$season:$week';
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return null;
    final map = (json.decode(raw) as Map<String, dynamic>).map(
      (k, v) => MapEntry(k, (v as num).toInt()),
    );
    return map[gameId];
  }

  static Future<int?> numberFor({
    required int season,
    required int week,
    required String gameId,
  }) {
    return numberForGameId(season: season, week: week, gameId: gameId);
  }
}
