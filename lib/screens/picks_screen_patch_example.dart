import 'package:flutter/material.dart';
import '../services/schedule_numbering.dart';

class GameNumberBadge extends StatefulWidget {
  final int season;
  final int week;
  final String gameId;
  const GameNumberBadge({super.key, required this.season, required this.week, required this.gameId});
  @override
  State<GameNumberBadge> createState() => _GameNumberBadgeState();
}

class _GameNumberBadgeState extends State<GameNumberBadge> {
  int? numVal;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final n = await ScheduleNumbering.numberFor(season: widget.season, week: widget.week, gameId: widget.gameId);
    if (mounted) setState(() => numVal = n);
  }

  @override
  Widget build(BuildContext context) {
    if (numVal == null) return const SizedBox.shrink();
    return Positioned(
      top: 6,
      right: 6,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text('#$numVal', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
