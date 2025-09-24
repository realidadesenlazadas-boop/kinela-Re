// lib/screens/leaderboard_screen.dart
import 'package:flutter/material.dart';
import 'winner_screen.dart';

class LeaderboardScreen extends StatelessWidget {
  static const route = '/leaderboard';
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const WinnerScreen();
  }
}
