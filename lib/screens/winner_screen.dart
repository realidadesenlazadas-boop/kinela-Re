// lib/screens/winner_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';
import '../models.dart';

class WinnerScreen extends StatelessWidget {
  static const route = '/winner';
  const WinnerScreen({super.key});

  ImageProvider? _avatarProvider(String? path) {
    if (path == null || path.isEmpty) return null;
    try {
      final f = File(path);
      if (f.existsSync()) return FileImage(f);
    } catch (_) {}
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final neon = Theme.of(context).colorScheme.primary;

    final users = state.leaderboard;
    final participants = 1 + state.others.length;
    // Nuevo cálculo del pool semanal: total = 100 * (participantes - 1)
    final pool = 150 * ((participants > 0) ? (participants - 1) : 0);

    // Para marcar al/los últimos con carita triste
    int minCorrect = users.isEmpty
        ? 0
        : users.map((u) => u.correct).reduce((a, b) => a < b ? a : b);

    return Column(
      children: [
        // Pool semanal arriba a la derecha
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(
            children: [
              const Text('Jugadores',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: neon.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text('Pool semana: $pool pts'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: users.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) {
              final UserProfile u = users[i];
              final rank = i + 1;

              final bool hasPicks = (u.id == state.current.id)
                  ? state.picks.isNotEmpty
                  : (state.othersPicks[u.id]?.isNotEmpty ?? false);


              // Colores y medalla
              Color? edge;
              Widget? crown;
              if (rank == 1) {
                edge = const Color(0xFFFFD54F); // dorado suave
                crown = const Icon(Icons.workspace_premium,
                    size: 18, color: Color(0xFFFFD54F));
              } else if (rank == 2) {
                edge = const Color(0xFFB0BEC5); // plateado
              } else {
                edge = Colors.white12;
              }

              final isLast = u.correct == minCorrect;

              return Stack(
                children: [
                  ListTile(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                      side: BorderSide(color: hasPicks ? neon : edge),
                    ),
                    tileColor: Theme.of(context).cardColor,
                    leading: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          backgroundImage: _avatarProvider(u.avatarPath),
                          child: (u.avatarPath == null)
                              ? Text(u.nickname.substring(0, 1))
                              : null,
                        ),
                        Positioned(
                          right: -8,
                          bottom: -8,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: edge.withValues(alpha: .25),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text('#$rank',
                                style: const TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.w900)),
                          ),
                        ),
                        if (isLast)
                          const Positioned(
                            left: -10,
                            bottom: -6,
                            child: Text('😞', style: TextStyle(fontSize: 16)),
                          ),
                      ],
                    ),
                    title: Row(
                      children: [
                        if (crown != null) ...[crown, const SizedBox(width: 6)],
                        Expanded(
                            child: Text(u.nickname,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800))),
                      ],
                    ),
                    // Reorganización solicitada:
                    // - Izquierda (debajo del nombre): JG (aciertos) y Pts de la semana
                    // - Derecha (trailing): solo Acum total
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasPicks)
                          Container(padding: const EdgeInsets.symmetric(horizontal:8, vertical:2), decoration: BoxDecoration(color: neon.withValues(alpha: .18), borderRadius: BorderRadius.circular(8), border: Border.all(color: neon.withValues(alpha: .6))), child: const Text('Jugando', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900))),
                        Text('JG: ${u.correct}',
                            style: const TextStyle(color: Colors.white70)),
                        Text('Pts (semana): ${u.bonus}',
                            style: const TextStyle(color: Colors.white70)),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Acum: ${u.poolAccum}',
                            style:
                                const TextStyle(fontWeight: FontWeight.w800)),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }
}
