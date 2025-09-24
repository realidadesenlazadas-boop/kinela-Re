// lib/screens/table_full_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state.dart';

class TableFullScreen extends StatelessWidget {
  static const route = '/table_full';
  const TableFullScreen({super.key});

  ImageProvider? _avatar(String? path) {
    if (path == null || path.isEmpty) return null;
    try {
      final f = File(path);
      if (f.existsSync()) return FileImage(f);
    } catch (_) {}
    return null;
  }

  // Logo + badge l/v (logo aún más grande, badge más chico)
  Widget _miniLogoWithBadge(BuildContext context,
      {required String team, required String? side, double size = 36}) {
    final state = context.read<AppState>();
    final paths = state.logoPaths(team);

    Widget logoAttempt(int idx) {
      if (idx >= paths.length) {
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white10,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white24),
          ),
          child: Text(
            state.abbr(team),
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900),
          ),
        );
      }
      return ClipOval(
        child: Image.asset(
          paths[idx],
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => logoAttempt(idx + 1),
        ),
      );
    }

    final lv = (side == 'home')
        ? 'l'
        : (side == 'away')
            ? 'v'
            : null;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        logoAttempt(0),
        if (lv != null)
          Positioned(
            right: -3,
            bottom: -3,
            child: Container(
              width: 13,
              height: 13,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: (lv == 'l' ? Colors.blueAccent : const Color(0xFFFFFF00))
                    .withValues(alpha: .95),
                shape: BoxShape.circle,
                border: Border.all(
                    color: Colors.black.withValues(alpha: .5), width: .5),
              ),
              child: Text(
                lv,
                style: const TextStyle(
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    color: Colors.black),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final neon = Theme.of(context).colorScheme.primary;

    final all = state.publicBoardUsers;
    final games = state.games;
    final users = all.where((u){
      final map = (u.id == state.current.id) ? state.picks : (state.othersPicks[u.id] ?? {});
      return games.isNotEmpty && map.length >= games.length;
    }).toList();

    const double cellW = 72; // más ancho para logos más grandes

    // Cabeceras compactas bien alineadas
    List<DataColumn> columns = [
      const DataColumn(
          label: SizedBox(width: 32, child: Center(child: Text('#')))),
      const DataColumn(label: SizedBox(width: 180, child: Text('Jugador'))),
      const DataColumn(
          label: SizedBox(width: 56, child: Center(child: Text('JG')))),
    ];

    for (int i = 0; i < games.length; i++) {
      columns.add(
        DataColumn(
          label: SizedBox(
            width: cellW,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text('${i + 1}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text('${games[i].awayTeam}-${games[i].homeTeam}',
                      style: const TextStyle(fontSize: 10),
                      textAlign: TextAlign.center),
                ],
            ),
          ),
        ),
      );
    }

    // Filas
    List<DataRow> rows = [];
    for (int idx = 0; idx < users.length; idx++) {
      final u = users[idx];
      final pickMap = (u.id == state.current.id)
          ? state.picks
          : (state.othersPicks[u.id] ?? {});
      final cells = <DataCell>[
        DataCell(SizedBox(width: 32, child: Center(child: Text('${idx + 1}')))),
        DataCell(Row(
          children: [
            CircleAvatar(
              radius: 12,
              backgroundImage: _avatar(u.avatarPath),
              child: (u.avatarPath == null)
                  ? Text(u.nickname.substring(0, 1))
                  : null,
            ),
            const SizedBox(width: 8),
            Expanded(
                child: Text(u.nickname,
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
          ],
        )),
        DataCell(SizedBox(
            width: 56,
            child: Center(
                child: Text('${u.correct}',
                    style: const TextStyle(fontWeight: FontWeight.w800))))),
      ];

      for (final g in games) {
        final side = (u.id == state.current.id || state.weekLocked)
            ? pickMap[g.id]
            : null;

        bool? hit;
        if (g.isFinal && g.winnerSide != null && side != null) {
          hit = side == g.winnerSide;
        }

        Color? bg;
        if (hit == true) bg = Colors.blueAccent.withValues(alpha: .16);
        if (hit == false) bg = const Color(0xFFFFFF00).withValues(alpha: .16);

        String? teamPicked;
        if (side == 'home') teamPicked = g.homeTeam;
        if (side == 'away') teamPicked = g.awayTeam;

        Widget content;
        if (teamPicked == null) {
          content = const Text('-', textAlign: TextAlign.center);
        } else {
          content = _miniLogoWithBadge(
            context,
            team: teamPicked,
            side: side,
            size: 36, // AÚN MÁS GRANDE
          );
        }

        cells.add(
          DataCell(
            SizedBox(
              width: cellW,
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: content,
              ),
            ),
          ),
        );
      }

      rows.add(DataRow(cells: cells));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(neon.withValues(alpha: .12)),
        columnSpacing: 16,
        horizontalMargin: 12,
        columns: columns,
        rows: rows,
      ),
    );
  }
}