// lib/models.dart

class Game {
  final String id;
  final String homeTeam;
  final String awayTeam;
  final DateTime startTime;

  // Estado/resultado
  bool isFinal;
  String? winnerSide; // 'home' | 'away' | null

  // Marcadores opcionales (para mostrar score si viene de ESPN)
  int? homeScore;
  int? awayScore;

  // NUEVO: datos opcionales de "en vivo" (no rompen nada si faltan)
  int? period; // 1,2,3,4,5(OT)...
  String? displayClock; // "12:34" o "0:00"

  Game({
    required this.id,
    required this.homeTeam,
    required this.awayTeam,
    required this.startTime,
    this.isFinal = false,
    this.winnerSide,
    this.homeScore,
    this.awayScore,
    this.period,
    this.displayClock,
  });

  Game copyWith({
    String? id,
    String? homeTeam,
    String? awayTeam,
    DateTime? startTime,
    bool? isFinal,
    String? winnerSide,
    int? homeScore,
    int? awayScore,
    int? period,
    String? displayClock,
  }) {
    return Game(
      id: id ?? this.id,
      homeTeam: homeTeam ?? this.homeTeam,
      awayTeam: awayTeam ?? this.awayTeam,
      startTime: startTime ?? this.startTime,
      isFinal: isFinal ?? this.isFinal,
      winnerSide: winnerSide ?? this.winnerSide,
      homeScore: homeScore ?? this.homeScore,
      awayScore: awayScore ?? this.awayScore,
      period: period ?? this.period,
      displayClock: displayClock ?? this.displayClock,
    );
  }
}

class UserProfile {
  final String id;
  String nickname;
  String favoriteTeam;
  String? avatarPath;

  /// Juegos acertados (JG) esta semana
  int correct;

  /// Pts ganados esta semana (pool) — si gana la quiniela
  int bonus;

  /// Pts acumulados de todas las semanas
  int poolAccum;

  UserProfile({
    required this.id,
    required this.nickname,
    required this.favoriteTeam,
    this.avatarPath,
    this.correct = 0,
    this.bonus = 0,
    this.poolAccum = 0,
  });
}
