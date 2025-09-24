
# K-nela Re — Paquete 1+2 aplicado
Cambiazos incluidos:
- Reemplazo de `withOpacity` -> `.withValues(alpha: ...)` (evita deprecaciones).
- Servicio **ScheduleNumbering**: sella numeración fija por semana para juegos.
- Llamadas `numberFor(...)` convertidas a **parámetros con nombre**.
- **Tabla**: import de models y sin `await` en `build`; DataCell con firma válida.
- **Picks**: burbujas de resultado centradas sobre cada botón de equipo cuando el juego terminó (sin mover layout ni colores).
- **Winner**: glow dorado con `BoxShadow` solo para el primer lugar (sin tocar colores base).
- **State**: imports y `try/catch` seguros alrededor del sellado de numeración.

Después de reemplazar:
```
flutter clean
flutter pub get
flutter analyze
flutter run
```
