import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../state.dart';

class WeeklyArchive {
  static const _ns = 'kinela_weekly_archive_v1:';

  /// Guarda un snapshot JSON de la tabla cuando todos los juegos han finalizado.
  /// Idempotente: si ya existe, no hace nada.
  static Future<void> saveIfComplete(AppState state) async {
    final games = state.games;
    if (games.isEmpty) return;
    final allFinal = games.every((g) => g.isFinal == true);
    if (!allFinal) return;

    final season = DateTime.now().year;
    final week = state.weekNumber;
    final key = '$_ns$season:$week';

    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString(key) != null) return;

    final users = state.leaderboard;
    final data = {
      'season': season,
      'week': week,
      'savedAt': DateTime.now().toIso8601String(),
      'leaderPoints': state.leaderPoints,
      'rows': [
        for (final u in users) {
          'id': u.id,
          'nickname': u.nickname,
          'correct': u.correct,
          'bonus': u.bonus,
        }
      ],
    };
    await prefs.setString(key, json.encode(data));
  }
}
