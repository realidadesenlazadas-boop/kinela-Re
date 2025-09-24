// lib/screens/groups_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';

class GroupsScreen extends StatelessWidget {
  static const route = '/groups';
  const GroupsScreen({super.key});

  // Divisiones → equipos
  Map<String, List<String>> get divisions => const {
        'AFC Este': [
          'Buffalo Bills',
          'Miami Dolphins',
          'NY Jets',
          'New England Patriots'
        ],
        'AFC Norte': [
          'Baltimore Ravens',
          'Cincinnati Bengals',
          'Cleveland Browns',
          'Pittsburgh Steelers'
        ],
        'AFC Sur': [
          'Houston Texans',
          'Indianapolis Colts',
          'Jacksonville Jaguars',
          'Tennessee Titans'
        ],
        'AFC Oeste': [
          'Kansas City Chiefs',
          'LA Chargers',
          'Las Vegas Raiders',
          'Denver Broncos'
        ],
        'NFC Este': [
          'Philadelphia Eagles',
          'Dallas Cowboys',
          'NY Giants',
          'Washington Commanders'
        ],
        'NFC Norte': [
          'Detroit Lions',
          'Green Bay Packers',
          'Chicago Bears',
          'Minnesota Vikings'
        ],
        'NFC Sur': [
          'Tampa Bay Buccaneers',
          'New Orleans Saints',
          'Atlanta Falcons',
          'Carolina Panthers'
        ],
        'NFC Oeste': [
          'San Francisco 49ers',
          'Seattle Seahawks',
          'LA Rams',
          'Arizona Cardinals'
        ],
      };

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final neon = Theme.of(context).colorScheme.primary;

    Widget miniLogo(String team) {
      final paths = state.logoPaths(team);

      Widget fallback() => Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white10,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Text(
              state.abbr(team),
              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900),
            ),
          );

      Widget buildAttempt(int idx) {
        if (idx >= paths.length) return fallback();
        return ClipOval(
          child: Image.asset(
            paths[idx],
            width: 22,
            height: 22,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => buildAttempt(idx + 1),
          ),
        );
      }

      return buildAttempt(0);
    }

    Widget teamChip(String team) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            miniLogo(team),
            const SizedBox(width: 8),
            Text(team, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(width: 8),
            Text(state.recordFor(team),
                style: const TextStyle(color: Colors.white60, fontSize: 12)),
          ],
        ),
      );
    }

    Widget divisionCard(String title, List<String> teams) {
      return Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Título con leve efecto
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: neon.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                        color: neon.withValues(alpha: .18),
                        blurRadius: 18,
                        spreadRadius: 1),
                  ],
                ),
                child: Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 12),
              // Lista “en línea” (Wrap)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [for (final t in teams) teamChip(t)],
              ),
            ],
          ),
        ),
      );
    }

    final items = divisions.entries.toList();

    // Tarjetas a lo ancho (ya implementado)
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: items.length,
      itemBuilder: (_, i) => divisionCard(items[i].key, items[i].value),
    );
  }
}
