import '../services/schedule_numbering.dart';

Future<List<T>> sortByFixedNumber<T>({
  required int season,
  required int week,
  required List<T> items,
  required String Function(T) gameIdOf,
}) async {
  final numbers = <String, int>{};
  for (final it in items) {
    final id = gameIdOf(it);
    final n = await ScheduleNumbering.numberFor(season: season, week: week, gameId: id) ?? 9999;
    numbers[id] = n;
  }
  items.sort((a, b) => (numbers[gameIdOf(a)]!).compareTo(numbers[gameIdOf(b)]!));
  return items;
}
