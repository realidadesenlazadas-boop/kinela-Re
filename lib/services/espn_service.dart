// lib/services/espn_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models.dart';

class EspnService {
  static Future<Map<String, dynamic>> fetchScoreboard({
    int? seasonType,
    int? week,
    int? year,
  }) async {
    final base = Uri.parse(
        'https://site.api.espn.com/apis/site/v2/sports/football/nfl/scoreboard');

    final params = <String, String>{};
    if (seasonType != null) params['seasontype'] = seasonType.toString();
    if (week != null) params['week'] = week.toString();
    if (year != null) params['year'] = year.toString();

    final url = params.isEmpty ? base : base.replace(queryParameters: params);
    final res = await http.get(url, headers: {'accept': 'application/json'});
    if (res.statusCode != 200) {
      throw Exception('ESPN error ${res.statusCode}: ${res.body}');
    }
    return jsonDecode(res.body) as Map<String, dynamic>;
  }
}

// ---- Wrapper retrocompatible ----
// Permite seguir llamando espn.fetchScoreboard(...) desde state.dart
Future<Map<String, dynamic>> fetchScoreboard({
  int? seasonType,
  int? week,
  int? year,
}) {
  return EspnService.fetchScoreboard(
    seasonType: seasonType,
    week: week,
    year: year,
  );
}

/// Convierte el JSON de ESPN en una lista de Game
List<Game> parseGames(Map<String, dynamic> data) {
  final events = (data['events'] as List?) ?? const [];
  final out = <Game>[];

  for (final e in events) {
    final competitions = (e['competitions'] as List?) ?? const [];
    if (competitions.isEmpty) continue;
    final comp = competitions.first as Map<String, dynamic>;

    final status = (comp['status'] ?? {}) as Map<String, dynamic>;
    final type = (status['type'] ?? {}) as Map<String, dynamic>;
    final state = (type['state'] ?? '') as String; // 'pre', 'in', 'post'
    final completed = (type['completed'] ?? false) as bool;
    final isFinal = state == 'post' || completed == true;

    // periodo y reloj (si vienen)
    final period =
        (status['period'] is num) ? (status['period'] as num).toInt() : null;
    final displayClock = status['displayClock']?.toString();

    final competitors = (comp['competitors'] as List?) ?? const [];
    String? homeTeam;
    String? awayTeam;
    String? winnerSide;
    int? homeScore;
    int? awayScore;

    for (final c in competitors) {
      final cm = c as Map<String, dynamic>;
      final side = (cm['homeAway'] ?? '') as String; // 'home'|'away'
      final team = ((cm['team'] ?? {}) as Map)['displayName']?.toString();
      final won = (cm['winner'] ?? false) as bool;
      final scrStr = (cm['score']?.toString());

      if (side == 'home') {
        homeTeam = team;
        homeScore = int.tryParse(scrStr ?? '');
      }
      if (side == 'away') {
        awayTeam = team;
        awayScore = int.tryParse(scrStr ?? '');
      }
      if (won == true) winnerSide = side;
    }

    final dateIso = (e['date'] ?? comp['date'] ?? '') as String?;
    final id = (e['id'] ?? comp['id'] ?? '').toString();

    if ((homeTeam ?? '').isNotEmpty &&
        (awayTeam ?? '').isNotEmpty &&
        id.isNotEmpty) {
      out.add(
        Game(
          id: id,
          homeTeam: homeTeam ?? 'HOME',
          awayTeam: awayTeam ?? 'AWAY',
          startTime: DateTime.tryParse(dateIso ?? '')?.toUtc() ??
              DateTime.now().toUtc(),
          isFinal: isFinal,
          winnerSide: winnerSide,
          homeScore: homeScore,
          awayScore: awayScore,
          period: period,
          displayClock: displayClock,
        ),
      );
    }
  }

  return out;
}
