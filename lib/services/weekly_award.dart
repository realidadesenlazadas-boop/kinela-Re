class WeeklyAward {
  static const weeklyBonus = 150;

  static bool isWeekComplete(Iterable<Game> games) {
    return games.isNotEmpty && games.every((g) => g.isFinal == true);
  }

  static Map<String, int> computeWinnersBonus(List<PlayerWeek> rows) {
    if (rows.isEmpty) return {};
    final maxCorrect = rows.map((e) => e.correctPicks).fold<int>(0, (a, b) => a > b ? a : b);
    final winners = rows.where((e) => e.correctPicks == maxCorrect).map((e) => e.playerId).toList();
    final bonusEach = weeklyBonus;
    return { for (final id in winners) id: bonusEach };
  }
}

class Game { final bool isFinal; Game(this.isFinal); }
class PlayerWeek { final String playerId; final int correctPicks; PlayerWeek(this.playerId, this.correctPicks); }
