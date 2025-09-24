# K-nela Step 1 Patch (Offline + Números fijos)

Objetivo:
1) Entrar a la app incluso si falla ESPN, mostrando el último cache.
2) Números fijos (1..N) por partido de la semana en Picks y Tabla General.
3) Banner opcional "Modo sin conexión".
4) Base para premio semanal de 150 pts al finalizar la semana.

## Integración rápida
- pubspec.yaml: `shared_preferences: ^2.2.3`
- Carga de calendario semanal:
  ```dart
  final result = await SyncManager.loadWeekSchedule(
    season: temporada,
    week: semana,
    endpoint: Uri.parse('https://tu-endpoint/semana'),
  );
  // Si result.fromCache == true, estás en modo offline.
  ```
- Tras la primera carga ordenada por horario:
  ```dart
  await ScheduleNumbering.ensureNumbersForWeek(
    season: temporada,
    week: semana,
    gameIdsInOrder: schedule.map((g) => g.id).toList(),
  );
  ```
- Para pintar el número en Picks: usa `GameNumberBadge(...)` como overlay.
- Para fijar el orden en Tabla General: usa `sortByFixedNumber(...)`.

Nada cambia tus colores o layouts; esto solo agrega funcionalidad.
