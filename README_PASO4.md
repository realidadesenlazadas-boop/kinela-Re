# Paso 4 — Cierre de semana **al día siguiente del último juego** + elegibles desde Tabla General

## Qué hace
- **Cierra automáticamente** la semana cuando `now >= (lastGameEnd + 1 día)`, una sola vez, para calcular y guardar los premios.
- Usa la **Tabla General** (ya filtrada para mostrar solo quienes guardaron quiniela) para construir la lista de **elegibles**.
- No toca colores, posiciones ni tamaños.

## Archivos incluidos
- `lib/services/week_closure_service.dart` → guardar `lastGameEnd`, verificar `shouldCloseNow(...)`, marcar `isClosed`.
- `lib/utils/eligibility_helper.dart` → sacar `Set<String>` de elegibles a partir de las filas visibles en tu Tabla General.

## Integración en 3 sitios

### A) Cuando conoces el final del último juego de la semana
Guarda la hora fin del último juego (recomiendo en UTC; sé consistente):
```dart
await WeekClosureService.saveLastGameEnd(
  season: temporada,
  week: semana,
  lastGameEnd: lastGameEndDateTimeUtc, // o local, pero usa el mismo criterio siempre
);
```

### B) Al entrar a la app (o al abrir la pantalla principal de la semana)
Pregunta si ya toca cerrar:
```dart
final now = DateTime.now().toUtc(); // si guardaste UTC; usa local si guardaste local
final ready = await WeekClosureService.shouldCloseNow(
  season: temporada,
  week: semana,
  now: now,
);
if (ready) {
  // 1) Construye playerWeeks (PlayerWeek con aciertos) para la semana actual
  // 2) Obtén los elegibles desde tu Tabla General (ya filtrada):
  //    final elegibles = EligibilityHelper.extractEligibleIds(visibleRows, (row) => row.playerId);
  // 3) Calcula premios + guarda:
  final (poolTotal, awards) = WeeklyAward.computeWinnersAwards(
    rows: playerWeeks,
    eligiblePlayerIds: elegibles,
  );
  await WeeklyAward.saveWeekAwards(
    season: temporada,
    week: semana,
    awards: awards,
    poolTotal: poolTotal,
  );
  // 4) Marca la semana como cerrada para no repetir el cálculo
  await WeekClosureService.markClosed(season: temporada, week: semana);
}
```

### C) Cómo asegurar que la Tabla General muestre solo elegibles
Esto ya lo haces: la Tabla General no debe listar jugadores sin quiniela guardada.
Si por algún motivo necesitas reconstruir el filtro:
- Basta con NO agregar filas de jugadores sin quiniela a la fuente de datos de la tabla.
- A partir de las filas visibles, puedes llamar:
```dart
final elegibles = EligibilityHelper.extractEligibleIds(visibleRows, (row) => row.playerId);
```

> Protip: Si quieres más exactitud horaria por zona, usa el mismo timezone tanto al guardar `lastGameEnd` como al consultar `now`.
> Si la app no está abierta justo en ese momento, el cierre se ejecutará la **siguiente vez que el usuario entre** y se cumpla la condición.

## Orden sugerido
1) Integra **Paso 4** (este ZIP) para que el cierre sea automático.
2) Luego te inserto 3–5 líneas en tus archivos reales (entrada de app / tabla / jugadores) y te regreso un ZIP sólo con esos archivos ya cableados.
