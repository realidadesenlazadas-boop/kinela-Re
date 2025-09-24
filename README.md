
# K‑neta Re — Plantilla con AccessGate (clave persistente)

Este proyecto demuestra **AccessGate** integrado como `home:` dentro de **UN solo `MaterialApp`**.
No usa `Navigator` para transiciones: valida, guarda en `SharedPreferences` y **re-renderiza**.

## Regla 3 — Clave de acceso
- La clave se pide solo la primera vez (se persiste).
- La **clave versionada** usa `access_granted_v<kAccessKeyVersion>`.
- Cambia `kAccessPassword` y/o sube `kAccessKeyVersion` para forzar de nuevo.
  - Archivo: `lib/access_gate.dart`

```dart
const int kAccessKeyVersion = 10;        // súbelo p.ej. a 11
const String kAccessPassword = '1234';   // cambia la clave aquí
```

## Lints y buenas prácticas
- `use_build_context_synchronously`: protegido con `if (!mounted) return;` tras cada `await` que usa `context`.
- `withOpacity(...)` -> `withValues(alpha: ...)` (ver `access_gate.dart`, fondo del aviso).
- Tema morado oscuro consistente en `lib/theme.dart`.

## Comandos para correr
```bash
flutter clean
flutter pub get
flutter run
```
> Si algo falla, comparte **las últimas ~40 líneas** del log. Te diré exactamente qué cambiar y dónde.

## Integración en tu app existente
1. Copia `lib/access_gate.dart` y `lib/theme.dart` a tu proyecto.
2. En tu `main.dart`, mantén **UN** `MaterialApp` y pon `home: AccessGate(child: TuHome())`.
3. No envuelvas con `Navigator` extra. Evita handoffs raros.
4. Asegura que tu tema siga el morado oscuro (puedes adaptar `buildAppTheme()`).

## Dónde cambiar la clave
- Edita `kAccessPassword` en `lib/access_gate.dart`.
- Cuando quieras forzar el pedido otra vez, **sube `kAccessKeyVersion`**.

## Notas
- No se rompe nada existente: el `AccessGate` es un wrapper mínimo, sin rutas ni navegación extra.
- Si tu app ya tenía pantalla inicial, úsala como `child` del `AccessGate`.
