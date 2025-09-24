// lib/state.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models.dart';
import 'services/espn_service.dart' as espn;

class AppState extends ChangeNotifier {
  late SharedPreferences _prefs;

  // -------- Semana / juegos --------
  int weekNumber = 1;
  final List<Game> games = [];

  // -------- Usuario actual --------
  UserProfile current = UserProfile(
    id: 'local',
    nickname: 'Invitado',
    favoriteTeam: 'Sin equipo',
    correct: 0,
    bonus: 0,
    poolAccum: 0,
  );

  /// Picks del usuario actual: gameId -> 'home'|'away'
  final Map<String, String> picks = {};

  /// Picks de otros usuarios (simulado)
  /// userId -> (gameId -> 'home'|'away')
  final Map<String, Map<String, String>> othersPicks = {};

  /// Otros usuarios (simulado)
  final List<UserProfile> others = [
    UserProfile(id: 'u2', nickname: 'Ana', favoriteTeam: 'Dallas', correct: 7),
    UserProfile(
        id: 'u3', nickname: 'Luis', favoriteTeam: 'San Francisco', correct: 6),
    UserProfile(
        id: 'u4', nickname: 'Kari', favoriteTeam: 'Kansas City', correct: 5),
  ];

  // -------- Flujo de edición/guardado --------
  bool hasSavedOnce = false;
  bool _editingEnabled = true;
  bool get editingEnabled => _editingEnabled;

  void _setEditing(bool v) {
    _editingEnabled = v;
    notifyListeners();
  }

  void startEditing() {
    if (weekLocked) return;
    _setEditing(true);
  }

  bool get currentPlayed => picks.isNotEmpty;

  // =========================================================
  // CARGA INICIAL
  // =========================================================
  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();

    // Perfil
    final nick = _prefs.getString('nickname');
    final team = _prefs.getString('favoriteTeam');
    final avatar = _prefs.getString('avatarPath');
    final correct = _prefs.getInt('correct') ?? 0;
    final bonus = _prefs.getInt('bonus') ?? 0;
    final poolAccum = _prefs.getInt('poolAccum') ?? 0;

    if (nick != null) current.nickname = nick;
    if (team != null) current.favoriteTeam = team;
    if (avatar != null) current.avatarPath = avatar;
    current
      ..correct = correct
      ..bonus = bonus
      ..poolAccum = poolAccum;

    weekNumber = _prefs.getInt('weekNumber') ?? 1;

    // Picks guardados
    final raw = _prefs.getString('picks');
    if (raw != null) {
      final map = (jsonDecode(raw) as Map).cast<String, String>();
      picks
        ..clear()
        ..addAll(map);
    }

    hasSavedOnce = _prefs.getBool('hasSavedOnce') ?? false;
    _editingEnabled = _prefs.getBool('editingEnabled') ?? true;

    // Juegos seed (placeholder) por si no hay internet en el primer arranque
    if (games.isEmpty) {
      final now = DateTime.now().toUtc();
      games.addAll([
        Game(
            id: 'g1',
            homeTeam: 'Philadelphia Eagles',
            awayTeam: 'Dallas Cowboys',
            startTime: now.add(const Duration(hours: 6))),
        Game(
            id: 'g2',
            homeTeam: 'San Francisco 49ers',
            awayTeam: 'Seattle Seahawks',
            startTime: now.add(const Duration(hours: 9))),
        Game(
            id: 'g3',
            homeTeam: 'Kansas City Chiefs',
            awayTeam: 'Baltimore Ravens',
            startTime: now.add(const Duration(hours: 12))),
        Game(
            id: 'g4',
            homeTeam: 'Buffalo Bills',
            awayTeam: 'NY Jets',
            startTime: now.add(const Duration(hours: 15))),
        Game(
            id: 'g5',
            homeTeam: 'Detroit Lions',
            awayTeam: 'Green Bay Packers',
            startTime: now.add(const Duration(hours: 18))),
      ]);
    }

    // Simular picks de otros (ocultos hasta kickoff)
    for (final u in others) {
      othersPicks[u.id] = {
        for (final g in games)
          g.id: (g.id.hashCode ^ u.id.hashCode).isEven ? 'home' : 'away'
      };
    }

    notifyListeners();
  }

  // =========================================================
  // PERFIL / PERSISTENCIA
  // =========================================================
  Future<void> saveProfile(
      {String? nickname, String? favoriteTeam, String? avatarPath}) async {
    if (nickname != null) current.nickname = nickname;
    if (favoriteTeam != null) current.favoriteTeam = favoriteTeam;
    if (avatarPath != null) current.avatarPath = avatarPath;

    await _prefs.setString('nickname', current.nickname);
    await _prefs.setString('favoriteTeam', current.favoriteTeam);
    if (current.avatarPath != null) {
      await _prefs.setString('avatarPath', current.avatarPath!);
    }
    notifyListeners();
  }

  Future<void> setWeek(int w) async {
    weekNumber = w;
    await _prefs.setInt('weekNumber', w);
    notifyListeners();
  }

  Future<void> savePicks() async {
    await _prefs.setString('picks', jsonEncode(picks));
  }

  // =========================================================
  // LOCKS
  // =========================================================
  DateTime? get earliestStartUtc {
    if (games.isEmpty) return null;
    DateTime earliest = games.first.startTime;
    for (final g in games) {
      if (g.startTime.isBefore(earliest)) earliest = g.startTime;
    }
    return earliest;
  }

  bool get weekLocked {
    final e = earliestStartUtc;
    if (e == null) return false;
    final now = DateTime.now().toUtc();
    return now.isAfter(e.subtract(const Duration(minutes: 5)));
  }

  bool isLocked(Game g) => weekLocked;
  bool canTapPicks(Game g) => editingEnabled && !isLocked(g);

  Future<bool> saveMyPicksWithValidation() async {
    final missing = games.where((g) => picks[g.id] == null).toList();
    if (missing.isNotEmpty) return false;

    await savePicks();
    hasSavedOnce = true;
    await _prefs.setBool('hasSavedOnce', true);

    _setEditing(false);
    await _prefs.setBool('editingEnabled', false);
    return true;
  }

  Future<void> enableEditAgain() async {
    if (weekLocked) return;
    _setEditing(true);
    await _prefs.setBool('editingEnabled', true);
  }

  void pick(String gameId, String side) {
    if (!_editingEnabled) return;
    picks[gameId] = side;
    notifyListeners();
  }

  List<Game> missingGamesForCurrent() {
    return games.where((g) => picks[g.id] == null).toList();
  }

  // =========================================================
  // TABLA / GANADOR / RÁNKING
  // =========================================================
  List<UserProfile> get leaderboard {
    final list = [current, ...others];
    list.sort((a, b) {
      final byCorrect = b.correct.compareTo(a.correct);
      if (byCorrect != 0) return byCorrect;
      return b.bonus.compareTo(a.bonus);
    });
    return list;
  }

  List<UserProfile> get publicBoardUsers => leaderboard;

  int get leaderPoints => leaderboard.isEmpty ? 0 : leaderboard.first.correct;
  int get secondPoints => leaderboard.length < 2 ? -1 : leaderboard[1].correct;

  String? pickSideFor(String userId, Game g) {
    if (userId == current.id) return picks[g.id];
    if (!weekLocked) return null;
    return othersPicks[userId]?[g.id];
  }

  bool? isHit(String userId, Game g) {
    if (g.winnerSide == null || !g.isFinal) return null;
    final p = pickSideFor(userId, g);
    if (p == null) return null;
    return p == g.winnerSide;
  }

  // =========================================================
  // RESULTADOS / PUNTOS
  // =========================================================
  void setGameWinner(String gameId, String winnerSide) {
    final g = games.firstWhere((e) => e.id == gameId);
    g.winnerSide = winnerSide;
    g.isFinal = true;
    _recomputeTotalsAndPool();
    notifyListeners();
  }

  void clearGameWinner(String gameId) {
    final g = games.firstWhere((e) => e.id == gameId);
    g.winnerSide = null;
    g.isFinal = false;
    _recomputeTotalsAndPool();
    notifyListeners();
  }

  void _recomputeTotalsAndPool() {
    int totalHits(String userId) {
      int t = 0;
      for (final g in games) {
        if (g.isFinal && g.winnerSide != null) {
          final p = pickSideFor(userId, g);
          if (p != null && p == g.winnerSide) t++;
        }
      }
      return t;
    }

    current.correct = totalHits(current.id);
    for (final u in others) {
      u.correct = totalHits(u.id);
    }

    // Pool semanal: 150 * (participantes - 1)
    final participants = 1 + others.length;
    final computedPool = 150 * ((participants > 0) ? (participants - 1) : 0);

    final board = leaderboard;
    final top = board.isNotEmpty ? board.first.correct : 0;
    final winners = board.where((u) => u.correct == top && top > 0).toList();

    for (final u in [current, ...others]) {
      u.bonus = 0;
    }
    if (winners.isNotEmpty && computedPool > 0) {
      final share = (computedPool / winners.length).round();
      for (final w in winners) {
        w.bonus = share;
        w.poolAccum += share;
      }
    }

    _prefs.setInt('correct', current.correct);
    _prefs.setInt('bonus', current.bonus);
    _prefs.setInt('poolAccum', current.poolAccum);
  }

  // =========================================================
  // ESPN (sin perder picks)
  // =========================================================

  // Normaliza nombres para llaves robustas
  String _normTeam(String t) =>
      t.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  String _matchKey(Game g) =>
      '${_normTeam(g.awayTeam)}__vs__${_normTeam(g.homeTeam)}';

  Future<void> syncWeekFromEspn({int? seasonType, int? week, int? year}) async {
    try {
      final data = await espn.fetchScoreboard(
        seasonType: seasonType,
        week: week,
        year: year,
      );
      final newList = espn.parseGames(data);
      if (newList.isEmpty) return;

      // Copias de seguridad
      final oldGames = List<Game>.from(games);
      final oldPicks = Map<String, String>.from(picks);

      // Índices por llave de partido
      final oldKeyById = <String, String>{};
      final oldById = <String, Game>{};
      for (final g in oldGames) {
        oldById[g.id] = g;
        oldKeyById[g.id] = _matchKey(g);
      }
      final newIdByKey = <String, String>{};
      for (final g in newList) {
        newIdByKey[_matchKey(g)] = g.id;
      }

      // Remap de picks (si cambia el id en ESPN, buscamos por llave)
      final remapped = <String, String>{};
      oldPicks.forEach((oldId, side) {
        final oldKey = oldKeyById[oldId];
        if (oldKey == null) return;
        final newId = newIdByKey[oldKey];
        if (newId != null) {
          remapped[newId] = side; // trasladamos el pick al nuevo id
        } else {
          // Si ESPN no trae ese partido (cambios raros), mantenemos el id anterior
          remapped[oldId] = side;
        }
      });

      // Reemplazamos juegos por los nuevos
      games
        ..clear()
        ..addAll(newList);

      // Reemplazamos picks por los remapeados
      picks
        ..clear()
        ..addAll(remapped);

      // Re-simulamos picks de otros con nuevos ids (esto no afecta tus picks)
      othersPicks.clear();
      for (final u in others) {
        othersPicks[u.id] = {
          for (final g in games)
            g.id: (g.id.hashCode ^ u.id.hashCode).isEven ? 'home' : 'away'
        };
      }

      // Recalcula totales por si vinieron marcadores/ganadores
      _recomputeTotalsAndPool();
      notifyListeners();

      // Persistimos tus picks remapeados
      await savePicks();
    } catch (_) {
      // Silencio: si falla, dejamos datos locales
    }
  }

  // =========================================================
  // UTILIDADES VISUALES
  // =========================================================
  String recordFor(String team) => '0-0-0';

  String abbr(String team) {
    switch (team) {
      case 'San Francisco':
      case 'San Francisco 49ers':
        return 'SF';
      case 'Kansas City':
      case 'Kansas City Chiefs':
        return 'KC';
      case 'Green Bay':
      case 'Green Bay Packers':
        return 'GB';
      case 'NY Jets':
        return 'NYJ';
      case 'NY Giants':
        return 'NYG';
      case 'LA Rams':
        return 'LAR';
      case 'LA Chargers':
        return 'LAC';
      case 'New England':
      case 'New England Patriots':
        return 'NE';
      default:
        final parts = team.split(' ');
        if (parts.length == 1) {
          return team.substring(0, team.length >= 2 ? 2 : 1).toUpperCase();
        }
        return parts
            .map((e) => e.isNotEmpty ? e[0] : '')
            .take(3)
            .join()
            .toUpperCase();
    }
  }

  String? logoFor(String team) {
    final key = team.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    return 'assets/logos/$key.png';
  }

  List<String> logoPaths(String team) {
  final t = team.trim();
  final parts = t.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  final city = parts.length >= 2 ? parts.sublist(0, parts.length - 1).join(' ') : '';
  final nick = parts.isNotEmpty ? parts.last : '';

  // Normalizador que conserva dígitos (49ers)
  String hs(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  // Mapa de casos especiales (LA/NY → nombres completos)
  final specialCases = <String, String>{
    'nyjets': 'newyorkjets',
    'nygiants': 'newyorkgiants',
    'larams': 'losangelesrams',
    'lachargers': 'losangeleschargers',
  };

  final baseKey = hs(t);
  final maybeAlias = specialCases[baseKey];

  final candidates = <String>[
    if (maybeAlias != null) 'assets/logos/$maybeAlias.png',
    if (maybeAlias != null) 'assets/logos/$maybeAlias.jpg',
    'assets/logos/${hs(city+nick)}.png',
    'assets/logos/${hs(city+nick)}.jpg',
    if (city.isNotEmpty) 'assets/logos/${hs(city)}.png',
    if (nick.isNotEmpty) 'assets/logos/${hs(nick)}.png',
    'assets/logos/${hs(t)}.png',
    if (city.isNotEmpty) 'assets/logos/${hs(city)}.jpg',
    if (nick.isNotEmpty) 'assets/logos/${hs(nick)}.jpg',
    'assets/logos/${hs(t)}.jpg',
  ];
  // Quitar duplicados preservando orden
  final seen = <String>{};
  return [for (final c in candidates) if (seen.add(c)) c];
}

  String shortTeamLabel(String team) {
    final t = team.trim();
    final parts = t.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      final city = parts.sublist(0, parts.length - 1).join(' ');
      final nick = parts.last;
      final candidates = [city, nick, t]
        ..sort((a, b) => a.length.compareTo(b.length));
      final pick = candidates.first;
      if (pick.length > 12) return abbr(team);
      return pick;
    }
    if (t.length > 12) return abbr(team);
    return t;
  }
}
